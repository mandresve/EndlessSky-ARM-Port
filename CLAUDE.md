# CLAUDE.md — working on EndlessSky-ARM-Port

This repository ports **Endless Sky** to ARM64 handhelds as a **PortMaster** release, starting with the **TrimUI
Brick Pro**. It is built from the **endless-mobile** fork (gamepad support, small-screen UI zoom, ETC2 textures).
Owner: `mandresve` (GitHub). Repo: https://github.com/mandresve/EndlessSky-ARM-Port

**This file is the hand-over.** Any session — a new account, another model, no prior context — must be able to
continue from what is in this repository alone. Read, in this order:

1. this file (rules, environment, commands, pitfalls, **current status**);
2. `PLAN.md` (verified facts, phases with checkboxes, decisions, risks);
3. the latest `docs/logs/*-execution.md` (what was done, in order, and why);
4. `docs/logs/brick-*.txt` (raw device measurements).

## Current status — keep this section up to date

Only the current state goes here; the history (what was done, in order, and why) is in
`docs/logs/2026-12-06-execution.md`.

- **Latest: beta 2 (2026-12-08):** GitHub pre-release `beta2`
  (https://github.com/mandresve/EndlessSky-ARM-Port/releases/tag/beta2; zip SHA-256 4c6f5284…, 21 files, binary
  md5 b7302ef6…, patches 0001–0032). Same game as `beta1`; only the packaging changed for PortMaster's bot (more
  than 100 files → `gamedata/` ships packed, extracted on the first launch; `<releasedate>`).
  **PortMaster Discord testing thread:** https://discord.com/channels/1122861252088172575/1579960924767523017
  (first post and the update posts: `docs/testing-discord.md`).
- **Release 0.11.4 (2026-12-10), the first release:** GitHub release `v0.11.4`
  (https://github.com/mandresve/EndlessSky-ARM-Port/releases/tag/v0.11.4; zip SHA-256 b79601b8… (asset replaced 2026-12-13 with the PR review's `gamedata.7z` packaging; before: ff68f1dc… on 2026-12-12, first upload 54e8a133…), 20 files, binary
  md5 9d7012f0…, build stamp 0.11.4-64-34-g1a415b1, patches 0001–0034). `release/endlesssky/` holds the same port
  as the PortMaster-New PR adds it. Changes since beta 2: gptokeyb2 gets `"endlesssky"` (dArkOS exit),
  `"reqs": ["analog_1", "analog_2"]`, "Porter: @mandresve" on the main menu (`port/plugin/porter.txt`), a clearer
  first-start message, the keyboard's L1 hide (`patches/0033`), a controls tutorial in the game (`patches/0034` +
  `port/plugin/help.txt`: first-time help on conversations, landing and the keyboard; flight, job board and bank
  texts name the pad's buttons), READMEs' Controls per screen, reproducible data parts, `cover.png` (main menu,
  captured on the Brick). Checks: `make pmcheck`, `build_gameinfo.py`, `--quick-build` (same files as ours except
  README.md vs endlesssky.md). Owner's run from a clean manual install: "Todo funciona excelente"
  (`docs/logs/brick-2026-12-10-release.txt`). Steps: `docs/release/release-runbook.md`; PR text:
  `docs/release/portmaster-pr.md`. PortMaster on the Brick lists the port only if `DEVICE_CAPABILITIES` holds
  `analog_2` (it does: `device_info_trimui_trimui_brick_pro.env`; `control.txt` says `ANALOG_STICKS=0`).
