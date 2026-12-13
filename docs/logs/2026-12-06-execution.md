# Execution log — 2026-12-06

What was done, in order, and why. Append new entries at the end; start a new file per day of work.

## Planning

- Chose Endless Sky (fully free, not in PortMaster's catalogue, official GLES option, a gamepad fork, 1024×768
  design resolution = the Brick's screen). Chose **endless-mobile release 64** (`e97bd6d0`) as the code base; pinned
  in `UPSTREAM`.
- Owner's decisions: PortMaster release only (no NextUI pak); nothing before the PortMaster header in the `.sh`;
  public repo `mandresve/EndlessSky-ARM-Port` in the OneDrive `test` folder; no prior contact with PortMaster or the
  endless-mobile author; all documents in English.

## Phase 0 — device probe (done)

- `probe/probe.sh` over SSH → `brick-probe.txt`, `brick-portmaster-env.txt`. Two BusyBox traps found and fixed
  (`grep -q` closing stdout; `control.txt` being bash) — recorded in CLAUDE.md → Pitfalls.
- `probe/glesinfo.c` built with 0rbe's toolchain → `brick-glesinfo.txt`: GLES 3.2, 8192 px textures, ETC2/ASTC.
- Pad test as a temporary port launched from Ports (two runs; the second covered D-pad, L3/R3 and sticks)
  → `brick-padtest.txt`. Removed from the SD card afterwards.
- Key result: libstdc++ stops at **GLIBCXX_3.4.28** → the game must be built with **g++-10** (Ubuntu 20.04 image).

## Phase 1 — build environment (in progress)

- Wrote `docker/Dockerfile` (Ubuntu 20.04 arm64, g++-10, CMake 3.31 from pip, static deps from apt, SDL2 2.0.20 /
  openal-soft 1.23.1 / libavif 1.0.4 from source) and the `Makefile` (`image`, `src`, `patches`, `build`,
  `check-bin`, `shell`).
- Colima restarted with `--cpu 6 --memory 8` (LTO linking needs the memory).
- First `make image` failed in SDL2's configure: `Missing Xext.h` (X11 video backend on by default). Fix: SDL2 is
  only linked against, never shipped, so `-DSDL_X11=OFF -DSDL_WAYLAND=OFF -DSDL_KMSDRM=OFF`. Rebuild started.
- Started a depth-1 fetch of endless-mobile at the pinned commit into `~/dev/endlesssky-port/endless-mobile`
  (large: ~300 MB of `.ktx` assets). If that directory has no commit, just run `make src` again.
- Translated PLAN.md to English; renamed `tools/verificar_catalogo.sh` → `tools/check_catalog.sh` (English
  output). Catalogue re-checked: 1537 ports, Endless Sky not ported.
- Wrote `CLAUDE.md` as the hand-over document (rules, environment from scratch, commands, device access, pitfalls,
  current status).
- Second `make image` succeeded: `endlesssky-build:focal-gcc10` (1.02 GB on disk).
- Read endless-mobile's top-level `CMakeLists.txt` at the pinned commit. Findings: the binary is `endless-sky`
  (confirmed); with `ES_GLES` it still requires GLEW (`find_package(GLEW REQUIRED)` on every non-Apple build) and
  links GLVND's `OpenGL::OpenGL`/`OpenGL::EGL`. Both go into the first `portmaster` patch. FLAC++ comes from
  pkg-config (no static `Libs.private`, so libogg is missing) and minizip from `cmake_pkg_config` (zlib missing):
  fixed in the Makefile with `CMAKE_CXX_STANDARD_LIBRARIES="-logg -lz -lm"`; `CMAKE_SKIP_RPATH=ON` added.
- endless-mobile fetched (1.1 GB working tree). First commit on `portmaster`: link `GLESv2` by name and skip GLEW
  with `ES_GLES` (the game never calls EGL; SDL loads it). Exported as `patches/0001-…`.
- First `make build` stopped at configure: libavif 1.0.4 installs `libavif-config.cmake` only for shared or vcpkg
  builds. Fix in the Dockerfile: `-DVCPKG_TARGET_TRIPLET=arm64-linux` for libavif (it changes nothing else there).
  Image rebuilt; build restarted.
- Second `make build` compiled 68 of 235 objects, then `GameWindow.cpp` failed: `SDL_HINT_VIDEODRIVER` exists only
  since SDL 2.0.22. Patch 0002 guards it with `SDL_VERSION_ATLEAST(2, 0, 22)` (headless mode only; the `setenv`
  above already covers Linux), keeping SDL 2.0.20 as the API baseline for older firmwares.
- The version string was `0.11.4-` because the shallow clone had no tags and git in the container refused the
  host-owned checkout. Fixes: `make src` also fetches the release tag (`release=` in UPSTREAM); the image sets
  `safe.directory '*'`. Now `git describe --tags` = `64-2-g…`.
- Third build runs with `ninja -k 0` to list every g++-10 error at once.
- The keep-going build compiled **all 234 objects with no error**: g++-10 accepts endless-mobile's C++20 as is.
  Only one upstream warning (`PreferencesPanel.cpp: unused variable 'isConflicted'`).
- The version string was still `0.11.4-`: CMake's `git describe` runs in CMake's working directory, which was
  `~/dev/endlesssky-port`. `make build` now `cd`s into the sources → `0.11.4-64-2-g60b1fe2`.
- `make check-bin` → `docs/logs/build-check-bin.txt`: only allowed system libraries; GLIBC_2.29, GLIBCXX_3.4.26,
  CXXABI_1.3.9; 5.6 MB. All 81 imported SDL functions exist in SDL 2.0.20; OpenAL is static. **Phase 1 done.**
- Wrote `docs/BUILD.md`. Next: Phase 2 (first start on the Brick) — needs the owner (device IP/password, launch
  from Ports).
- Checked that `patches/` applies cleanly on the pinned commit and reproduces branch `portmaster` exactly.

## Phase 2 — first start on the Brick Pro (started)

- Read gptokeyb2's source: Start + hotkey (Select by default) quits regardless of the config
  (`state.c: state_update`), and `-x` creates a virtual Xbox 360 pad, which would give the game a second pad.
  So `port/endlesssky.ini` only has `[controls] overlay = clear` (no emulated keys) and the script runs
  `$GPTOKEYB2 "$BINARY" -c "./endlesssky.ini" &` without `-x`.
- `port/Endless Sky.sh` written from the PLAN.md Phase 7 draft (shebang, then directly the PortMaster header);
  `shellcheck -S error` clean; committed as 644.
- The game's shaders need no change for GLES: `Shader.cpp` prepends `#version <n> es` from the driver's
  `GL_SHADING_LANGUAGE_VERSION`. Resources are found through `--resources` (must contain `credits.txt`).
- New `make stage` → `~/dev/endlesssky-port/out/endlesssky/` (405 MB with the original PNG images and wav sounds).
- Copied the staged port to the Brick (229 s over Wi-Fi; 1.1 GB on the exFAT card because of 128 KB clusters).
  `MemAvailable` before launch: ~767 MB (the owner had seen ~300 MB in the firmware's UI; the kernel figure is the
  one that matters). Memory sampler (`probe/memlog.sh`) kept running through an SSH session.
- **Run 1** (owner launched from Ports): GLES context on SDL's `mali` driver at 1024×768, pad detected, loading
  screen shown, then **OOM kill** at 442 MB anon RSS; `MemAvailable` 770 → 133 MB.
- **Run 2**: endless-mobile's `crash_state.txt` forced "Reduce large graphics = all" (halves every sprite, drops
  every other frame of long animations). Still OOM: 451 MB RSS, the Brick thrashed for ~2 min (load 20) first.
  Logs: `docs/logs/brick-phase2-first-start.txt`. Sampler stopped, `/tmp` cleaned.
