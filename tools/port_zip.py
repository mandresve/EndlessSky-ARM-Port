#!/usr/bin/env python3
"""Build the PortMaster zip from a ports/<name>/ folder the way PortsMaster/PortMaster-New's tools/build_release.py
does: the launch script at the zip's root, and README.md, port.json, gameinfo.xml, the screenshot and the cover moved
inside the port directory. One deliberate difference (owner's decision, as in 0rbe): the README keeps the name
README.md (build_release.py renames it <name>.md).

  tools/port_zip.py OUT/endlesssky OUT/endlesssky.zip

Run by `make port`. Share the zip as is: re-compressing the folder adds an enclosing directory and breaks
PortMaster's autoinstall.
"""
import json
import sys
import zipfile
from pathlib import Path

src, out = Path(sys.argv[1]), Path(sys.argv[2])
name = src.name
moved = {"readme.md": f"{name}/README.md", "port.json": f"{name}/port.json", "gameinfo.xml": f"{name}/gameinfo.xml",
         "screenshot.png": f"{name}/screenshot.png", "screenshot.jpg": f"{name}/screenshot.jpg",
         "cover.png": f"{name}/cover.png", "cover.jpg": f"{name}/cover.jpg"}

files = []
for path in sorted(src.rglob("*")):
    if not path.is_file() or path.name == ".DS_Store" or path.name.startswith("._"):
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
files.sort(key=lambda f: f[1].lower())
with zipfile.ZipFile(out, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
    for path, rel in files:
        if rel.endswith("/port.json"):
            zf.writestr(rel, json.dumps(info, indent=4))
        else:
            # ZipFile.write keeps each file's mode, so the binary stays executable.
            zf.write(path, rel)
print(f"{out}: {len(files)} files")