- **PortMaster PR open: PortsMaster/PortMaster-New#2939** (2026-12-10, branch `endlesssky` of the fork
  `mandresve/PortMaster-New`, one commit on upstream 9391794; text: `docs/release/portmaster-pr.md`). During review,
  push fixes to the same branch (copy `release/endlesssky/` over `ports/endlesssky/`, `--do-check`); never reopen.
  2026-12-12: review fixes pushed (no `endlesssky.ini`, `$GPTOKEYB2 "endlesssky" &`; `<releasedate>` 20150417,
  the game's first release); the exit without the `.ini` still to re-check on the Brick.
  2026-12-13: second review round pushed (f2c3099, PR text updated): the data ships as one `gamedata.7z`
  extracted with PortMaster's `7zzs` (no `tar --no-same-owner`), `port.json` byte for byte (`items_opt: []`);
  20 files. Verified on the Brick (clean manual install; extraction, game, Select + Start exit without the `.ini`:
  `docs/logs/brick-2026-12-13-7z.txt`). The `v0.11.4` release zip was replaced with this packaging.
  Another porter (monkeyx-net) had a WIP build of upstream Endless Sky with keyboard/mouse emulation in
  PortMaster-Build-Templates; he said on Discord he won't submit it.
- **Next:** follow PR #2939's review, announce 0.11.4 in the testing thread, ask for a dArkOS re-check of the exit; read testers' reports (the owner relays them; logs into `docs/logs/testers/`, rows into README →
  *Tested platforms*, cells into `docs/TEST-MATRIX.md`, which lists what is still untested), fix, re-check on
  the Brick, release the next beta and announce it in the same thread. The PR needs the CFW and resolution list
  at the top of `docs/TEST-MATRIX.md` (PortMaster's PR template); every required CFW and resolution is now
  ticked (2026-12-10), only the optional 480×320 is open.
  Testing is platform-agnostic (six questions in the matrix; a platform gets a row only once reported) and rates
  playability, not FPS.
- **Verified on the Brick Pro:** the beta checklist (`docs/logs/brick-beta-checklist.txt`): new pilot (pre-filled
  name, on-screen keyboard), planet screens and shops at 120 % zoom, job board, flight with D-Pad and sticks, map,
  L1 radial menu, Start/Select, B = back, pad-only Controls page, F1/F2, audio, quitting and saves.
- **Brick Pro, NXRedux, 1024×768:** all six questions pass (owner, 2026-12-08, beta 1 and beta 2). Extras not yet tried:
  *Fleet orders* (needs escorts), boarding, hailing, conversations with choices, weapon swap.
- **Other devices:** Retroid Pocket 5 on ROCKNIX, beta 2: "it worked well, i can read it, saved"; ROCKNIX Adreno and
  higher resolution ticked in the PR list. Sound and the exact resolution not stated.
- **PortMaster tester (Ganimoth, The Crew), 2026-12-10:** ✅ RG353V dArkOS (but no clean exit, see above), RG351V
  AmberELEC, RGSP muOS, RG CubeXX Knulli, X55 ROCKNIX Libmali and Panfrost. Build not stated (beta 2 assumed), no logs.
- **Owner's run on the Brick, 2026-12-10 (clean manual install, patches 0001–0033 build):** the whole test list
  passed ("todo lo demás funciona muy bien"), including the conversation's name labels and the keyboard's L1; only
  the first-start message looked frozen (fixed since). Not checkable on the Brick: at 640×480 the HUD's "no target"
  label showed under the planet's Bank button (preview, 2026-12-08). The conversation panel sitting left of centre is
  the game's own layout.
- **Memory (Phase 3, open):** RSS ~404 MB / `MemAvailable` ~90 MB at the menu and landed, 417 MB / 71 MB in flight;
  target > 100 MB free at the worst moment. Levers: PLAN.md Phase 3. Sampler: `probe/memlog.sh`.
- **Phases:** 0–1 done; 2–5 and 7 mostly done (open items ticked in PLAN.md); 6 (playability) not started; 8 in
  progress (testing thread).
- **On the Brick's SD card:** the PR's 0.11.4 (`gamedata.7z` packaging) installed by hand on 2026-12-13 from a clean
  slate, the owner's `conf/` restored (backup: `~/dev/endlesssky-port/backup/conf-2026-12-13-before-7z/`). Before
  that: 0.11.4 installed by hand on 2026-12-10 from a clean slate
  (`Roms/Ports (PORTS)/Endless Sky.sh` and `.ports/endlesssky/`; data extracted, the owner's pilot in `conf/`; same
  files as the release zip except `cover.png` and the older `gameinfo.xml` / `port.json`, metadata only). The owner's earlier `conf/`: `~/dev/endlesssky-port/backup/conf-2026-12-10-before-reinstall/`. The owner prefers manual installs to autoinstall.
  Older `conf/` backups: `~/dev/endlesssky-port/backup/`. Remove the port when testing ends unless the owner wants
  to keep it.

When you stop working, **update this section, tick PLAN.md, append to the execution log, commit and push.**
Nothing that matters may live only in the chat or in Claude's local memory.

## Rules

1. **English only** in every document, `.md` file, code comment, commit message and script output in this repo —
   strictly. (The owner chats in Spanish; replies in chat may be Spanish.)
2. **PortMaster's rules come first** (summary in PLAN.md §1.3; source: `AGENTS.md` and the PR template of
   `PortsMaster/PortMaster-New`). In particular:
   - In the launch `.sh`, **nothing may come before the PortMaster header**: line 1 `#!/bin/bash`, then directly the
     `XDG_DATA_HOME=…` / `controlfolder` block. No comments, signature, variables or `cd` before it.
   - Never bundle or statically link `libSDL2`, `libc`, `libstdc++`, `libpthread`, `librt`, `libGL`/`libEGL`/mesa.
   - gptokeyb2 for the exit, no `.ini` (PR review, 2026-12-12: without `-c` it maps nothing); screenshots captured on a real device (640×480, < 100 KB); no symlinks; no file > 90 MB.