- Found that endless-mobile's Android assets are complete for images (3394 `.ktx`, one per sprite, all frames in
  one file; `ImageBuffer.cpp` loads `.ktx` on every platform) and mp3 sounds cover all but 49 sounds.
- Owner's request: plan for other devices, CFWs, screen shapes and pad mappings (0rbe's lesson). Added
  `docs/TESTING.md`, PLAN.md §4.0, CLAUDE.md rule 9; rewrote README.md after 0rbe's GitHub README with an explicit
  *Tested platforms* table; drafted `port/README.md` (PortMaster sections: Notes, Controls, Saves, Compatibility,
  Compile) with unverified claims marked.
- `make stage` now defaults to `ASSETS=ktx`: Android's 3394 `.ktx` images, 198 mp3 sounds + 49 desktop sounds
  that have no mp3, and the `compact_layout` plugin ("Alternate layouts for small screens", useful in Phase 5).
  320 MB, 4003 entries (PNG build: 405 MB, ~7000). On the SD card: 696 MB. Copied in 155 s, fresh `conf/`.
  Sampler running; waiting for the owner to launch (Phase 3, experiment 1).
- **Phase 3, experiment 1 result:** the KTX build **reaches the main menu** (~10 s of loading). At the menu: RSS
  404 MB (peak 427 MB), `MemAvailable` ~90 MB, CPU at 1.2 GHz. The owner drove the menu with the stick and noted
  the D-Pad should work there too. Log: `docs/logs/brick-phase3-ktx-run1.txt` (snapshot while the owner was still
  playing). New warnings: `about.txt is deprecated` (compact_layout plugin), a few "blurry" images with odd sizes.
- Session ended by the owner ("let's not do more for now"). The sampler stops by itself after 20 min; its files in
  `/tmp` on the Brick go away at reboot (tmpfs) if nobody deletes them. The port stays on the SD card for the next
  test.
- Owner: the new-game dialog asks for first and last name and nothing can be typed. `ConversationPanel.cpp` requires both; it relies on `SDL_StartTextInput()` (Android IME). Recorded as the next blocker (PLAN.md Phase 4 → Text entry); gptokeyb2 has a built-in `text_input` state that could also serve.
- Fixed the name blocker: `patches/0003` pre-fills a random name (`human names` + `family names` phrases; the
  [ok] zone sends Enter, which the gamepad cursor + A can press). The D-Pad didn't move the gamepad cursor because
  `UI::DefaultControllerButtonDown` only handled A (the stick goes through `DefaultControllerTriggerPressed`):
  `patches/0004` makes unhandled D-Pad presses move it the same way. Built clean (the binary was built just before
  the two commits, so its version string still reads `64-2-…`).
- The Brick had rebooted meanwhile (the SSH master and the sampler died with it; `/tmp` was clean). Reconnected,
  replaced the binary (md5 checked), deleted `conf/` so the name prompt appears again, sampler running.
- Owner: got past the name (the pre-filled name worked: save `Jaina Osborne.txt`) and landed; then a "shipyard"
  help dialog whose OK couldn't be selected. Cause: `DialogPanel` draws its buttons and handles mouse clicks, but
  registers no zones, and the gamepad cursor only moves between zones. `patches/0005` adds the zones (same action as
  a click). Built (full rebuild: version string now from HEAD), deployed, `conf/` kept. Memory landed: RSS
  ~407 MB, `MemAvailable` ~91 MB, stable.

## 2026-12-08 — Preferences with the pad, readable text

- Owner: the game runs; some menus (especially Preferences) can't be selected with the stick or D-Pad; text too
  small to read comfortably.
- Preferences: the settings/controls/plugin rows are `ClickZone`s hit-tested only in `Click()`, so the gamepad
  cursor (which moves between `Panel` zones) never reached them. `patches/0006` registers every visible row as a
  zone that clicks its centre. The audio volume bars are still mouse-only.
