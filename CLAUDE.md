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

- **Phase 0 (device probe): done** 2026-12-06. Results in PLAN.md → Phase 0.
- **Phase 1 (build environment): done** 2026-12-06. `make image && make src && make build` gives a 5.6 MB
  `endlesssky.aarch64` that meets the NEEDED/GLIBC/GLIBCXX criteria (docs/BUILD.md, docs/logs/build-check-bin.txt).
  Two patches in `patches/`.
- **Phase 2 (first start on the Brick Pro): partly done** 2026-12-06. The binary runs on the Brick (GLES, pad
  detected) but is **killed by the kernel for lack of memory** while loading the PNG images, even with "Reduce
  large graphics = all" (PLAN.md → Phase 2 results, `docs/logs/brick-phase2-first-start.txt`).
- **Phase 3 (memory and assets): in progress.** Experiment 1 (Android `.ktx` images + mp3 sounds, `make stage`,
  now the default) **reaches the main menu** in ~10 s: 404 MB RSS, `MemAvailable` ~90 MB at the menu
  (`docs/logs/brick-phase3-ktx-run1.txt`). The owner was about to start a game when the session ended — **ask how
  it went** (did a game start, did it freeze or quit?). Next, in order:
  1. Measure in flight, landed (shop) and on the map (sampler: `probe/memlog.sh`, see its header).
  2. Lower the memory: endless-mobile's Android low-RAM default ("Reduce large graphics" when RAM < 4 GB) also on
     Linux; fewer loader threads (`--tq-threads`); fewer preloaded landscapes. Target: `MemAvailable` > 100 MB in
     the worst moment (PLAN.md Phase 3 "Done when").
  3. Owner's note: the menu was driven with the stick; the D-Pad should work there too (Phase 4 task).
- **Blocker found by the owner (2026-12-06):** a new game asks for first and last name and nothing could be typed
  with the pad. Fixed (not yet verified on the device) by `patches/0003` (random pre-filled name; accept with
  [ok]) and `patches/0004` (D-Pad moves the cursor in menus). Binary deployed to the Brick with a fresh `conf/`;
  **Verified by the owner:** the name prompt is passed with the pre-filled name (pilot "Jaina Osborne" saved) and
  the game reaches the planet. Next report: the shipyard help dialog's OK couldn't be selected with the pad →
  `patches/0005` (dialog buttons registered as zones), deployed, not yet verified. Expect more panels with
  buttons the gamepad cursor can't reach: fix each the same way (register zones in `Draw`).
  Memory while landed: RSS ~407 MB, `MemAvailable` ~91 MB, stable.
  Still to do: gptokeyb2's `text_input` state for typing a custom name.