3. **Scope:** PortMaster release only. **No NextUI pak.** **No prior contact** with PortMaster or the endless-mobile
   author — just build it. (The Discord testing thread in Phase 8 is a PortMaster requirement, not prior contact.)
4. **Light repo, heavy work elsewhere.** This folder is in OneDrive and is the git repo: only plan, packaging,
   patches, scripts and docs go here. Game sources, builds and big assets live in `~/dev/endlesssky-port/` (never in
   OneDrive). Changes to the game are commits on branch `portmaster` of the local clone, exported to `patches/`.
   **One exception** (owner, 2026-12-10): `release/endlesssky/`, the finished port (binary and data parts, ~94 MB),
   written by `make release`. Refresh it with `make stage port release` and commit it together with any change to
   the binary, the data or `port/`; never edit it by hand.
   **It must always hold the newest executable** (owner, 2026-12-16): after every `make build`, run
   `make stage port release`, commit and push, so the repo's port and this machine's copy carry the latest binary.
   This machine keeps no `.git` and no `~/dev/endlesssky-port/` between sessions (owner, 2026-12-16): to work,
   clone the repo again and rebuild with `make image src build` (sources: `UPSTREAM` + `patches/`). The owner's
   `conf/` backups stay in `~/dev/endlesssky-port/backup/`.
5. **Never store secrets** in the repo (device password, tokens). Ask the owner for the device IP and password.
6. **Device:** don't install anything on the Brick or change its system. Temporary files go in `/tmp` (tmpfs) and
   are deleted afterwards. Anything added to the SD card for a test is removed afterwards. Ask before anything else.
7. **Verify before claiming.** Things that need the device are "not verified" until they ran there (or the owner
   confirms). Record device output in `docs/logs/`.
8. **Commits:** small, in English, ending with the `Co-Authored-By:` line for the assistant that wrote them. Push to
   `origin main` at the end of each step. Git identity is set locally in this repo
   (`mandresve` / `18217976+mandresve@users.noreply.github.com`); don't change the global git config.

9. **Support other devices from the start** (PLAN.md §4.0, `docs/TESTING.md`): no branches on device or CFW;
   the minimum pad is the Brick Pro's: D-Pad, A/B/X/Y, L1/R1, L2/R2, Start/Select and two analog sticks (owner's
   decision, 2026-12-08: too many actions for less; L3/R3 and Guide stay optional); every screen shape (4:3, 16:9, 1:1, 3:2) is
   considered; every device result goes into README.md → *Tested platforms* (only what actually ran) and its log
   into `docs/logs/` (`docs/logs/testers/` for testers). Re-check every fix on the Brick Pro.

10. **No mouse or keyboard in tests** (owner, 2026-12-08). Everything must work with the handheld's pad alone;
    preview tests use only `tools/vpad.py` (`tools/preview.sh` steps `pad:` / `stick:`). Any screen that needs
    the mouse is a bug to fix.

11. **`docs/TEST-MATRIX.md` holds marks only** (owner, 2026-12-08): no footnotes, notes or explanatory text under
    or inside its tables. Details go in the tester logs (`docs/logs/testers/`), README, PLAN.md or this file.

## Environment from scratch (Apple Silicon Mac)