- Text: the screen is 1024×768 on ~3.2"; fonts are 14/18 px bitmaps; the zoom was capped at 100 % because
  `Screen::SetZoom` requires 1000 logical pixels of width (the menus' side panels at x = ±360). Asked the owner:
  chose high zoom + 4:3 layouts. `patches/0007` bases the cap on 780 px (130 % on the Brick).
  Interfaces in a plugin merge into the game's unless preceded by `overwrite`.
- `tools/make_layout.py` generates the `handheld_layout` plugin (main menu, menu player/start info, start
  conditions, load menu: x shifted 105 px towards the centre when |x| ≥ 180). `make stage` runs it.
- New preview loop: `docker/preview/` (Ubuntu 22.04, SDL2, Mesa, Xvfb, xdotool, ImageMagick) and
  `tools/preview.sh` (scripted keys + screenshots into `~/dev/endlesssky-port/preview/shots/`). At 130 %: main
  menu, load menu and Preferences fit; without the plugin the main menu is cut on both sides.
- Deployed to the Brick (binary md5 9653a077…, plugin, `zoom 130` in `conf/preferences.txt`). Not yet verified.
- Owner on the Brick: **120 % zoom with the 18 px UI font reads well**; the landed planet screen was cut on the
  left (Trading, Job Board, Bank, Spaceport). That screen uses compact_layout's "planet (small screen)" (500 px
  dialog at x = -60, buttons at x = -400 and 280). `make_layout.py` now takes per-interface rules and sources;
  the planet rule centres the dialog and puts the buttons at x = ±322. Preview at 120 % with the owner's save
  (copied from the Brick): planet, trading, bank, shipyard and outfitter fit.
- `patches/0008`: default UI zoom 120 % (capped by `SetZoom`) and default UI font 18 px. Fresh-config preview:
  Settings shows 120 / 18. `tools/preview.sh` only forces the zoom with `-z` now.
- Owner asked to reset the Brick's settings as for a first install. Backed up `conf/` (12 files, pilot "Jaina
  Osborne") to `~/dev/endlesssky-port/backup/brick-conf-2026-12-08/`, deployed binary (md5 a0dcda8f…) and plugin,
  deleted `conf/`.
- Owner: menus selectable now; the start-scenario list and the Gamerules panel weren't. Both drew `ClickZone`
  rows hit-tested only in `Click()`: `patches/0009` (StartConditionsPanel, visible entries as zones) and
  `patches/0010` (GamerulesPanel, same as Preferences). Previewed at 120 %: both screens fit.
- Owner asked for text entry; the firmware shows its own keyboard when it needs text. Searched the Brick: the
  keyboard is part of `nextui.elf` (skins `bg-wifi-keyboard.png`, `search-keyboard-bg.png`), with no separate
  program; PortMaster has none either, and calling it would be firmware-specific (rule 9). So: an in-game
  keyboard, `patches/0011`. Lesson: the dialogs and the conversation panel read characters from `SDL_KEYDOWN`
  (sym + shift), only `Edit` reads `SDL_TEXTINPUT`, so each key sends both, like a physical keyboard (first
  version sent only text: Del worked, letters didn't). Preview with `ES_ONSCREEN_KEYBOARD=1` and mouse clicks:
  delete and typing work in the pilot name. `tools/preview.sh` gained `wheel:N` and passes ES_ONSCREEN_KEYBOARD.
- README.md starts with Endless Sky's own introduction (owner's request).
- Deployed binary md5 466b1926… (conf kept).
- Owner verified on the Brick: start scenarios and Gamerules with the pad, on-screen keyboard (type, delete, accept),
  planet screen complete. New reports: the start scenario's story text can't be scrolled with the pad; with the
  18 px font the contract conversation pushes the name fields below the screen; the D-Pad does nothing in flight.
- `patches/0012`: the right stick only reached the top panel's `Scroll()`, and `ScrollArea` scrolls only under
  the mouse; if the panel doesn't scroll, the event now visits its text areas without the hover check.
- `patches/0013`: endless-mobile bound the D-Pad to deploy/board/cloak/fast-forward in flight. Now it flies
  (FORWARD/BACK/LEFT/RIGHT); B boards (hail is in the L1 radial menu); the radial always opens and offers
  fast-forward. No menu panel reads these commands, so the D-Pad cursor in menus is unaffected. Saved
  `conf/keys.txt` overrides the defaults, so it was deleted on the Brick. Owner: D-Pad flies, L1 radial OK.
- First version of 0013 also auto-scrolled the conversation to the name fields; owner: he wants to scroll himself
  (and read from the start). `patches/0014` drops it and adds L1/R1 page scrolling in conversations (the right
  stick already scrolled them).
- Owner: menus keep their size with font 18; wants 14/16/18. Explained that menus/tables use fixed 14 px
  layouts and the zoom is what enlarges everything; owner chose "zoom + a 16 px option". `patches/0014` adds 16
  to `FONT_SIZES` (default stays 18, index 2); `make stage` makes `plugins/handheld_layout/images/font/
  ubuntu16r.png` from the 18 px atlas (98 glyphs, 36x36 → 32x32, Lanczos, RGBA). Preview: 16 sits between 14
  and 18.
- Owner decision: the minimum supported pad is the Brick Pro's, with two analog sticks. Rule 9, PLAN §4.0 /
  Phase 4 and docs/TESTING.md updated.
- Deployed binary md5 99f146a3… and the plugin (with the font). The owner's saved font index 1 now means 16.
- Owner verified 0012 and 0014 on the Brick: fonts 14/16/18 fine; conversation scrolls with the right stick and L1/R1; the scenario story scrolls with the right stick.
- Owner asked for the controls guide and the keyboard in quantity fields. The "casillas de cantidad" are typeable
  `Dropdown`s (an `Edit`) whose only zone was the drop arrow: `patches/0015` adds a zone on the text part,
  `Edit::OnFocus` shows the on-screen keyboard, and Enter in a focused field leaves it (so the keyboard closes;
  before, Enter fell through to the panel). Preview (outfitter, ES_ONSCREEN_KEYBOARD=1): typed 52 and 5, OK closed.
