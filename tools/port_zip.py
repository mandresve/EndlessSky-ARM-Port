#!/usr/bin/env python3
"""Build the PortMaster zip from a ports/<name>/ folder the way PortsMaster/PortMaster-New's tools/build_release.py
does: the launch script at the zip's root, and README.md, port.json, gameinfo.xml, the screenshot and the cover moved
inside the port directory. One deliberate difference (owner's decision, as in 0rbe): the README keeps the name
README.md (build_release.py renames it <name>.md).

  tools/port_zip.py OUT/endlesssky OUT/endlesssky.zip

The port's data (<name>/gamedata/, ~3900 files) goes into the zip as one 7z archive, <name>/gamedata.7z (PortMaster's
checks allow at most 100 files per package and 90 MB per file; LZMA2 keeps it at ~68 MB). The launch script extracts
it on the first start with PortMaster's own 7zzs ("$controlfolder/7zzs.$DEVICE_ARCH", which never sets owners, so no
tar --no-same-owner is needed: PR review, 2026-12-13), then deletes it. Needs 7zz on the Mac (brew install sevenzip).
The staged folder keeps gamedata/ unpacked (for tools/preview.sh and manual copies to a device).

port.json goes in byte for byte as port/port.json (PortMaster's JSON generator's shape: items_opt [], not null).

Run by `make port`. Share the zip as is: re-compressing the folder adds an enclosing directory and breaks
PortMaster's autoinstall.
"""
import os
import shutil
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

MAX_SIZE = 90 * 1024 * 1024
FIXED_DATE = 1767225600  # 2026-01-01 00:00:00 UTC

src, out = Path(sys.argv[1]), Path(sys.argv[2])
name = src.name
moved = {"readme.md": f"{name}/README.md", "port.json": f"{name}/port.json", "gameinfo.xml": f"{name}/gameinfo.xml",
         "screenshot.png": f"{name}/screenshot.png", "screenshot.jpg": f"{name}/screenshot.jpg",
         "cover.png": f"{name}/cover.png", "cover.jpg": f"{name}/cover.jpg"}

def skip(path):
    return not path.is_file() or path.name == ".DS_Store" or path.name.startswith("._")


def pack(folder):
    """A reproducible 7z archive of folder (entries named from its parent), returned as bytes."""
    with tempfile.TemporaryDirectory() as tmp:
        copy = Path(tmp) / folder.name
        shutil.copytree(folder, copy, ignore=lambda d, names: [n for n in names if n == ".DS_Store" or n.startswith("._")])
        # A fixed date (as the zip entries'): `make stage` copies the files anew, and their own dates would make every
        # build's archive differ even when the data doesn't. No creation or access times; a fixed thread count.
        for path in [copy, *copy.rglob("*")]:
            os.utime(path, (FIXED_DATE, FIXED_DATE), follow_symlinks=False)
        archive = Path(tmp) / "gamedata.7z"
        subprocess.run(["7zz", "a", "-t7z", "-mx=9", "-mmt=2", "-mtc=off", "-mta=off", "-bd", "-bso0", "-bsp0",
                        str(archive), folder.name], cwd=tmp, check=True)
        data = archive.read_bytes()
    if len(data) >= MAX_SIZE:
        sys.exit(f"gamedata.7z is {len(data) // 1048576} MB: PortMaster allows files under 90 MB")
    return data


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

archive = pack(data_dir) if data_dir.is_dir() else None
files.sort(key=lambda f: f[1].lower())
with zipfile.ZipFile(out, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
    for path, rel in files:
        # ZipFile.write keeps each file's mode, so the binary stays executable.
        zf.write(path, rel)
    if archive is not None:
        # Already compressed: stored, so the zip doesn't spend time on it.
        zi = zipfile.ZipInfo(f"{name}/gamedata.7z", date_time=(2026, 1, 1, 0, 0, 0))
        zi.external_attr = 0o100644 << 16  # a regular file, rw-r--r--
        zf.writestr(zi, archive, compress_type=zipfile.ZIP_STORED)
print(f"{out}: {len(files) + (archive is not None)} files (gamedata.7z: "
      f"{len(archive) // 1048576 if archive else 0} MB)")