```sh
brew install colima docker gh            # once
colima start --cpu 6 --memory 8 --vm-type vz   # once per Mac boot; LTO linking of ES needs the memory
gh auth login                            # once per account (GitHub.com, SSH, key ~/.ssh/id_ed25519)
git clone git@github.com:mandresve/EndlessSky-ARM-Port.git   # if starting on a new machine
git config user.name mandresve && git config user.email 18217976+mandresve@users.noreply.github.com
make image                               # Docker image endlesssky-build:focal-gcc10
make src                                 # endless-mobile at UPSTREAM + patches/ → ~/dev/endlesssky-port/endless-mobile
make build                               # → ~/dev/endlesssky-port/build/endlesssky.aarch64
```

The canonical local copy is `~/Library/CloudStorage/OneDrive-uptc.edu.co/Desktop/test/` (the folder is named `test`;
the GitHub repo is `EndlessSky-ARM-Port`). Paths in `~/dev` can be overridden: `make WORK=/other/path …`.

0rbe, the owner's own PortMaster game, is the source of reusable infrastructure (PLAN.md §2):
`~/Library/CloudStorage/OneDrive-uptc.edu.co/Documentos/R&D Personal/Trimui_Orbe/`. Its Docker toolchain image
`ghcr.io/loveretro/tg5040-toolchain` (GCC 8.3) is used only for small C99 device tools such as `probe/glesinfo.c`.

## Commands