- While writing the guide: `Command::MENU` was bound to the Guide button, which SDL doesn't see on the Brick, so
  the game menu (save / quit to the main menu) was unreachable in flight with the pad. `patches/0016`: Start =
  menu, Select = map (PLAN's proposal), player info in the L1 radial menu.
- Controls guide in README.md and port/README.md.
- "Lazy texts" idea measured: 1.62 M words in data/, ~740 000 of them prose (backquoted lines); 2 347 missions,
  1 881 conversations. Deferred, reasons in PLAN.md.
- Deployed md5 bde0d800…; the game was running, `conf/keys.txt` deleted (to delete again after the owner quits).
- Owner (2026-12-08): Start/Select and Info in the radial OK; the outfitter's Quantity box can't be selected.
  Cause: 0015 was tested with the mouse. Owner's rule: no mouse in tests, every screen must work with the pad.
- `tools/vpad.py`: a virtual Xbox 360 pad (python3-evdev, uinput in the Colima VM; container run with
  `--privileged --device /dev/uinput`; SDL needs `SDL_JOYSTICK_ALLOW_BACKGROUND_EVENTS=1` because Xvfb has no
  window manager to focus the window). `tools/preview.sh` now accepts only pad steps.
- Pad-only audit, fixes: 0017 child-panel zones in `UI::GetZones`; 0018 the D-Pad drives the panels' own
  left-stick navigation (the job board list ignored it); 0019 the shop swallowed the D-Pad and A in `KeyDown`
  (accepts every key), the sidebar read the real stick (zero for the D-Pad), the cursor started on the
  "Quantity:" label, and zones off the 45-degree cone (the box below Sell) were unreachable; the on-screen
  keyboard now keeps the cursor on its keys. Previewed pad-only: accept a job; outfitter select → Quantity →
  type → Start. Deployed md5 43700b88….
- Owner: make Preferences > Controls fit the pad (or disable it), and drop typing the pilot's name to delete it.
  A plugin can't change the page (drawn in PreferencesPanel.cpp; only the interface layout is data), but
  endless-mobile already had a "Show Gamepad" mode. `patches/0020`: gamepad-only Controls page when a controller
  is connected (condition "gamepad controls" in the "controls" interface hides the gesture box, dropdown and
  Game Controllers button; pad help text), A keeps / Start unbinds while editing, Select cancels dialogs (also
  found: a text dialog couldn't be cancelled with the pad), deletion is an OK/Cancel dialog. Previewed with the
  virtual pad. Deployed md5 b4aca1e7… + interfaces.txt.
- Owner: audit every screen with the pad; hints must name pad buttons (there's no keyboard). Pad-only audit
  with the virtual pad; fixes in patches 0021-0024 (see CLAUDE.md status) and `port/plugin/help.txt`.
  Findings worth remembering: hints are built by `Command::ReplaceNamesWithKeys` from `<command>` names, so one
  code change covers most of them; help/tip nodes in a plugin replace the game's; endless-mobile's panels
  already handle Android's back key (`SDLK_AC_BACK`), so B maps onto it; the info panel's fleet table needs
  750 px and was silently skipped at 4:3 120 %; the build has no RTTI (no dynamic_cast).
- Owner: Bank and Job Board drawn outside the planet box, shifted left. The handheld layout plugin moved the
  planet dialog but not the sub-panels drawn in it; fixed in `tools/make_layout.py` (+60 for trade, bank,
  hiring, spaceport, news; +80 for the job board details, which also get a `from` for align-only sprites) and
  patch 0025 (job board: only Done among the map buttons on narrow screens, title bar fits between the lists,
  B not swallowed by the mission lists). Previewed pad-only; deployed (md5 0902bce3...).
- 2026-12-08, first beta. Owner: prepare everything for the first playable beta (Discord testing thread next),
  emphasis on controls, and make the Brick's F1/F2 assignable. The Brick's pad device ("TRIMUI Player1") lists
  KEY_F1 and KEY_F2 in its key bitmap (`/proc/bus/input/devices`); SDL numbers BTN_* codes first and then the low
  codes, so F1 = b11, F2 = b12 (Menu = KEY_HOMEPAGE = b15, as measured in Phase 0). PortMaster's mapping omits
  them → `port/controller extras.txt` + patch 0026 (matched by GUID and raw button count, so another device with
  the same GUID but other keys is left alone). Verified with the virtual controller, which now also sends KEY_F1/F2:
  assigned in Controls, F1 landed the ship. Controls page cleaned up for the pad. Patches 0027 (SIGUSR1
  screenshot), 0028 (diagnostics), 0029 (job board at 1280x720). PortMaster package: port.json, gameinfo.xml,
  licenses (Debian copyright files from the build image; OpenAL Soft 1.23.1 and libavif 1.0.4 from their tags),
  `make port`, zip 96 MB. Docs rewritten for the beta; beta checklist in docs/TESTING.md §7.
- Owner: job board hard to use with the stick (map vs Accept vs list). Patch 0030: stick = map, D-Pad = lists,
  A on the last one used. Previewed with the virtual pad; deployed.
- 2026-12-08, beta checklist on the Brick (docs/logs/brick-beta-checklist.txt). Owner: everything works except
  Fleet orders (not tried) and F2 (not recognised). Evdev capture on the pad device: F2 sends KEY_F2 = raw
  button 12, as assumed. The log showed the mapping ending in `paddle2:b12crc:84a3`: the extra fields had no
  closing comma and SDL appends `crc:` to the mapping it returns, so the game's own parse dropped paddle2 →
  patch 0031. Lesson: `make port` doesn't re-stage; after `make build` run `make stage port`. Test copy deleted
  (conf backed up on the Mac), fresh package copied by hand (owner preferred that over autoinstall); F2 verified
  by the owner. Screenshot captured on the device in flight (USR1), 640×480, 61 KB → port/screenshot.png. One
  memory reading in flight: RSS 417 MB, MemAvailable 71 MB (above the beta's 50 MB, below Phase 3's 100 MB).
- Owner: default UI font 16 px, not 18 → patch 0032 (`fontSizeIndex` 2 → 1). Deployed (binary replaced by
  rename while the game ran). Owner: drop the beta checklist from docs/TESTING.md → moved into
  docs/logs/brick-beta-checklist.txt.
- Owner: release the zip for the Discord testing thread → GitHub pre-release `beta1` (tag on main, asset
  `endlesssky.zip`, 96 051 977 bytes, SHA-256 c25c9b98…; public download checked: HTTP 200). README and
  docs/testing-discord.md now link it.
- Owner opened the PortMaster Discord testing thread with beta 1:
  https://discord.com/channels/1122861252088172575/1579960924767523017 — linked from README (status, downloads,
  feedback), PLAN.md Phase 8, docs/TESTING.md and docs/testing-discord.md.
- Owner: remove redundant or unneeded text from the docs. CLAUDE.md's status section (a second copy of this log)
  became a short current-state summary; PLAN.md: stale status, superseded proposals (first pad mapping, first zoom
  plan, text-entry options), the launch script copy and an outdated repo tree replaced by the current state;
  README, BUILD.md and TESTING.md tightened (wrong log-line names fixed: `sdl:`, `Added controller`). This log and
  port/README.md (shipped in the zip) kept as they are.
- PortMaster's bot on beta 1: WARN `structure.too-many-files` (3897 files, limit 100: pack bulk data in a .tar.gz
  extracted on first launch), WARN `gameinfo.field` (no `<releasedate>`), INFO no cover.png (the screenshot is
  used). A single gamedata.tar.gz is 94 MB (> 90 MB per file), so `tools/port_zip.py` writes a reproducible
  gzipped tar split in 80 MB parts (2 parts, 87 MB), and `Endless Sky.sh` joins and extracts them on the first
  launch, then deletes them. The bot's sample uses `tar --no-same-owner`, which BusyBox 1.27 (the Brick) rejects;
  plain `tar -xf -` works on the exFAT SD (tested in a scratch folder, removed). `<releasedate>` = 2026-12-08 (owner:
  the port's date in PortMaster). `make port` now fails above 100 files; the zip has 21. Deployed to the Brick as an
  update (gamedata/ removed, parts + new script copied, owner's conf/ kept): the owner launched it, it extracted and
  started. Not checked over SSH afterwards (the SSH socket had closed).
- Beta 2 released (GitHub pre-release `beta2`, zip SHA-256 4c6f5284…, 95 097 669 bytes; public download checked).
  Before release the zip was checked on the Mac: script and gameinfo.xml match `port/`, binary md5 b7302ef6…, and
  the joined parts extract to a tree identical to the staged gamedata/ (3878 files). README and the Discord first
  post point at beta 2; the update post for the thread is in docs/testing-discord.md.
- Owner: drop time estimates (days / weeks per phase) from the docs: the port is developed and maintained over the
  long term. Removed from PLAN.md's phase headings; PLAN.md §4 now says phases are an order, not a schedule.
- Owner: a testing matrix, so it is clear what still needs testing now that beta 2 is out → `docs/TEST-MATRIX.md`:
  platforms × first-session checks, game features on the Brick Pro (pad only), panels × screen sizes in the
  preview, controller variants. Filled only from recorded results (beta checklist, PLAN.md Phase 5 notes, the
  beta 2 update run); beta 2 itself has not been installed through `autoinstall` or started without a `conf/`.
  Linked from README, PLAN.md §4.0, docs/TESTING.md and CLAUDE.md.
- Owner: the Brick Pro row is all checked (they tested it themselves); FPS is hard to measure, rate playability
  instead; the matrix must say what to test without listing platforms in advance, a platform appears only once
  someone reports on it; apply this to every document. A tester reported "works rocknix rp5" with no details.
  → `docs/TEST-MATRIX.md` rewritten: checks A–H for any device (group D = playability: smooth / playable / too
  slow), reports (Brick Pro A–G ✅, H partly; RP5 starts), coverage by hardware kind, preview sizes. README's
  "Wanted" device table replaced by a pointer to the coverage; RP5 row added to *Tested platforms*. PLAN.md
  Phase 6 is now "Playability" (no FPS targets), decision 8. docs/TESTING.md: report template and "slow" symptom
  ask for the rating. docs/testing-discord.md: a follow-up message for short reports. Tester log saved.
- Owner: the checks are too heavy for testers. §1 of docs/TEST-MATRIX.md is now six questions (starts, readable,
  controls, how it plays, stays up, sound and saves) plus optional extras; the reports table, the Discord
  follow-up and the references in CLAUDE.md, PLAN.md, docs/TESTING.md and the RP5 log follow them.
- Owner: the RP5 / ROCKNIX report was on beta 2 (first-launch extraction works there). Matrix, README, tester log
  and CLAUDE.md updated.
- Owner: the matrix should tell testers how to report. §1 now opens with a short note for testers and ends with a
  copy-paste report template and the files to attach (log.txt, conf/errors.txt); docs/TESTING.md §5 points there
  instead of keeping its own template.
- Owner: drop the notes under the reports table of docs/TEST-MATRIX.md (known issues, memory and open items stay in
  CLAUDE.md and PLAN.md).
- A PortMaster dev pointed at the PR template's testing list (CFWs: AmberELEC, dArkOS, muOS, ROCKNIX Libmali /
  Panfrost / Adreno optional, Knulli; resolutions: 480x320 optional, 640x480, 720x720 optional, higher). It is now
  at the top of docs/TEST-MATRIX.md, ticked from the reports (only "higher resolutions": the Brick Pro at
  1024x768; Adreno partly, RP5). It replaces the matrix's coverage table.
- Owner: drop the explanatory text from docs/TEST-MATRIX.md and follow PortMaster's rules. The CFW and resolution
  lists are now copied word for word from PortsMaster/PortMaster-New's .github/PULL_REQUEST_TEMPLATE.md (read
  2026-12-08), ticked only for "Higher resolutions" (the Brick Pro, 1024x768). The Discord first-post draft's
  checkboxes follow the same list.
- Owner: add what was tested on their console to the PR lists as extra items: NXRedux (TrimUI Brick Pro) under
  CFW Tests, 1024x768 under Resolution Tests, both ticked.
- Owner: simplify the Discord first post and add the testing matrix. docs/testing-discord.md now has one short
  first post (beta 2, link to docs/TEST-MATRIX.md, files to attach) instead of the two-part draft; controls are in
  the README.
- RP5 tester (beta 2): "you can mark off rocknix adreno and higher resolution" → both ticked in the matrix's PR
  list; README row and tester log updated.
- RP5 tester: "it worked well i can read it saved" → row 1-5 ✅, 6 partly (sound not mentioned); no more
  questions for them.
- Owner: the screen-size table is for any source (preview, the Brick, testers), ticked as sizes get tested →
  "3. Screen sizes", no preview/device labels, columns from smallest to largest.
- Owner: mark the panels a normal game shows at 1920x1080 from the RP5 report → main menu, planet, map, flight HUD.
- Owner: never put notes or comments in the test matrix → footnotes removed; CLAUDE.md rule 11.

## 2026-12-10

- PortMaster tester Ganimoth (The Crew), relayed by the owner: ✅ on RG353V dArkOS, RG351V AmberELEC, RGSP muOS,
  RG CubeXX Knulli and X55 ROCKNIX (Libmali and Panfrost); on dArkOS the port doesn't exit properly, a known
  gptokeyb2 problem, and they asked for `$GPTOKEYB2 "endlesssky" -c "./endlesssky.ini" &`.
  → `port/Endless Sky.sh` changed as asked (the likely cause: `endlesssky.aarch64` is longer than the kernel's
  15-character process name). Tester log `docs/logs/testers/2026-12-10-ganimoth-multi-cfw.txt`; matrix: every
  required CFW plus 640x480 and 720x720 ticked, one row per device; README *Tested platforms* rows; PLAN.md
  Phase 8; CLAUDE.md status and pitfall. The fix is not yet in a zip nor re-checked on the Brick.
- Owner: add `"reqs": ["analog_1", "analog_2"]` to `port.json` (the game needs both sticks; their Brick Pro and
  Hammer Pro have them). Names checked in PortMaster-GUI: `device_info.txt` adds the capability `analog_<n>` for
  each stick. Risk to check on the Brick: its `control.txt` says `ANALOG_STICKS=0`; if PortMaster's capabilities
  come from that, the port would be hidden there.
- Release review: sparse clone of PortsMaster/PortMaster-New (`~/dev/PortMaster-New`, tools and .github only) and
  PortMaster-GUI. Read AGENTS.md and the PR template again. `ports/endlesssky/` laid out from the zip;
  `build_release.py --do-check`: no errors or warnings. shellcheck -S error clean, LF endings, screenshot
  640x480 / 61 KB, genres valid, binary GLIBC_2.29 / GLIBCXX_3.4.26. `make port` now also runs shellcheck and
  checks the screenshot. port/README.md: the "Beta" paragraph replaced by the tested CFWs and screen sizes.
- SSH to the Brick with `expect` failed again (password prompt answered, no login): the owner opens the socket.
- Owner: polish pass for the first release; the owner does the visual and Brick tests, I check code, docs and
  packaging. The owner thinks the known issues are fixed: the conversation's name labels use the 14 px font since
  `patches/0014`; the panel's left position is upstream's layout (`ConversationPanel.cpp` draws from
  `Screen::Left()`). Both known issues stay listed until the owner re-checks them.
- Code review of the 32 patches (`git diff e97bd6d HEAD` in the clone, 45 files, +1295 / -139): on-screen keyboard,
  UI event routing (D-Pad, B = back, A on zones), radial menu and Fleet orders, controller extras, startup
  diagnostics, SIGUSR1 screenshots, preferences, shops, job board, map, player and ship info, logbook, dialogs,
  conversation name pre-fill. No crash or logic bug found; checked in particular that ShipInfoPanel's pad weapon swap
  can't index a weapon of another ship (`UpdateInfo()` resets `padSwapIndex`), that the menu commands without icons
  only draw no icon, and that the 14/16/18 font setting is clamped. Cosmetic, left as is (a rebuild for comments
  isn't worth it): `Screen.cpp`'s comment names the plugin "portmaster layout" (it is `handheld_layout`).
  endless-mobile's compact_layout plugin logs "about.txt is deprecated": upstream's file, harmless.
- Packaging bugs fixed in `tools/port_zip.py`: the data tar kept each file's date, and `make stage` renews them, so
  every build gave new 80 MB parts (now a fixed date: verified identical after touching every staged file);
  `port.json` went into the zip with mode 600 and the stored entries had no file type (now regular files, 644).
- Owner: a release folder in the repo with what the zip holds, unpacked. `make release` writes
  `release/endlesssky/` (the PR's `ports/endlesssky/`: 21 files, 94 MB, binary and data parts) and `make pmcheck`
  runs PortMaster-New's `build_release.py --do-check` on it: clean. CLAUDE.md rule 4 now names this exception;
  `.gitattributes` marks its files binary. Zip SHA-256 d68de775…, binary md5 b7302ef6… (unchanged since beta 2).
- Owner: name the package `endless-sky`. Not done: PortMaster's AGENTS.md wants the port folder "lowercase, no
  dashes or underscores" and the binary named after it; the player already sees "Endless Sky". Told the owner;
  recorded as a pitfall in CLAUDE.md.
- Owner: show "@mandresve" as porter on the main menu, near the version. Data only, no rebuild: the version string
  is an element of the "menu background" interface, and a plugin's interface without "overwrite" is merged into
  the game's one (`Interface::Load` appends elements). `port/plugin/porter.txt` adds "Porter: @mandresve" just
  above the version, same style (18 px, black outline, medium colour); `make stage` copies it into the
  handheld_layout plugin. Not previewed (visual checks are the owner's). Zip SHA-256 dd213d3e…; `make pmcheck` clean.
- Brick (owner opened the SSH socket): `DEVICE_CAPABILITIES="1024x768 1gb 4:3 aarch64 analog_0 analog_1 analog_2
  hires power restore rumble vulkan"` in `device_info_trimui_trimui_brick_pro.env`, so `reqs` analog_1 / analog_2
  keep the port listed there. The owner's `conf/` (12 files) was copied to
  `~/dev/endlesssky-port/backup/conf-2026-12-10-before-reinstall/` before anything was removed.
- Owner: remove the port and install it again by hand, without the previous data (not through autoinstall). Removed
  `Roms/Ports (PORTS)/Endless Sky.sh` and `.ports/endlesssky/` (conf included); copied the zip's content
  (zip SHA-256 dd213d3e…): the script to `Roms/Ports (PORTS)/`, `endlesssky/` to `.ports/endlesssky/`. md5 of the
  binary, both data parts and the script checked on the device. No `conf/` and no `gamedata/`: the first launch
  extracts the data. Waiting for the owner's run.
- Owner, first run of the clean install: the "Please wait" card doesn't move and looks frozen, but the data was
  extracted and the game started fine. portmsg (PortMaster's message tool, `--wait` mode) has no progress bar:
  the card is static until it is closed. Fix: `tools/port_zip.py` packs `gamedata/` as ten separate `.tar.gz`
  (`gamedata.00.tar.gz` … `.09`, about the same uncompressed size each, reproducible, 29 files in the zip) and
  `Endless Sky.sh` extracts them one by one with `pm_message "Extracting game data: N %"` (0 … 90 %). Tested on the
  Mac with stubbed pm_message (ten messages, content identical to the staged data, parts deleted) and with BusyBox
  1.27 in Docker (3879 files); shellcheck and `make pmcheck` clean. Not yet run on the Brick: the owner was playing
  the previous build, so it was not reinstalled.
- Owner: the on-screen keyboard sometimes covers dialogs, and while it is open some dialogs lose the focus (the
  gamepad cursor is trapped on the keys: `TrapGamepadCursor`). `patches/0033`: L1 hides the keyboard and shows it
  again (a "Hide (L1)" key in the bottom row; hidden, only a "Keyboard (L1)" tab at the bottom). Hidden, it lets
  every other button, the D-Pad and the cursor through to the panel below, so the dialog is navigated as without
  a keyboard; A on a text field shows it again (`Show()` un-hides the open one). After hiding or showing, the cursor
  goes to the nearest zone (of the dialog, or a key), so A can't act where the keys were (DialogPanel's "A off the
  buttons presses OK"). Built (binary md5 217c895b…, same NEEDED and symbol versions), patches 0001–0033 (the old
  ones only renumbered "/33"), zip SHA-256 0733ca5b…, `make pmcheck` clean. Not run yet: the owner tests it.
  READMEs' "Typing" paragraph mentions L1.
- Owner: remove the port again, keep nothing, reinstall by hand. Removed script and `.ports/endlesssky/` (the game
  was not running); copied zip 0733ca5b… (binary 217c895b…, ten data parts, patches 0001–0033); md5 of the binary,
  every part and the script match the Mac's. Waiting for the owner's run of the test list.
- Owner, clean install of the 0033 build: the percentage advanced, but at every update the screen went black for
  about a second while it redrew, and the card's "bar" never moved; then the extraction finished normally.
  Everything else on the test list worked. Cause: portmsg can't change an open card (no stdin, signal or file
  input; its README recommends one `--wait` card around an extraction), so each `pm_message` killed one portmsg and
  started another, releasing and re-taking the display; the "bar" is the card's decorative divider. Reverted to the
  beta 2 extraction (one message, `cat` of two byte-split parts into `gunzip | tar`, tested by the testers on seven
  devices) with clearer text: "Extracting the game data (first start only). It takes a few minutes, and this
  screen stays as it is until the game starts." `tools/port_zip.py` back to the split tar, keeping the fixed dates
  and file modes. Zip SHA-256 8b263de4…, 21 files; `make pmcheck` clean. CLAUDE.md pitfall added.
- My mistake: the previous zip was built with `make port release` only, so it carried the staged ten-part script
  with the two-part data (the game would have reported "No game data found"). Caught on the device by checking
  the script before the owner ran it; rebuilt with `make stage port release`, reinstalled clean (script, binary and
  both parts md5-checked). `make port` now re-copies the launch script and the `.ini` from `port/`.
- The parts still changed on every `make stage` with the same data: ImageMagick writes a tIME chunk (the build's
  time) into the generated 16 px font. `-define png:exclude-chunks=date,time` → the parts are now identical across
  two full `make stage port release` runs. (The Brick's install has the parts from just before this fix: same data
  except that PNG chunk.)
- Owner: review all the docs and make the controls explicit; a controls tutorial in the game if possible (scrolling
  with the right stick, L1 / R1 pages, switching focus with a stick aren't intuitive); apply 0rbe's lessons; final
  pass for the first release and the PortMaster PR. Owner's Brick run of the 0033 build: everything else on the
  test list works.
  - In-game tutorial, using the game's own first-time help (shown once; Preferences > Settings > "Reactivate
    first-time help" shows them again): `patches/0034` shows three new topics with a controller — "conversations"
    (first conversation: right stick, L1 / R1 pages, answers, name fields), "landing" (first landing: planet
    buttons, B, L1 player info, Select map, Start menu, how to replay help) and "on-screen keyboard" (first time it
    opens: shortcuts, L1 hides it). `port/plugin/help.txt` adds those texts, flight controls at the start of
    "navigation", the job board's controls to "jobs" and typing to "bank". Built (md5 f8eec712…), not run yet.
  - READMEs (repo and port): Controls rewritten as "Everywhere", "In flight" and "Screens with their own controls"
    (landed, conversations, keyboard, map, job board, shops, trading, player and ship info, Controls page).
  - 0rbe's lessons applied: its PortMaster notes, PR text and release runbook read. `build_gameinfo.py` clean;
    `build_release.py --quick-build endlesssky` builds a zip identical to ours file by file except the README's name
    (theirs `endlesssky.md`), as with 0rbe. PR text in `docs/release/portmaster-pr.md` (template sections, AI
    disclosure, every non-standard script line explained, tests from the matrix, "I read AGENTS.md" left for the
    owner); steps in `docs/release/release-runbook.md` (GitHub release first, then the PR from a sparse clone of
    upstream pushed to the fork, both on the owner's go).
- 2026-12-10, release 0.11.4. Owner: they read AGENTS.md; reinstall from scratch; release date today; a cover of
  the main menu; the version is 0.11.4 (Endless Sky's latest).
  - Clean manual reinstall on the Brick (21 files md5-checked); the owner's run passed: "Todo funciona excelente"
    (`docs/logs/brick-2026-12-10-release.txt`).
  - The first menu capture showed the build stamp 0.11.4-64-33-ge517fa1: `make build` had configured before the
    0034 commit (`git describe` runs at configure). Rebuilt (0.11.4-64-34-g1a415b1, md5 9d7012f0…), binary
    swapped on the SD card, the menu captured again with SIGUSR1 → `port/cover.png` (640×480, 192 colours, 84 KB),
    `port.json` `image.covers`, Makefile copies and checks it. BMPs deleted from the Brick.
  - `<releasedate>` 20261210; README badge, links and status for 0.11.4; dArkOS row: fixed in 0.11.4, re-check
    pending; Brick rows in README and the matrix.
  - `make port release pmcheck` clean (22 files), `build_gameinfo.py` clean, `--quick-build` = ours except the
    README's name. Zip SHA-256 54e8a133…. GitHub release `v0.11.4` created (owner: "hagamos el release").
- 2026-12-10, after the release. monkeyx-net (PortMaster porter) wrote on Discord that he had been working on Endless
  Sky. His `PortMaster-Build-Templates` repo (`recipes/ports/endlesssky`, `new_ports/endlesssky`, first commit
  2026-12-09) builds upstream 0.11.4 for aarch64 and x86_64, with gptokeyb keyboard/mouse emulation, a Love2D data
  extractor and memory-saving preferences by default; no PR. He said he will not submit his port. The owner's reply
  offers help (our patches are GPL; the 15-character gptokeyb2 process name issue on dArkOS also hits his script).
  The owner had a WIP entry on Discord and moved it to completed with the release.
- PortMaster PR opened (owner: "hagamos el pr a portmaster"): PortsMaster/PortMaster-New#2939, "New Port: Endless
  Sky". Template and AGENTS.md re-read (unchanged since 2026-12-07); sparse clone of upstream (9391794), branch
  `endlesssky`, `release/endlesssky/` copied to `ports/endlesssky/` (22 files), `build_release.py --do-check`:
  New 1, Broken 0, no warnings; pushed to the fork (GitHub's 50 MB advisory for the 80 MB data part; the repo uses
  no LFS). "I read AGENTS.md" ticked (the owner read it).

## 2026-12-12 — PR #2939 review: no `.ini`, game's release date

- Review findings: (1) `endlesssky.ini` had no settings; gptokeyb2 only needs the process name for the exit, and
  without `-c` it maps nothing. The file is gone and the script runs `$GPTOKEYB2 "endlesssky" &`. (2)
  `<releasedate>` must be the game's first release, not the port's: now `20150417T000000`, Endless Sky's first
  GitHub release (v0.7.9, published 2015-04-17; Steam/GOG list 2015-10-30).
- `make stage port release pmcheck`: 21 files, New 1, Broken 0, no warnings; data parts unchanged. Pushed to the
  PR branch. The exit without the `.ini` is not yet re-checked on a device.
- Review finding `port.json.generator`: `port/port.json` is now the file the owner made with PortMaster's JSON
  generator (https://portmaster.games/tools/json-generator/): `image: null` (build_release.py fills it from
  screenshot.png / cover.png), genres in the generator's order. The generator's `store` entry (the port's own repo)
  was left out on the owner's choice: `store: []`, the game is free and ships whole. `items_opt` was already `[]`.
  pmcheck: New 1, Broken 0. Pushed to the PR branch.
- Owner: bring the `v0.11.4` release up to date with the PR review. The published `endlesssky.zip` (2026-12-10,
  SHA-256 54e8a133…) still had `endlesssky.ini`, the `-c` in the script, `<releasedate>` 20261210 and the old
  port.json. Rebuilt with `make port` (no rebuild of the game: binary md5 9d7012f0…, same data parts); unzipped
  through `make release` into a scratch folder it equals `release/endlesssky/` file for file (21 files). Asset
  replaced with `gh release upload --clobber`: SHA-256 ff68f1dc914a7fbfe6ec740d0f686e6fae86d41f2dbabb7ce1694f2ec775fcec
  (GitHub's digest matches). Release notes untouched (they name no checksum or ini).

## 2026-12-13 — PR #2939 review, round 2: `gamedata.7z`, `port.json` as written

- Review findings: (1) the first start ran `cat … | gunzip -c | tar -xf -`, which keeps the archive's owners on
  some CFWs (the fix suggested `tar --no-same-owner`, which BusyBox 1.27 on the Brick lacks, or PortMaster's own
  7zzs). Owner's choice: 7z. `tools/port_zip.py` now packs `gamedata/` with `7zz` (`brew install sevenzip`;
  `-mx=9 -mmt=2 -mtc=off -mta=off`, fixed dates on a temporary copy): one `gamedata.7z` of 68 MB (the `.tar.gz` was
  88 MB in two parts), byte-identical across runs (md5 9878a727…). `Endless Sky.sh` extracts it with
  `"$controlfolder/7zzs.$DEVICE_ARCH" x -y -bd -o"$GAMEDIR"`, with an error card if `7zzs` is missing (old
  PortMaster), then deletes it. (2) `port.json` in the zip had `items_opt: null`: `port_zip.py` normalized it the way
  build_release.py writes `ports.json`. It now ships `port/port.json` byte for byte (`items_opt: []`).
- `make port release pmcheck`: 20 files, New 1, Broken 0, no warnings. `7zz x` of the archive equals the staged
  `gamedata/` (`diff -r`). Zip SHA-256 b79601b8…. Not yet run on the Brick; not yet pushed to the PR branch.
- Brick (owner: install by hand and test): the owner's `conf/` backed up to
  `~/dev/endlesssky-port/backup/conf-2026-12-13-before-7z/`, the old port folder removed (its `Endless Sky.sh` was
  already gone), the new zip's files copied, `conf/` restored; `gamedata.7z` md5 matched. Owner: "funciona todo ok".
  `log.txt` (`docs/logs/brick-2026-12-13-7z.txt`): 7zzs 24.09 "Everything is Ok", 3879 files, the archive deleted,
  files owned by root, the game started at 1024×768 and quit through gptokeyb2 (Select + Start, no `.ini`).
- Pushed to the PR branch (`endlesssky` of the fork, f2c3099 on a823ba3; `--do-check`: New 1, Broken 0, no
  warnings; GitHub's 50 MB advisory for the 65 MB `.7z`). PR text updated (20 files, the 7zzs block, the file list).
- Owner: regenerate the release. The `v0.11.4` asset `endlesssky.zip` replaced (`gh release upload --clobber`) with
  the zip tested on the Brick: SHA-256 b79601b84040a4c63bf08bf72625644243e2a316bd1b02f06913615d40c259b6 (GitHub's
  digest matches), 20 files, 68 MB; unzipped through `make release` it equals `release/endlesssky/`. Release notes
  untouched (they name no checksum or archive format).