- **2026-12-08:** owner: the game runs, but some menus (especially Preferences) can't be selected with the pad, and
  the text is too small (1024×768 on a ~3.2" screen). `patches/0006` registers the Preferences rows as zones.
  Owner chose **"high zoom + 4:3 layouts"**: `patches/0007` lowers the zoom limit's minimum logical width to 780
  (130 % on the Brick) and `tools/make_layout.py` (run by `make stage`) generates the `handheld_layout` plugin that
  moves the menu side panels in. New dev loop: `tools/preview.sh` runs the aarch64 binary headless in Docker
  (Xvfb + Mesa, image from `docker/preview/`, `docker build -t endlesssky-preview:jammy docker/preview`) and takes
  screenshots (main menu, load, preferences fit at 130 %). Deployed to the Brick with `zoom 130` in `conf/`;
  Owner tried it: **120 % zoom and the 18 px UI font read well** → `patches/0008` makes them the defaults. The
  landed planet screen (Trading/Job Board/Bank/Spaceport buttons) was cut at 120 % → added to the plugin (from
  compact_layout's "planet (small screen)", dialog centred). Preview at 120 %: planet, trading, bank, shipyard,
  outfitter fit. The Brick's `conf/` was backed up to `~/dev/endlesssky-port/backup/brick-conf-2026-12-08/` and
  **deleted** (owner's request: start as a first install to check nothing else changed); binary md5 a0dcda8f….
  Owner: menus selectable; the start-scenario list ("New Pilot") and the Gamerules rows weren't →
  `patches/0009`, `0010` (rows as zones; previewed, deployed, not yet verified).
  **On-screen keyboard** (`patches/0011`, `source/OnScreenKeyboard.*`): the firmware's keyboard lives inside
  `nextui.elf` (Wi-Fi menu) and can't be called by a port, so the game draws its own. It opens where Android pops up
  its IME (dialog text fields as soon as they show, the pilot name fields when pressed), if a controller is
  connected or `ES_ONSCREEN_KEYBOARD=1`; keys send SDL key + text events; B = delete, Y = space, X = shift,
  Start = enter. Previewed (typing and delete work in the name fields), deployed (md5 466b1926…), **not yet verified
  on the device**. Not covered yet: `Edit` fields (shop/trade quantity boxes) — they call `SDL_StartTextInput` in
  `Edit::OnFocus` and have no zones. Known: the conversation panel sits left of centre at 120 %, and its name
  labels overlap the fields.
  README.md now starts with Endless Sky's own introduction (owner's request), then "About this port".
  Owner verified on the Brick (2026-12-08): start scenarios and Gamerules with the pad, on-screen keyboard (type,
  B delete, Start accept), planet screen complete at 120 %. Then: `patches/0012` (right stick scrolls text
  areas), `0013` (D-Pad flies: up thrust, down reverse, left/right turn; B boards; L1 radial always opens and
  offers fast-forward — **verified: D-Pad flies, L1 radial OK**), `0014` (UI font size 14/16/18, the 16 px font
  is generated by `make stage` from the 18 px one into the plugin; conversations no longer auto-scroll — owner
  wants to scroll himself: right stick or L1/R1 by a page). Deployed (md5 99f146a3…), `conf/keys.txt` was deleted
  on the Brick so the new pad defaults apply (backup in the Brick's `/tmp/keys.txt.bak`, gone at reboot).
  **Minimum controls changed** (rule 9): the Brick Pro's full set with two sticks.
  **Verified by the owner:** 0012 (right stick scrolls the scenario story), 0014 (fonts 14/16/18 look right;
  conversation scrolls with the right stick and L1/R1, readable from the start, name fields reachable).
  Then (owner asked for 1 = controls guide and 4 = keyboard in quantity fields): `patches/0015` (typeable
  dropdowns — shop quantity, trade multipliers — get a zone on their text part; `Edit::OnFocus` shows the
  on-screen keyboard; Enter in a focused field confirms and leaves it; previewed: typed 5, OK closed it) and
  `0016` (**the game menu was unreachable with the pad**: endless-mobile bound it to Guide, which the Brick
  lacks → Start = game menu, Select = map, player info moved to the L1 radial). Controls guide written in
  README.md and `port/README.md` (table + typing + map + getting started). Deployed md5 bde0d800…; the game was
  running, so `conf/keys.txt` must be deleted again after the owner quits (it keeps the old Start/Select).
  Owner's idea "lazy texts" (a plugin that shortens the game's text): ~740 000 words of prose in 2 347 missions
  and 1 881 conversations; a data plugin can only replace whole missions, so it would fork the game's logic and
  break with every upstream update. Recommended against for now (PLAN.md → Decisions). Not yet verified on the
  device: 0015, 0016. **Owner verified:** Start = game menu, Select = map, Info in the L1 radial. The quantity box
  wasn't reachable with the pad (0015 had only been tried with the mouse in the preview) → **new rule 10: no
  mouse or keyboard in tests**. `tools/vpad.py` (virtual Xbox 360 pad through the Colima VM's `/dev/uinput`) now
  drives `tools/preview.sh` (steps `pad:`, `stick:`; mouse/key steps removed). Pad-only audit found and fixed:
  `0017` (cursor reaches child panels' zones), `0018` (D-Pad moves through the job board's mission lists),
  `0019` (shop: D-Pad in the sidebar, A on zones, diagonal moves, cursor snaps to Buy; the keyboard keeps the
  cursor). Previewed pad-only: job board → accept a mission; outfitter → select an outfit → Quantity → type →
  Start. Deployed md5 43700b88…, not yet verified on the device. Still to audit pad-only: player/ship info,
  boarding, logbook, hiring, bank, trading, map detail, spaceport, conversation choices, B as "back" in menus.
  Owner asked for a pad-oriented Controls page (a data plugin can't: the page is drawn by code) and a plain
  confirmation to delete a pilot → `patches/0020`: with a controller the Controls page shows and edits pad
  buttons only (no key/gesture dropdown, gesture table or raw "Game Controllers" mapping; A keeps, Start
  unbinds, A/Start can't be rebound), Select cancels dialogs, pilot deletion is OK/Cancel (Cancel default).
  Previewed pad-only (rebind, delete in a throwaway config). Deployed binary md5 b4aca1e7… and
  `gamedata/data/_ui/interfaces.txt` (md5 18e954b2…); not yet verified on the device.
  Owner then asked for a full pad-only audit and hints that name pad buttons (no keyboard). Done with the
  virtual pad (`tools/vpad.py`, now with `down:`/`up:` steps to hold L1 while aiming): main/load/preferences
  menus, planet (trading, job board, bank, spaceport, hiring, shipyard, outfitter), player/ship info, logbook,
  flight, radial menus, map. Patches `0021`–`0024`: hints name pad buttons ("D-Pad up", "L2", "RS left",
  "L1 menu: …"; also fixes L2/R2 shown as "x +"); B = back everywhere but flight (Android's back key); L1 on
  the planet = player info; logbook, fleet list (the fleet table wasn't drawn at all at 4:3 120 %), ship info
  (cargo, hardpoint swap with A–A, Y rename), boarding rows and shop Find are cursor zones; L1 radial gets every
  command without a button (help, message log, pause, turrets, nearest asteroid) and a "Fleet orders"
  sub-menu (stick + A); R3 = afterburner (was nearest asteroid); A presses a dialog's highlighted button.
  `port/plugin/help.txt` (copied into the handheld_layout plugin by `make stage`) rewrites the help texts and
  shop tooltips that talk about keys, clicks or the mouse. Deployed md5 55162ea9…, not yet verified on the
  device. Not previewed (needs a game state): boarding, hailing, conversations with choices, fleet orders with
  real escorts, weapon swap (the Shuttle has one gun port).
  Owner: Bank and Job Board stuck out of the planet box, shifted left. Cause: `make_layout.py` had centred the
  planet dialog (+60) but not the panels drawn inside it → it now also moves "trade/bank/hiring/spaceport/news
  (small screen)" by +60 and the job board's "mission" interface by +80 (elements placed only by `align bottom`
  get a `from` line so they move too). `patches/0025`: on narrow screens the job board shows only Done among
  the map buttons (the others overlapped the mission details; the map is a Select away), the "Selected system"
  bar fits between the two lists, and B goes back while a mission list has focus (it was swallowed).
  Previewed pad-only (trading, bank, hiring, spaceport, job board accept + B). Deployed md5 0902bce3…, plugin
  `interfaces.txt` md5 fd291fb9…; not yet verified on the device.
- **First beta prepared (2026-12-08).** Owner: get everything ready for a first playable beta (then they open the
  PortMaster Discord testing thread), with the emphasis on controls; F1/F2 of the Brick should be assignable.
  Done: `patches/0026` (F1/F2: `port/controller extras.txt` adds `paddle1:b11,paddle2:b12` to the mapping of GUID
  `0300a3845e…` with exactly 16 raw buttons — derived from the pad's evdev key bitmap: 11 pad buttons, then
  KEY_F1, KEY_F2, volume −/+, Menu = b15, matching Phase 0's b15; shown as F1/F2, unbound by default; Controls
  page: cursor starts on the first row, "Navigation"/"Button" headers, no mouse-turning/fullscreen rows, radial
  commands say "L1 menu" / "L1 > Fleet"), `0027` (`kill -USR1 <pid>` saves a BMP screenshot in `conf/`),
  `0028` (startup diagnostics in the log), `0029` (job board narrow layout up to 1200 logical px). Packaging:
  `port/port.json`, `port/gameinfo.xml`, `port/licenses/`, `tools/port_zip.py`, `make port` → `out/endlesssky.zip`
  (96 MB, 3896 files, passes the checks). README.md, `port/README.md`, docs/BUILD.md, docs/TESTING.md (§6
  screenshots; the §7 beta checklist was removed after it passed) rewritten for the beta; `docs/testing-discord.md` is the thread draft.
  Preview at 640×480 (80 %), 720×720 (90 %), 1280×720 (120 %): planet, job board, outfitter, main menu fit.
  Deployed to the Brick's test copy (binary md5 d62696f2…, plugin, controller extras, licenses).
  **Not verified on the device:** F1/F2 (check `log.txt` for "Controller extras for 0300a384…" and "16 raw
  buttons"), everything since 0021. **Before the Discord thread:** the owner runs the beta checklist (now in docs/logs/brick-beta-checklist.txt) on the Brick
  (ideally installing `endlesssky.zip` through `autoinstall` with a fresh `conf/` — ask first: it replaces the
  test copy), a device screenshot for `port/screenshot.png`, memory in flight, and a place to host the zip
  (GitHub release? ask the owner — outward-facing).
  Owner: on the job board the stick picks map locations but reaching Accept or the mission list was hard →
  `patches/0030`: left stick = map, D-Pad = mission lists, A acts on the last one used (system → its first
  mission; mission → accept / abort), cursor shown on Accept/Abort; previewed pad-only (accept, B). Deployed;
  not yet verified on the device.
- **Beta checklist passed on the Brick (2026-12-08,** `docs/logs/brick-beta-checklist.txt`): everything works but
  *Fleet orders* (not tried, needs escorts). F2 wasn't recognised: the extra mapping fields lacked a closing comma
  and SDL's `crc:` ran into `paddle2` → `patches/0031`, **verified** (F2 assignable). Test copy deleted (conf
  backed up in `~/dev/endlesssky-port/backup/brick-conf-2026-12-08b/`) and the fresh package copied into Ports by
  hand (binary md5 299ce0a7…; the owner prefers manual installs over autoinstall). `port/screenshot.png` captured
  on the device in flight (61 KB). Memory in flight: RSS 417 MB, `MemAvailable` 71 MB. **Remaining before the
  Discord thread:** ~~a place to host the zip~~ done: GitHub pre-release `beta1`
  (https://github.com/mandresve/EndlessSky-ARM-Port/releases/tag/beta1, zip SHA-256 c25c9b98…, binary
  md5 b7302ef6…, with patches up to 0032). **Testing thread opened** by the owner (2026-12-08):
  https://discord.com/channels/1122861252088172575/1579960924767523017 (`#testing-n-dev`). Next: read testers' reports
  (the owner relays them; logs into `docs/logs/testers/`), fix, re-check on the Brick, release `beta2`. Remember:
  `make port` doesn't re-stage — after `make build` run `make stage port`.
  Owner: default UI font 16 px instead of 18 → `patches/0032`; deployed to the Brick (md5 b7302ef6…; the Brick's
  `conf/preferences.txt` already had `"font size" 1` = 16). The beta checklist section was removed from
  docs/TESTING.md (owner's request); it lives on in `docs/logs/brick-beta-checklist.txt`.
- The test copy of the port is on the Brick's SD card (`Roms/Ports (PORTS)/Endless Sky.sh` and `.ports/endlesssky/`,
  1.1 GB); remove it when testing ends unless the owner wants to keep it.
- Phases 4–8: not started (compatibility support, §4.0, runs across them).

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
   - gptokeyb2 with an `.ini`; screenshots captured on a real device (640×480, < 100 KB); no symlinks; no file > 90 MB.
3. **Scope:** PortMaster release only. **No NextUI pak.** **No prior contact** with PortMaster or the endless-mobile
   author — just build it. (The Discord testing thread in Phase 8 is a PortMaster requirement, not prior contact.)
4. **Light repo, heavy work elsewhere.** This folder is in OneDrive and is the git repo: only plan, packaging,
   patches, scripts and docs go here. Game sources, builds and big assets live in `~/dev/endlesssky-port/` (never in
   OneDrive). Changes to the game are commits on branch `portmaster` of the local clone, exported to `patches/`.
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
| `make port` | Add metadata, README and licenses, check PortMaster's rules, write `$WORK/out/endlesssky.zip` |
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
- GitHub's host key wasn't in `known_hosts` on this Mac; it was added from `https://api.github.com/meta`.
