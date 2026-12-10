# PortMaster pull request

**Opened: PortsMaster/PortMaster-New#2939** (2026-12-10, branch `endlesssky` of `mandresve/PortMaster-New`). The
text below is what was posted (line breaks inside paragraphs joined). During review, push fixes to the same branch.

The text of the new-port PR to `PortsMaster/PortMaster-New`, following its `.github/PULL_REQUEST_TEMPLATE.md` and
`AGENTS.md` (re-read 2026-12-10). Steps to open it: `docs/release/release-runbook.md` §4. Before opening: read the
template and AGENTS.md again (they change), refresh the tests from `docs/TEST-MATRIX.md`, and tick nothing that
hasn't happened. **The owner ticks "I read AGENTS.md" and decides when the PR is opened.**

**Title:** `New Port: Endless Sky`

---

## Game Information
- **New Port for**: Endless Sky (0.11.4, built from endless-mobile release 64)
- **URL**: [Endless Sky](https://github.com/endless-sky/endless-sky) · [endless-mobile](https://github.com/thewierdnut/endless-mobile) · [this port's source](https://github.com/mandresve/EndlessSky-ARM-Port)
- Testing Thread URL: [Discord Thread](https://discord.com/channels/1122861252088172575/1579960924767523017)

Endless Sky is a free, open-source space exploration, trading and combat game (GPL-3.0; art and sounds CC / public
domain). This port is built from endless-mobile by thewierdnut (the Android fork, which adds gamepad play, a UI zoom
and ETC2 textures) plus the port's own patches (`patches/` in the port's repository): every screen works with the
controller alone (on-screen keyboard, D-Pad navigation, help texts that name the pad's buttons), and the interface
fits 4:3 handhelds. Ready to run: all game data is included.

## Authorship & Testing

- [x] I wrote and understand this script/patch myself, or clearly marked which parts came from an AI assistant and reviewed them
- [x] I can explain every non-standard line in my launch script

AI disclosure: the game patches, the packaging (launch script, `endlesssky.ini`, `port.json`, `gameinfo.xml`, README)
and the build scripts were written with the help of an AI coding assistant (Claude) and reviewed and tested by me on
my TrimUI Brick Pro. Checked on the submitted files: `tools/build_release.py --do-check` (no errors or warnings),
`tools/build_gameinfo.py`, `shellcheck -S error`, LF line endings, no symlinks, no file over 90 MB, 22 files,
screenshot and cover 640×480 under 100 KB, both captured on the device;
`build_release.py --quick-build endlesssky` gives the same files as my zip.

Non-standard lines in `Endless Sky.sh` (47 lines):
- The first-start block: the game data (3,900 files, 315 MB) ships as a `.tar.gz` split in two parts
  (`gamedata.tar.gz.00`, `.01`) to stay within 100 files and 90 MB per file. On the first launch it is extracted
  with `cat | gunzip -c | tar -xf -` (BusyBox `tar` on some CFWs has no `-z` or `--no-same-owner`) under one
  `pm_message`, then the parts are deleted; an error card if extraction fails or the data is missing.
- `$ESUDO chmod +x "$GAMEDIR/$BINARY"`: restores the exec bit, which zip extraction drops.
- `$GPTOKEYB2 "endlesssky" -c "./endlesssky.ini" &`: gptokeyb2 only for the Select + Start exit; the `.ini` maps
  nothing (the game reads the pad itself through SDL's GameController API). The process name is `endlesssky`, not
  `$BINARY`: `endlesssky.aarch64` is longer than the kernel's 15-character process name, and on dArkOS gptokeyb2
  didn't stop the game (asked for by a PortMaster crew tester).
- `./$BINARY --resources "$GAMEDIR/gamedata" --config "$GAMEDIR/conf"`: the game's own options for its data
  folder and its saves/preferences folder, so everything stays inside `ports/endlesssky/`.

## Source

This port is (tick one):
- [x] An open-source game or engine, or the owner released the source code
- [ ] A clean-room reimplementation
- [ ] A static recompilation built from the player's own copy, on the device or the player's computer (no prebuilt recompiled binary)

- [x] The package contains no commercial game data, leaked code or console keys
- [x] I read [AGENTS.md](../AGENTS.md) "What may be ported" and this port meets it

## Submission Requirements

### CFW Tests
Ensure your game has been tested on all major CFWs:

- [x] AmberELEC — RG351V (RK3326, 640×480, 1 GB)
- [x] dArkOS — RG353V (RK3566, 640×480); the exit fix above came from this test
- [x] muOS — RGSP (Anbernic RG35XX SP or RG34XX SP, H700)
- [x] Knulli — RG CubeXX (H700, 720×720)
- ROCKNIX
-> [x] Libmali — Powkiddy X55 (RK3566, 1280×720)
-> [x] Panfrost — Powkiddy X55
-> [x] Adreno (Optional) — Retroid Pocket 5 (Snapdragon 865, 1920×1080)

Also: TrimUI Brick Pro (A133P, PowerVR GE8300, 1024×768, 1 GB) under PortMaster on NXRedux — the full checklist with
the controller alone (developer).

### Resolution Tests
Test all major resolutions:
- [ ] 480x320 (Optional)
- [x] 640x480 — RG353V, RG351V
- [x] 720x720 (Optional) — RG CubeXX
- [x] Higher resolutions (e.g., 1280x720) — X55 (1280×720), Brick Pro (1024×768), Retroid Pocket 5 (1920×1080)

The UI zoom adapts to the screen (80 % at 640×480, 90 % at 720×720, 120 % from 1024×768 up).

## File Structure
- endlesssky/
  - port.json
  - README.md
  - screenshot.png (in flight, captured on the Brick Pro)
  - cover.png (main menu, captured on the Brick Pro)
  - gameinfo.xml
  - Endless Sky.sh
  - endlesssky/
    - endlesssky.aarch64 (needs only the system's libSDL2-2.0, libGLESv2, libstdc++, libgcc_s, libm, libpthread, libdl and libc; glibc 2.29, GLIBCXX 3.4.26; nothing bundled)
    - endlesssky.ini
    - gamedata.tar.gz.00, gamedata.tar.gz.01
    - licenses/ (Endless Sky GPL-3.0 and its assets' `copyright` file; OpenAL Soft, libmad, FLAC, libogg, minizip,
      libpng, libjpeg-turbo, zlib, libuuid and libavif, linked statically)

## Script Conventions

The standard header, `get_controls`, `SDL_GAMECONTROLLERCONFIG`, `pm_platform_helper`, `pm_finish`; no `trap` /
`pkill`, no exported variables besides the controller config, no bundled libraries. The only game-specific part is
the first-start extraction above.

---
