#!/usr/bin/env python3
"""Build the PortMaster zip from a ports/<name>/ folder the way PortsMaster/PortMaster-New's tools/build_release.py
does: the launch script at the zip's root, and README.md, port.json, gameinfo.xml, the screenshot and the cover moved
inside the port directory. One deliberate difference (owner's decision, as in 0rbe): the README keeps the name
README.md (build_release.py renames it <name>.md).

  tools/port_zip.py OUT/endlesssky OUT/endlesssky.zip

The port's data (<name>/gamedata/, ~3900 files) goes into the zip as PARTS separate .tar.gz files
(<name>/gamedata.00.tar.gz, .01, …), each with a share of the files of about the same size: PortMaster's checks allow
at most 100 files per package and 90 MB per file. The launch script extracts them one by one on the first start (so
it can show the progress), then deletes them. The staged folder keeps gamedata/ unpacked (for tools/preview.sh and
manual copies to a device).

Run by `make port`. Share the zip as is: re-compressing the folder adds an enclosing directory and breaks
PortMaster's autoinstall.
"""
import gzip
import io
import json
import sys
import tarfile
import zipfile
from pathlib import Path

PARTS = 10
MAX_PART = 90 * 1000 * 1000  # PortMaster's limit per file
FIXED_DATE = 1767225600  # 2026-01-01 00:00:00 UTC

src, out = Path(sys.argv[1]), Path(sys.argv[2])
name = src.name
moved = {"readme.md": f"{name}/README.md", "port.json": f"{name}/port.json", "gameinfo.xml": f"{name}/gameinfo.xml",
         "screenshot.png": f"{name}/screenshot.png", "screenshot.jpg": f"{name}/screenshot.jpg",
         "cover.png": f"{name}/cover.png", "cover.jpg": f"{name}/cover.jpg"}

def skip(path):
    return not path.is_file() or path.name == ".DS_Store" or path.name.startswith("._")


def tar_gz(folder, paths):
    """A reproducible .tar.gz of the given files of folder (entries named from its parent; owner root, mode 644/755,
    fixed dates), with an entry for each of their directories before the first file in it."""
    buf = io.BytesIO()
    with gzip.GzipFile(fileobj=buf, mode="wb", compresslevel=9, mtime=0) as gz, \
            tarfile.open(fileobj=gz, mode="w", format=tarfile.USTAR_FORMAT) as tar:
        done = set()
        for path in paths:
            dirs = [d for d in reversed(path.relative_to(folder.parent).parents) if d != Path(".")]
            for item in [folder.parent / d for d in dirs if d not in done] + [path]:
                info = tar.gettarinfo(item, item.relative_to(folder.parent).as_posix())
                info.uid = info.gid = 0
                info.uname = info.gname = "root"
                # A fixed date (as the zip entries'): `make stage` copies the files anew, and their own dates would
                # make every build's parts differ even when the data doesn't.
                info.mtime = FIXED_DATE
                info.mode = 0o755 if item.is_dir() else 0o644
                if item.is_dir():
                    tar.addfile(info)
                    done.add(item.relative_to(folder.parent))
                else:
                    with item.open("rb") as f:
                        tar.addfile(info, f)
    return buf.getvalue()


def pack(folder):
    """folder's files in PARTS .tar.gz files of about the same uncompressed size, in path order."""
    paths = [p for p in sorted(folder.rglob("*")) if not skip(p)]
    total = sum(p.stat().st_size for p in paths)
    groups, size = [[]], 0
    for path in paths:
        if size >= total * len(groups) / PARTS and groups[-1]:
            groups.append([])
        groups[-1].append(path)
        size += path.stat().st_size
    parts = [tar_gz(folder, group) for group in groups]
    if max(map(len, parts)) > MAX_PART:
        sys.exit("a gamedata part is over 90 MB: raise PARTS")
    return parts


data_dir = src / name / "gamedata"
files = []
for path in sorted(src.rglob("*")):
    if skip(path) or data_dir in path.parents:
        continue
    rel = path.relative_to(src).as_posix()
    if "/" not in rel and not rel.endswith(".sh"):
        if rel.lower() not in moved:
            sys.exit(f"unknown file in the port folder: {rel}")
        rel = moved[rel.lower()]
    files.append((path, rel))

# port.json goes in normalized, as build_release.py writes it (4-space indent, an empty items_opt becomes null).
info = json.load((src / "port.json").open())
if info.get("items_opt") == []:
    info["items_opt"] = None
parts = pack(data_dir) if data_dir.is_dir() else []
files.sort(key=lambda f: f[1].lower())
with zipfile.ZipFile(out, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
    for path, rel in files:
        if rel.endswith("/port.json"):
            zi = zipfile.ZipInfo(rel, date_time=(2026, 1, 1, 0, 0, 0))
            zi.external_attr = 0o100644 << 16  # a regular file, rw-r--r--
            zf.writestr(zi, json.dumps(info, indent=4), compress_type=zipfile.ZIP_DEFLATED)
        else:
            # ZipFile.write keeps each file's mode, so the binary stays executable.
            zf.write(path, rel)
    for i, part in enumerate(parts):
        # Already compressed: stored, so the zip doesn't spend time on it.
        zi = zipfile.ZipInfo(f"{name}/gamedata.{i:02d}.tar.gz", date_time=(2026, 1, 1, 0, 0, 0))
        zi.external_attr = 0o100644 << 16  # a regular file, rw-r--r--
        zf.writestr(zi, part, compress_type=zipfile.ZIP_STORED)
print(f"{out}: {len(files) + len(parts)} files ({len(parts)} gamedata parts, "
      f"{sum(map(len, parts)) // 1048576} MB packed)")