| Command | What it does |
|---|---|
| `make image` | Build the Docker image (Ubuntu 20.04 arm64, g++-10, static deps, SDL2 2.0.20 headers) |
| `make src` | Clone endless-mobile at the `UPSTREAM` commit, branch `portmaster`, apply `patches/` |
| `make patches` | Export the commits of branch `portmaster` (after `UPSTREAM`) to `patches/` |
| `make build` | Configure (CMake, `ES_GLES=ON`) and build in the container, strip, then `check-bin` |
| `make check-bin` | NEEDED libraries and highest GLIBC / GLIBCXX / CXXABI of the binary |
| `make shell` | Interactive shell in the build container |
| `make stage` | Assemble `$WORK/out/endlesssky/` (binary, gamedata, handheld_layout plugin, controller extras) |
| `make port` | Add metadata, README and licenses, check PortMaster's rules (shellcheck, screenshot too), write `$WORK/out/endlesssky.zip` |
| `make release` | Unpack the zip into `release/endlesssky/` (the PR's `ports/endlesssky/`) |
| `make pmcheck` | PortMaster-New's `build_release.py --do-check` on `release/endlesssky/` (clone in `~/dev/PortMaster-New`) |
| `tools/preview.sh [-s WxH] [-c CONF] NAME STEPS…` | Headless run driven by the virtual pad (`pad:`, `stick:`, `shot:`, `usr1`) |
| `./tools/check_catalog.sh "endless sky"` | Is the game already in PortMaster's catalogue? |

Device tool build (C99, 0rbe's toolchain; output must be under `$HOME` because Colima only shares `$HOME`):

```sh
docker run --rm -v "$PWD/probe":/src:ro -v ~/dev/endlesssky-port/bin:/out ghcr.io/loveretro/tg5040-toolchain \
  sh -c '${CROSS_COMPILE}gcc -std=c99 -Wall -Wextra -O2 -D_REENTRANT -I$PREFIX/include/SDL2 -I$PREFIX/include \
         /src/glesinfo.c -L$PREFIX/lib -lSDL2 -lGLESv2 -o /out/glesinfo && ${CROSS_COMPILE}strip /out/glesinfo'
```

## The device (TrimUI Brick Pro)

- Firmware **NXRedux v2.5.1** (NextUI-based), PortMaster 2026.11.17, reachable over SSH as `root@<ip>` on the LAN
  (DHCP: the IP can change; it was `192.168.1.10`). **Ask the owner for the IP and the password.**
- No `sshpass`: open one master connection with `expect`, then reuse it (no password per command):
  ```sh
  SOCK=$HOME/.ssh/brick.sock   # any path
  BRICK_PW='…' expect -c 'set timeout 20
    spawn ssh -o StrictHostKeyChecking=accept-new -fNM -S '"$SOCK"' -o ControlPersist=4h root@<ip>
    expect { -re "(?i)password:" { send "$env(BRICK_PW)\r"; exp_continue } eof }'
  ssh -S "$SOCK" root@<ip> 'uname -a'
  ```
- Copy files with `ssh … 'cat > /tmp/file' < file` (no scp needed). Run scripts **from a file**, never on stdin
  (see pitfalls).
- PortMaster: `/mnt/SDCARD/Emus/shared/PortMaster`. Port scripts in `/mnt/SDCARD/Roms/Ports (PORTS)/`, port folders
  in `/mnt/SDCARD/Roms/Ports (PORTS)/.ports/<name>/`. At launch the firmware sets `directory=mnt/SDCARD/.ports_temp`,
  so `GAMEDIR="/$directory/ports/<name>"` works.
- Anything that reads the pad must be **launched from Ports**, not over SSH: over SSH NextUI's menu also receives
  the presses. Pattern: `probe/padtest/` (a dev-only port; install, have the owner launch it, read its `log.txt`,
  then delete it from the SD card).
- Measured facts (libstdc++ ≤ GLIBCXX_3.4.28, GLES 3.2, 8192 px textures, ETC2/ASTC, ~750 MB free, the pad
  mapping, Menu button unmapped): PLAN.md → Phase 0 results.

## Pitfalls already hit

- **BusyBox `grep -q` closes the calling shell's stdout** (it runs in-process): everything printed afterwards is
  lost. Use `grep … >/dev/null`. Also: `sh -s < script` over SSH can be cut short — copy the script to `/tmp` and run it.
- **PortMaster's `control.txt` is bash** and swallows stdout on this firmware: source it in `bash` and write results
  to a file.
- **Colima only shares `$HOME`** with containers: mounts of `/private/tmp` are empty inside Docker.
- **Don't use GCC ≥ 11 for the game:** the Brick's libstdc++ stops at GLIBCXX_3.4.28 (GCC 10).
- **The Brick has no GLVND:** link `libGLESv2.so.2`/`libEGL.so.1` directly, not `libOpenGL`.
- **`control.txt` reports `ANALOG_STICKS=0`** on the Brick Pro (it has two). Don't decide controls from it.
- **SDL's Guide/Menu button doesn't exist on the Brick** (raw button 15, unmapped). Bind nothing to it.
- **The game data ships as `gamedata.7z`, extracted with PortMaster's `$controlfolder/7zzs.$DEVICE_ARCH`** (PR
  review, 2026-12-13): `tar` on some CFWs keeps owners and BusyBox 1.27's `tar` (the Brick) has no
  `--no-same-owner`; 7z never sets owners. Packing needs `7zz` on the Mac (`brew install sevenzip`).
- **`port.json` goes into the zip byte for byte** (PR review, 2026-12-13): `items_opt: []` as the generator writes
  it; `null` is the shape of a built `ports.json`.
- **`make port` doesn't re-stage:** after `make build` or a change in the data or `port/plugin/`, run
  `make stage port release`, or the zip and `release/` keep the old ones. (`make port` re-copies the launch script
  since 2026-12-10, after a zip shipped a stale script.)
- **`port.json` comes from PortMaster's JSON generator** (https://portmaster.games/tools/json-generator/):
  `image: null` (the bot fills it), `store: []` (the game is free; no store entry for the port's repo). PR review, 2026-12-12.
- **`<releasedate>` is the game's first release** (2015-04-17, v0.7.9 on GitHub), not the port's (PR review, 2026-12-12).
- **Port names have no dashes or underscores** (PortMaster's AGENTS.md: `portname/`, `portname.aarch64`). The owner
  asked for `endless-sky` on 2026-12-10; it stays `endlesssky`. The player sees "Endless Sky" (script and title).
- **portmsg (`pm_message`) can't update a card:** every new message closes it and opens another, and the screen
  goes black for about a second in between. Show one static message around long work, no progress counters.
- **gptokeyb2 gets the process name, keep it ≤ 15 characters:** `"endlesssky.aarch64"` broke the exit on dArkOS
  (the kernel's `comm` is cut to 15 characters). Pass `"endlesssky"`.
- The device's BusyBox has no `timeout` or `nohup`: background a process and `kill` it after `sleep`.
- **SSH with `expect` was rejected on 2026-12-08** with the right password. Workaround: the owner runs the
  `ssh -fNM -S ~/.ssh/brick.sock -o ControlPersist=4h root@<ip>` line in their own Terminal, then reuse the socket.
- GitHub's host key wasn't in `known_hosts` on this Mac; it was added from `https://api.github.com/meta`.
