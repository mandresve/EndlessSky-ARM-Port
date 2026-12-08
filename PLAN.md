# PLAN — Porting Endless Sky to PortMaster (TrimUI Brick Pro and similar devices)

**Date:** 2026-12-06 · **Status:** Phase 0 done; Phase 1 in progress.
**Scope (owner's decision, 2026-12-06):** the PortMaster release only. **No NextUI pak.**
**Goal:** publish Endless Sky in PortMaster's official catalogue (`PortsMaster/PortMaster-New`) as a *Ready to Run* (RTR) port, playable with a gamepad, working on the Brick Pro (1024×768, 1 GB) and on the other devices and CFWs the PR template requires.

**Language:** every document and `.md` file in this repository is written in English, strictly.

Legend: ✅ verified (code, repo or catalogue, 2026-12-06) · ⚠️ to be verified · 🔁 reused from 0rbe

---

## 0. Summary in 10 lines

1. **Code base: the `thewierdnut/endless-mobile` fork (branch `android`, pinned to release `64`)**, not upstream. It has gamepad support, a gamepad cursor, a radial menu, UI zoom below 100 % and ETC2-compressed textures (`.ktx`). Upstream rejected gamepad integration (PRs #7132 and #12016 closed unmerged).
2. **Build:** native arm64 Docker on Colima (🔁 as in 0rbe), but with an **Ubuntu 20.04 + `g++-10` image** (the Brick tops out at GLIBCXX_3.4.28, measured in Phase 0), not the `tg5040-toolchain` (GCC 8.3 can't compile C++20, which Endless Sky requires).
3. **Graphics:** `ES_GLES=ON` (GLES 3.0 context). CMake must be patched to link `libGLESv2`/`libEGL` by SONAME instead of GLVND (`libOpenGL`).
4. **Third-party libraries linked statically** (png, jpeg, mad, flac, minizip, avif, uuid, openal-soft). Only SDL2, GLES/EGL and libc/libstdc++ stay dynamic, as PortMaster requires.
5. **Memory (1 GB shared by CPU and GPU):** ETC2 images (4× less VRAM than RGBA) + deferred image loading on by default. Measured in Phase 3.
6. **Small screens:** endless-mobile's UI zoom goes down to 50 %, so 640×480 and 1280×720 fit (small text). Upstream now only **warns** when the screen is smaller than 1024×768; it no longer refuses to start.
7. **Controls:** SDL's GameController API with PortMaster's controller mapping, gptokeyb2 only for the exit hotkey. Minimum pad: the Brick Pro's, with two analog sticks (owner, 2026-12-08); the D-pad also flies the ship.
8. **Port folder:** `endlesssky/`, binary `endlesssky.aarch64`, data in `gamedata/`, saves in `conf/` through `--config` (no symlinks).
9. **Reused from 0rbe:** the infrastructure — Colima/Docker, the `Makefile` structure, the launch script, `port.json`, `gameinfo.xml`, `tools/port_zip.py`, the packaging checks, the testing-thread template and the hardware facts.
10. **Phase 0 measured (2026-12-06):** libstdc++ up to GCC 10, GLES 3.2, textures up to 8192 px, ETC2 and ASTC available, ~750 MB free RAM, SDL's A = the physical A button. Results in Phase 0.

---

## 1. Verified facts the plan depends on

### 1.1 Endless Sky upstream (`endless-sky/endless-sky`, commit `24426e8`, 2026-12-05)

| Fact | Consequence |
|---|---|
| ✅ `CMAKE_CXX_STANDARD 20`. Uses `<ranges>` (52 files), `contains()`, `starts_with`/`ends_with`, `consteval`, `<numbers>`; no `<format>`. The docs ask for Ubuntu ≥ 22.04 / Debian 12 (or vcpkg on older distros). | GCC 10 probably suffices (with minor patches); GCC 11 surely. 0rbe's GCC 8.3 toolchain won't do. |
| ✅ Dependencies: SDL2, libpng, libjpeg, **libavif**, OpenAL, **libmad**, **FLAC++**, **minizip**, zlib, libuuid, Threads. | More than the earlier plan listed (avif, FLAC and minizip were missing). |
| ✅ `ES_GLES` → `#include <GLES3/gl3.h>`, a **GLES 3.0** context, and alternative `.gles` shaders. CMake: `find_package(OpenGL REQUIRED OpenGL EGL)` → links `OpenGL::OpenGL` (GLVND). | Patch: link `GLESv2` + `EGL` directly (handheld CFWs rarely ship GLVND ⚠️). |
| ✅ Official preset `linux-gles-ci` (vcpkg + `ES_GLES=ON`). | A CI-tested way to build the dependencies exists. |
| ✅ `GameWindow.cpp`: `minWidth = 1024; minHeight = 768`, but today it **only logs a WARNING** and carries on. | 640×480 is no longer impossible; the question is whether the UI fits. |
| ✅ **No `@2x` sprites** in the repo any more (0 files). `images/` = 344 MB (6266 PNG + 659 JPG), `sounds/` = 45 MB (wav), `data/` = 11 MB. | The earlier "drop @2x" lever no longer exists. |
| ✅ Preference `"Defer loading images"` (off by default): defers `land`, `thumbnail`, `outfit`, `scene`, `star`, `planet`. Landscapes (`land`) are always deferred (at most 20 in memory). | Turn it on by default in the port. |
| ✅ Arguments `--resources <dir>` and `--config <dir>` (`source/Files.cpp`). | Data and saves inside the port folder without symlinks (a PortMaster rule). |
| ✅ The tallest sprite is **42×8000 px** (`images/effect/dragonflame+0.png`). | Fits the Brick (8192, Phase 0); ⚠️ may exceed `GL_MAX_TEXTURE_SIZE` on other GPUs. |
| ✅ Upstream has no GameController support (no `SDL_GameController` in `source/`). | Gamepad support has to come from endless-mobile. |

### 1.2 endless-mobile (`thewierdnut/endless-mobile`, branch `android`, release `64` of 2026-11-25; latest commit `e5c9024f` of 2026-12-06)

| Fact | Consequence |
|---|---|
| ✅ GPL-3.0, very active (178★, on F-Droid). Based on ES **0.11.4** (the latest stable release). 439 commits ahead of and 99 behind upstream `master`. | We start from stable content (0.11.4), not 0.11.5-dev. |
| ✅ `source/GamePad.{h,cpp}` (805 lines): GameController API, dead zone, axis-as-button threshold, remapping, calibration and extra mappings in `Files::Config()`. Calls `SDL_Init(SDL_INIT_GAMECONTROLLER)` in `main.cpp`, so SDL reads PortMaster's mapping on its own. | PortMaster's mapping should work without extra code ⚠️ (check in Phase 4). |
| ✅ `GamepadCursor` (a cursor that jumps between UI options), `GamepadPanel` (in-game pad setup), `RadialSelectionPanel` (radial menu), `Command::FromTrigger`/`controller_button` in `keys.txt`. | Menu navigation with a pad is already solved. |
| ✅ `Screen::SetZoom`: minimum zoom **50 %** (upstream: 100 %). The logical UI is `RAW × 100 / zoom`. | 640×480 at 60 % zoom → 1066×800 logical ≥ 1024×768. |
| ✅ `source/image/KtxFile.cpp` + `Etc2RGBA.h`: loads `.ktx` (ETC2 RGBA, `0x9278`) on every platform, not only Android. Tool `android/app/jni/src/texture_tool/` (etc2comp) converts PNG → KTX. The repo already holds **3394 `.ktx` = 299 MB** in `android/app/src/main/assets/endless-sky-data/images/`, and the sounds as **mp3 (3.4 MB** against 45 MB of wav). | Reuse the Android asset pipeline: less VRAM and a smaller package. |
| ✅ The Android build uses neither avif nor FLAC (its `jni/CMakeLists.txt` builds png, jpeg, openal-soft 1.22, SDL2 2.0.20 and minizip). | avif/FLAC could be dropped from the port if they get in the way. |
| ✅ No on-screen keyboard (Android uses the system IME). | Text entry (pilot name, renaming ships) needs a solution. See Phase 4. |

### 1.3 PortMaster (AGENTS.md and the PR template, read 2026-12-06)

- ✅ Endless Sky is **not** in the catalogue (1537 ports; `./tools/check_catalog.sh "endless sky"`).
- ✅ Layout: `endlesssky/` (lowercase, **no dashes or underscores**), binary `endlesssky.aarch64`, `endlesssky.ini` (gptokeyb2), `libs.aarch64/` (only what `ldd` reports missing), a flat `licenses/` with `LICENSE.<component>.txt`, data in `gamedata/` or `assets/`.
- ✅ **Never bundle or statically link** `libSDL2`, `libc`/`libstdc++`/`libpthread`/`librt` or `libGL`/`libEGL`/mesa. Any other library may be linked statically.
- ✅ **gptokeyb2 with an `.ini`** (classic gptokeyb with a `.gptk` is only for older ports). `$GPTOKEYB2 "$BINARY" &` gives the Select+Start exit, and `-x` suits games that read the pad.
- ✅ **Nothing may come before the PortMaster header** in the `.sh`: line 1 is `#!/bin/bash` and what follows is directly the `XDG_DATA_HOME=…` / `controlfolder` block. No comments (not even an author signature), variables or `cd` before it. *(Rule given by the owner on 2026-12-06. 0rbe's `0RBE.sh` breaks it: it has `# Orbe — Developed by @mandresve` right after the shebang.)*
- ✅ Script: standard header, `get_controls`, `$ESUDO`, `pm_platform_helper`, `pm_finish`, `bind_directories` for saves. No `trap`/`pkill`, no `SDL_VIDEODRIVER`, no branching on `CFW_NAME`. `shellcheck -S error`, LF line endings, the `.sh` committed as 644.
- ✅ Screenshot and cover **640×480, < 100 KB, captured on a real device** (rendering them on the Mac, as 0rbe's `make port-shots` does, is no longer accepted).
- ✅ No file over **90 MB** (split with `tools/build_data.py`). No symlinks, no `.gitkeep`.
- ✅ Testing: CFWs AmberELEC, dArkOS, muOS, Knulli and ROCKNIX (Libmali/Panfrost); resolutions **640×480** (required), 480×320 and 720×720 (optional) and ≥ 1280×720. CPUs: rk3326, rk3566, h700, **a133p**, sd865, sd662. **Ports built around a single device are rejected.**
- ✅ The PR must state which parts an AI wrote, and the porter must be able to explain every non-standard line.

### 1.4 Target hardware (from 0rbe, verified on the device on 2026-11-15) 🔁

- Brick Pro: Allwinner **A133P** (4× A53 @ 1.8 GHz), **PowerVR GE8300** (GLES 3.2), **1 GB** shared by CPU and GPU, 1024×768 @ 60 Hz, two sticks (L3/R3), L1/L2/R1/R2, a vibration motor.
- Stock firmware (TinaLinux 4.9.191): **glibc 2.33** (`ld-2.33.so`), **SDL2 2.30.8** in `/usr/trimui/lib` (also SDL2_image/mixer/ttf). libstdc++ up to **GLIBCXX_3.4.28** (GCC 10) and OpenAL Soft 1.20.1 on NXRedux ✅ (details in the Phase 0 results).
- Raw buttons (NextUI `platform.h`): A=1 B=0 X=3 Y=2 L1=4 R1=5 SELECT=6 START=7 MENU=8 L3=9 R3=10 MENU_ALT=15; L2/R2 are axes 2/5; sticks on axes 0/1 and 3/4; D-pad = hat 0.

---

## 2. What is reused from 0rbe

Source: `~/Library/CloudStorage/OneDrive-uptc.edu.co/Documentos/R&D Personal/Trimui_Orbe/`

| From 0rbe | Used for in Endless Sky | Adaptation |
|---|---|---|
| `Makefile` (targets `tg5040`, `port`; `docker run … make X-native`) | Skeleton of the port's `Makefile`: `image`, `src`, `patches`, `build`, `assets`, `port` | Own Ubuntu 20.04 image instead of `tg5040-toolchain`; CMake + Ninja build |
| `docs/BUILD.md` (Colima: `colima start --cpu 4 --memory 4 --vm-type vz`) | The same flow on the Mac | Raised to `--cpu 6 --memory 8` (ES with LTO needs more RAM) |
| `port/0RBE.sh` | Template for `Endless Sky.sh` | **Drop the signature comment** (nothing before the header), gptokeyb2 + `.ini`, `LD_LIBRARY_PATH` to `libs.aarch64` (if needed), `--resources`/`--config` |
| `port/port.json`, `port/gameinfo.xml`, `port/README.md` | Port metadata | Genre `simulation`/`adventure` ⚠️ (validate against `util.py`), `rtr: true`, measured `min_glibc` |
| `tools/port_zip.py` | Release zip with `build_release.py`'s layout | Unchanged (already generic on the folder name). Add > 90 MB splitting with PortMaster's `build_data.py` |
| `make port` checks (CRLF, valid JSON, zip layout, 644/755 permissions) | Same | Add `shellcheck -S error`, `find -type l`, screenshot < 100 KB, no file > 90 MB, the binary's `ldd` |
| `src/pak/launch.sh` (diagnostic log, `ls` of libraries, `uname`) | Commands of `probe/probe.sh` (Phase 0, over SSH) | Dump libstdc++, GL/AL libraries and GLES info |
| `src/input_sdl.c`: detects `SDL_GAMECONTROLLERCONFIG`, falls back to the raw tg5040 table and `ORBE_RAW_JOYSTICK` | Only if PortMaster's mapping failed on the Brick: **build an SDL mapping line for the Brick** from the button table and pass it with `SDL_GameControllerAddMapping` | Not needed: the Brick's mapping is correct (Phase 0) |
| `src/input.c`: dead zone 0.18, stick as D-pad with 0.6/0.4 hysteresis, auto-repeat 0.35/0.08 s, emergency exit START+SELECT 1 s | Starting values for endless-mobile's `GamePad` (`DeadZone`, `AxisIsButtonPressThreshold`) | Constants and criteria only; endless-mobile provides the logic |
| `src/cursor.c`: analog curve (exponent 1.6), D-pad ramp 420→900 px/s, slow mode ×0.35 | If the map or the panels need a free analog **cursor** besides endless-mobile's jumping cursor | Rewrite in C++ inside `GamepadCursor` ⚠️ (only if Phase 4 calls for it) |
| `src/haptics_dev.c` (motor through sysfs on the Brick, SDL rumble elsewhere) | **Optional P3:** vibrate on taking damage or jumping | Out of scope for v1 |
| `ORBE_DEBUG_INPUT` | The same: log pad events to `log.txt` to diagnose the mapping | endless-mobile already has `GamePad::DebugEvents`; expose it through an environment variable |
| `docs/PORTMASTER.md`, `testing-discord.md`, `readme_testing.md` | Templates for the Discord testing thread and the table of checked rules | New content; same structure |
| 0rbe's CLAUDE.md (rules, "before saying it's done", pitfalls) | The port's `CLAUDE.md` (created in Phase 1) | Format only; own rules |
| 0rbe's testing (Retroid Pocket 5, ROCKNIX, 1920×1080, sway, DualSense): not fullscreen on 16:9 (a viewport reset), a re-zipped archive that didn't autoinstall; other devices, CFWs, screen shapes and pad mappings break what the developer's device never shows | **Compatibility support from the start** (§4.0, `docs/TESTING.md`): startup diagnostics in the log, no device branches, a tested-platforms table in the README | Planned per phase, not only in Phase 8 |
| Pitfalls already hit: OneDrive timestamps leaving stale binaries, a zip with an enclosing folder breaking autoinstall, the SDL viewport on 16:9 | Avoid them from the start | Sources and build live **outside OneDrive** (see §3) |

**Not reused:** 0rbe's game code (C99 with the SDL renderer; Endless Sky is C++20 with OpenGL), the `tg5040-toolchain` (GCC 8.3) for the game itself, and `make port-shots` (PortMaster requires screenshots captured on the device).

---

## 3. Working layout

**Git repository `EndlessSky-ARM-Port`** (decided 2026-12-06): public on GitHub, account `mandresve`, GPL-3.0. The local copy is **this OneDrive folder**. So OneDrive doesn't sync hundreds of MB, the repo holds only light files (plan, packaging, patches, scripts). endless-mobile's sources and the build live **outside OneDrive**, in `~/dev/endlesssky-port/`, and the exact starting commit is pinned in `UPSTREAM`.

```
~/Library/CloudStorage/OneDrive-uptc.edu.co/Desktop/test/   ← git repo EndlessSky-ARM-Port (GitHub: mandresve)
├── PLAN.md                             this file
├── README.md                           repository overview
├── LICENSE                             GPL-3.0
├── UPSTREAM                            endless-mobile repo, branch, release and commit (release 64 = e97bd6d0)
├── CLAUDE.md                           rules and commands (created in Phase 1)
├── Makefile                            image | src | patches | build | check-bin | shell (later: assets | port | check)
├── docker/Dockerfile                   build image (Ubuntu 20.04 arm64, g++-10)
├── patches/                            `git format-patch` series on top of UPSTREAM: the port's changes to the game
├── port/                               Endless Sky.sh, port.json, gameinfo.xml, README.md, endlesssky.ini,
│                                       screenshot.png, cover.png, licenses/
├── probe/                              probe.sh (platform probe over SSH), glesinfo.c, padtest/ (dev-only port)
├── tools/                              check_catalog.sh, later port_zip.py (🔁 from 0rbe) and check_port.sh
└── docs/                               BUILD.md, PORTMASTER.md, CHANGELOG.md, logs/ (decisions and device logs)

~/dev/endlesssky-port/                  ← LOCAL, outside OneDrive and outside the repo
├── endless-mobile/                     endless-mobile clone at the UPSTREAM commit, local branch `portmaster`
│                                       (`make patches` exports its commits to patches/; `make src` re-applies them)
├── build/                              CMake output (inside the container)
├── bin/                                small tools built for the device (glesinfo)
└── out/                                assembled port: out/endlesssky/ (PR folder) and out/endlesssky.zip
```

Flow: changes to the game are commits on the `portmaster` branch of the local clone. `make patches` exports them to the repo, and `make src` rebuilds the clone from `UPSTREAM` + `patches/` (this also serves the "Compile" section of the PortMaster README). The `~/dev` paths can be changed through `Makefile` variables.

---

## 4. Phases

Each phase ends in something that can be checked. Checkboxes are tasks; "**Done when**" is the acceptance criterion.

### 4.0 Cross-cutting — compatibility support (other devices, CFWs, screen shapes, pad mappings)

Process and details: [`docs/TESTING.md`](docs/TESTING.md). The README's **Tested platforms** table is the public
record of what has actually run; it is updated with every device result (ours or a tester's), and nothing untested
is ever listed as working.

- [x] **Startup diagnostics patch** (`patches/0026`, `0028`, 2026-12-08: controller name / GUID / raw buttons /
      mapping; SDL version and video driver, display / window / drawable size, UI zoom, GL vendor / renderer /
      version / max texture, RAM. Not yet: peak memory, re-print on resize). Planned: one block in `log.txt` with game version, RAM total/available,
      SDL compiled/linked version and drivers, display mode / window / drawable size and aspect, UI zoom, GL vendor /
      renderer / version / max texture / ETC2, and every pad's name, GUID and mapping. Re-printed on window resize.
- [ ] **`ES_DEBUG_INPUT=1`** logs every controller event (Phase 4).
- [x] **No device or CFW branches**, in the game or the script (kept so far; the Brick's F1/F2 are data in
      `port/controller extras.txt`, matched by GUID and raw button count); capabilities are detected (screen size, GL limits,
      RAM, pad features). The Brick's own data (e.g. `ANALOG_STICKS=0`) shows why.
- [x] **Controls work with the minimum pad, the Brick Pro's** (pad-only audit of every screen, patches 0017–0026): D-Pad, A/B/X/Y, L1/R1, L2/R2, Start/Select and **two analog sticks** (owner, 2026-12-08: the game has too many actions for less). L3/R3 and Guide are extras. Accept/back follow SDL's `a`/`b` (Phase 4).
- [ ] **Screen shapes**: 4:3, 16:9, 1:1 and 3:2 checked on the Mac before testers (Phase 5), including a window that
      changes size after start (sway).
- [ ] **Memory**: defaults that fit 1 GB without per-device switches (Phase 3); more RAM just means less culling.
- [ ] Tester logs saved to `docs/logs/testers/`; each fix re-checked on the Brick Pro before a new test build.

### Phase 0 — Device probe ✅ (done 2026-12-06)

Goal: measure on the Brick Pro what the plan takes for granted, before choosing the toolchain. There is no prior contact with PortMaster or endless-mobile (owner's decision).

- [x] **SSH probe** (`probe/probe.sh`): `ssh root@<ip> 'cat > /tmp/es-probe.sh' < probe/probe.sh && ssh root@<ip> 'sh /tmp/es-probe.sh [--pm] </dev/null'` → `docs/logs/brick-probe.txt` and `docs/logs/brick-portmaster-env.txt`. The script must be passed as a file, not on stdin: in BusyBox, `grep -q` runs inside the shell itself and closes its stdout, and `control.txt` is bash.
- [x] **`probe/glesinfo.c`** (C99, SDL2 + GLES 3.0, built with 0rbe's `tg5040-toolchain`) → `docs/logs/brick-glesinfo.txt`. The binary is built into `~/dev/endlesssky-port/bin/`: Colima shares only `$HOME`, not `/private/tmp`.
- [x] **Button test** from Ports with a temporary port (`probe/padtest/ES Pad Test.sh` + `espadtest/glesinfo.aarch64`, 45 s; already removed from the SD card) → `docs/logs/brick-padtest.txt`. It runs from Ports and not over SSH because, over SSH, NextUI's menu is still active and also receives the presses.
- [ ] Re-check the catalogue before Phase 7: `./tools/check_catalog.sh "endless sky"` (✅ absent on 2026-12-06).

#### Results on the Brick Pro (✅ measured 2026-12-06, firmware NXRedux v2.5.1, PortMaster 2026.11.17)

| What | Result | Consequence |
|---|---|---|
| libstdc++ | `libstdc++.so.6.0.28`: **up to `GLIBCXX_3.4.28`** (GCC 10), `CXXABI_1.3.12`. No 3.4.29. `libgcc_s` up to `GCC_7.0.0` | **Decided: Ubuntu 20.04 + `g++-10`.** GCC 11 or newer would require `GLIBCXX_3.4.29` and wouldn't start here. Whatever GCC 10 can't compile in C++20 gets patched |
| glibc | 2.33 (`CFW_GLIBC=233`) | Ubuntu 20.04 (2.31) works |
| GPU | PowerVR Rogue GE8300, **OpenGL ES 3.2** (DDK 1.19), SDL video driver `mali` (TrimUI's own), drawable 1024×768 | ES's GLES 3.0 context works |
| `GL_MAX_TEXTURE_SIZE` | **8192**; `GL_MAX_ARRAY_TEXTURE_LAYERS` 2048; a 42×8000 2D-array texture created without error | The tallest sprite (42×8000) fits; no sprite splitting on the Brick ⚠️ (other GPUs in the list may have 4096) |
| Compressed textures | **ETC2 RGBA8 (`0x9278`) yes**; also ETC1, PVRTC and **ASTC** (`0x93b0`–`0x93dd`) | endless-mobile's ETC2 `.ktx` files work. ASTC remains an option (PortMaster ships `astcenc.aarch64`) |
| Adaptive VSync | `SDL_GL_SetSwapInterval(-1)` fails | Use normal VSync (1) |
| GL libraries | `libGLESv2.so.2` and `libEGL.so.1` in `/usr/lib` (no GLVND: neither `libOpenGL` nor `libGLdispatch`) | Confirms the Phase 1 CMake patch (link `GLESv2`/`EGL` by SONAME) |
| Other system libraries | OpenAL Soft 1.20.1, libmad 0, FLAC 8, **libpng 1.2.56** (old), libjpeg 9, zlib 1.2.8, libuuid 1, ALSA; no PulseAudio, minizip or avif | Keep linking every dependency **statically** (other CFWs lack them and versions differ). OpenAL will use the ALSA or SDL2 backend |
| RAM | 998 MB total; **~750–770 MB available** with NextUI idle. No swap or zram (`DEVICE_HAS_SWAP=N`). CMA 64 MB | Game budget ≈ 650 MB (CPU + textures). Phase 3 is critical |
| CPU | 4× Cortex-A53 (`0xd03`), 408 MHz to 2.0 GHz; governor `schedutil`, **current cap 600 MHz–1.0 GHz** (the firmware changes it) | Phase 6: measure the real frequency while the port runs; it may be the bottleneck ⚠️ |
| Gamepad | Shows up as **"Xbox 360 Controller"** (VID `045e` PID `028e`, version `0114`; GUID `0300a3845e0400008e02000014010000`). SDL treats it as a game controller with TrimUI's own mapping: **`a:b1,b:b0,x:b3,y:b2`**. **Confirmed by pressing** (table below) | "Accept" (SDL A) = the physical A, on the right |
| PortMaster environment | `CFW_NAME=TrimUI` (NXRedux presents itself so), `ESUDO` empty (root), **`sdl_controllerconfig` empty**; the mapping comes through `SDL_GAMECONTROLLERCONFIG_FILE=…/gamecontrollerdb.txt`; `GPTOKEYB2` with `LD_PRELOAD=libinterpose`; `get_controls` is just `sleep 0.5`. `control.txt` says `ANALOG_STICKS=0` and `DEVICE_NAME=TrimUI Smart Pro`, but `device_info_*.env` says `ANALOG_STICKS=2` and `TrimUI Brick Pro` | **Don't rely on `ANALOG_STICKS`** to choose controls. `export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"` exports an empty value here (harmless) |
| Paths | PortMaster in `/mnt/SDCARD/Emus/shared/PortMaster`; scripts in `Roms/Ports (PORTS)/`, port folders in `Roms/Ports (PORTS)/.ports/`; `directory=mnt/SDCARD/.ports_temp` (mounted by the firmware at launch). NXRedux's `mod_TrimUI.txt` redefines `ln` for exFAT and sets `HOME=/mnt/SDCARD/.userdata/shared/PORTS-portmaster` | `GAMEDIR="/$directory/ports/endlesssky"` works. Saves through `--config "$GAMEDIR/conf"` don't depend on `HOME` |
| Storage | 57.8 GB exFAT SD card (39 GB free) | No space problem. exFAT: no symlinks |

**Gamepad mapping confirmed by pressing (2026-12-06, launched from Ports with PortMaster's environment):**

| Physical | SDL GameController | Raw joystick | Note |
|---|---|---|---|
| A (right) / B (bottom) / X (top) / Y (left) | `a` / `b` / `x` / `y` | b1 / b0 / b3 / b2 | SDL's names match the labels printed on the Brick |
| L1 / R1 | `leftshoulder` / `rightshoulder` | b4 / b5 | |
| L2 / R2 | `lefttrigger` / `righttrigger` | axes 2 / 5 (rest −32768, fully pressed +32767) | **Analog triggers**: endless-mobile handles them with `controller_trigger` and the `AxisIsButtonPressThreshold` threshold |
| Select / Start | `back` / `start` | b6 / b7 | |
| **Menu** | **none** | b15 (the mapping says `guide:b8`, which doesn't exist) | **Bind nothing to Guide/Menu.** On NXRedux it is also the system menu button |
| D-pad | `dpup` / `dpdown` / `dpleft` / `dpright` | hat 0 (1 / 4 / 8 / 2) | |
| L3 / R3 | `leftstick` / `rightstick` | b9 / b10 | |
| Left stick | `leftx` / `lefty` | axes 0 / 1 | Real travel ≈ ±31 000–32 700, no drift at rest |
| Right stick | `rightx` / `righty` | axes 3 / 4 | Same |

### Phase 1 — Build environment ✅ (done 2026-12-06)

- [x] `docker/Dockerfile` (`arm64v8/ubuntu:20.04`, glibc 2.31): `build-essential`, **`g++-10`** as default compiler, CMake 3.31 (pip), Ninja, pkg-config, GLES/EGL headers and link stubs (`libgles-dev`, `libegl-dev`).
- [x] **Static** dependencies, decided (option B, no vcpkg): Ubuntu 20.04 ships `.a` archives for zlib, libpng 1.6.37, libjpeg-turbo 2.0.3, libmad, FLAC/FLAC++ 1.3.3 (+ libogg), minizip 1.1 and libuuid ✅; their `.so` link symlinks are removed so the linker can only pick the archives. Built from source in the image: **SDL2 2.0.20** (shared, headers + import library only; at run time each firmware's SDL2 is used; 2.0.20 is what endless-mobile builds for Android), **openal-soft 1.23.1** static (ALSA required, SDL2 backend on, other backends loaded at run time) and **libavif 1.0.4** static without codecs (no AVIF image in the game).
- [x] `Makefile`: `make image`, `make src`, `make patches`, `make build`, `make check-bin`, `make shell`.
- [x] Image built (`make image`, 2026-12-06; first try failed on SDL2's X11 check → video backends off).
- [x] CMake patch (branch `portmaster`, `patches/0001`): with `ES_GLES`, link `GLESv2` by name instead of `OpenGL::OpenGL`/`OpenGL::EGL` (GLVND), and don't require GLEW. The game never calls EGL (SDL loads it).
- [x] Flags: `-march=armv8-a -mtune=cortex-a53` (runs on every SoC in the list), `-DCMAKE_BUILD_TYPE=Release`, `-DBUILD_TESTING=OFF`, LTO (already on in Release), `-Wl,--as-needed`, `strip`.
- [x] Fix whatever GCC 10 rejects: **nothing** in C++20. The only error was `SDL_HINT_VIDEODRIVER` (SDL ≥ 2.0.22) → `patches/0002`, keeping SDL 2.0.20 as the API baseline.
- [x] The port's `CLAUDE.md` (rules, commands, pitfalls) and `docs/BUILD.md`.

**Done when:** `make build` produces `endlesssky.aarch64` and `readelf -d` lists as `NEEDED` **only** `libSDL2-2.0.so.0`, `libGLESv2.so.2`, `libEGL.so.1`, `libstdc++.so.6`, `libm.so.6`, `libgcc_s.so.1`, `libc.so.6` (+ `libpthread`/`libdl` if glibc asks for them). Also, `make check-bin` reports the highest `GLIBC_` (the `min_glibc`, target ≤ 2.31) and `GLIBCXX_` ≤ 3.4.28.

**Result (2026-12-06, `docs/logs/build-check-bin.txt`):** NEEDED = `libSDL2-2.0.so.0`, `libGLESv2.so.2`, `libstdc++.so.6`, `libm.so.6`, `libgcc_s.so.1`, `libc.so.6`, `libpthread.so.0`, `libdl.so.2`, `ld-linux-aarch64.so.1`. Highest `GLIBC_2.29` (→ `min_glibc` 2.29), `GLIBCXX_3.4.26`, `CXXABI_1.3.9`. 5.6 MB stripped. Version string `0.11.4-64-2-g…`. ✅ Met.

### Phase 2 — First start on the Brick Pro (1–3 days)

- [x] Assemble `endlesssky/` (`make stage`) with the binary and `gamedata/` = `data/`, `images/` (original PNGs for now), `sounds/`, `shaders/`, `credits.txt` and `keys.txt` from the endless-mobile tree.
- [x] Launch with a minimal `.sh` (🔁 `0RBE.sh`): `./endlesssky.aarch64 --resources "$GAMEDIR/gamedata" --config "$GAMEDIR/conf"` → `port/Endless Sky.sh`.
- [ ] Record in `docs/logs/`: load time, peak RSS (`/proc/<pid>/status` → `VmHWM`), `conf/errors.txt`, FPS ("Toggle performance info" command, F3 in `keys.txt`; map it to a temporary button).
- [ ] Check the log for GLES shader errors. The GE8300 is strict about `precision`.

**Done when:** it reaches the main menu and a game can be started (even if it runs out of memory later). If it dies earlier, the log says why.

**First starts (2026-12-06, `docs/logs/brick-phase2-first-start.txt`), PNG images + wav sounds:** the binary runs
(GLES context on the `mali` SDL driver at 1024×768, pad detected as "Xbox 360 Controller", no shader error), shows
the loading screen, then **the kernel kills it for lack of memory** while it loads images: run 1 at 442 MB anon RSS
with `MemAvailable` down from 770 MB to 133 MB (the rest is GPU/driver memory outside the RSS); run 2, with
endless-mobile's crash recovery forcing "Reduce large graphics = all", reached 451 MB and the system thrashed for
~2 minutes (load 20) before the kill. 1.1 GB on the exFAT SD (128 KB clusters, ~7000 files). → Phase 3 now; the
"Done when" above is retried with KTX images.

### Phase 3 — Memory and assets (2–4 days; critical)

- [x] **First experiment (from Phase 2):** images = Android's prebuilt `.ktx` (one file per sprite, 291 MB), sounds = Android's mp3 plus the 49 sounds that only exist as wav; measure peak memory. Then, if still short: apply endless-mobile's Android low-RAM default ("Reduce large graphics" when RAM < 4 GB) on Linux too, and fewer loader threads (`--tq-threads`).
  **Result (2026-12-06, `docs/logs/brick-phase3-ktx-run1.txt`): it reaches the main menu** in ~10 s; at the menu
  the game holds 404 MB RSS (peak 427 MB) and `MemAvailable` stays at ~90 MB — below the 100 MB target before even
  starting a game. The owner could drive the menu with the stick; the D-Pad should work there too (Phase 4).
  Next: measure in flight / landed / map; then the low-RAM defaults and fewer loader threads below.
- [ ] Build `texture_tool` (etc2comp) for the host (Mac or container) and generate ETC2 `.ktx` files for **all** images of the pinned tree. Quick alternative: copy the 3394 `.ktx` already generated in `android/app/src/main/assets/endless-sky-data/images/`, checking they match the same commit.
- [ ] Sounds: use the Android build's mp3 files (3.4 MB) instead of the wav files (45 MB), if endless-mobile's desktop loader accepts them ⚠️ (libmad is linked).
- [ ] Sprites larger than `GL_MAX_TEXTURE_SIZE` on other GPUs: split or downscale them in the asset step.
- [ ] Port defaults (a code patch, not the script): `Defer loading images` on, VSync on, UI zoom from the resolution (Phase 5), no expensive effects ⚠️ (review the graphics options in `Preferences.cpp`).
- [ ] Measure again: RSS + GPU memory (on the A133P VRAM comes out of RAM; watch `MemAvailable` before and during play) in four scenarios: menu, a system with many ships, landing (landscape + shop) and the map open.
- [ ] If still tight: fewer preloaded landscapes (20 → 5), a smaller thumbnail cache, earlier `CullOldImages`.
- [ ] `make assets`: a reproducible script (PNG → KTX, wav → mp3 if needed, copy `data/`, `shaders/` and `credits.txt`) producing `out/endlesssky/gamedata/`.

**Done when:** 30 minutes of play on the Brick Pro (several jumps, landings, shop, map) without running out of memory, with `MemAvailable` > 100 MB at the worst moment, and a data package ≤ ~320 MB.

### Phase 4 — Controls (3–5 days)

Base: endless-mobile's `GamePad`/`GamepadCursor`/`RadialSelectionPanel`, fed by PortMaster's controller mapping.

- [x] **D-Pad must move the selection in menus** (`patches/0004`: unhandled D-Pad presses move the gamepad cursor like the stick; to verify on the device) (owner, 2026-12-06: the menu was driven with the stick; check whether the D-Pad works there and fix it if not).
- [x] **Every button reachable with the gamepad cursor** (pad-only audit with the virtual controller, 2026-12-08,
  patches 0017–0026; boarding, hailing and conversation choices not yet seen in a real game). Panels that only handle mouse clicks have no zones, so the cursor can't select their buttons. Found: dialogs (shipyard help OK) → `patches/0005`; Preferences rows → `patches/0006` (2026-12-08). Go through every panel (shop, outfitter, map, missions, info, preferences, boarding, hail) and add zones where missing.
- [x] Check that the Brick Pro shows up as a game controller in the game and that A is the right-hand button (🔁 0rbe's checklist; ✅ true for SDL itself in Phase 0).
- [x] Review endless-mobile's default pad bindings (final defaults: README → Controls; the table below was the
  first proposal) (`keys.txt` / `Command.cpp`, `controller_button` and `controller_trigger`) and set the **port's mapping** (a proposal, to be validated by playing):

  | Button | In flight | In menus and panels |
  |---|---|---|
  | Left stick / **D-pad** | turn (left/right), thrust (up), reverse (down) | move the gamepad cursor (jumping) |
  | Right stick | ⚠️ view zoom / look | scroll lists |
  | A | land / interact | accept |
  | B | afterburner | back / cancel |
  | X | hyperspace jump | — |
  | Y | **radial menu** (scan, hail, board, fleet orders, cloak, fighters) | — |
  | R2 | primary weapon | — |
  | L2 | secondary weapon | — |
  | R1 | next target / nearest hostile (long press) | next tab |
  | L1 | select secondary weapon | previous tab |
  | Select | star map | — |
  | Start | main menu / pause | — |
  | Menu (Guide) | **don't use**: SDL can't see it on the Brick (raw button 15, unmapped) | — |
  | L3 / R3 | autopilot / deploy fighters | — |
  | Select + Start | quit (gptokeyb2) | quit |

  Requirement (changed by the owner, 2026-12-08): **the minimum pad is the Brick Pro's, with two analog sticks** — the game has too many actions for a D-pad-only device. L3/R3 and Menu still can't be essential. Done: D-pad flies (`patches/0013`), B boards, L1 radial menu (fleet, fighters, hail, cloak, fast-forward); right stick scrolls text (`0012`); L1/R1 page through conversations (`0014`).
- [x] **Text entry — (1) done in `patches/0003` (random pre-filled name from the game's `human names` / `family names` phrases; ✅ verified on the Brick 2026-12-06), (2) replaced by an in-game on-screen keyboard (`patches/0011`, 2026-12-08; previewed, not yet verified on the device; `Edit` fields still to cover). Original report — BLOCKER (owner, 2026-12-06): a new game asks for first and last name and nothing can be typed**, so no game can start with the pad. `ConversationPanel.cpp` requires both names (Enter with an empty field just calls `SDL_StartTextInput()`, which on Android opens the IME and here does nothing). Planned fix: (1) pre-fill a random default name so "accept" is enough, and (2) gptokeyb2's built-in `text_input` state in `endlesssky.ini` (up/down change the letter, right/A add it, left/B delete; entered with Start + Down when only a `.gptk` is used — check that the game doesn't also act on those presses). Options, in order:
  1. Pre-fill random default names so "accept" is enough ⚠️ (check what the opening conversation's dialog does).
  2. An on-screen keyboard panel for the pad (C++, an endless-mobile `Panel` that opens when a text field wants input and there is no keyboard). A good contribution to offer back to endless-mobile.
  3. The CFW's on-screen keyboard, if any (not portable; last resort).
- [ ] gptokeyb2 `endlesssky.ini`: only the exit hotkey (Select+Start, `-x` mode ⚠️ read gptokeyb2's docs and code), no emulated keys, so no input arrives twice.
- [x] Fallback for a wrong mapping: every game action can be rebound in Preferences → Controls (README →
  "Changing the buttons"). endless-mobile's raw mapping editor (`GamepadPanel`) is hidden with a controller
  (`patches/0020`); a wrong mapping is reported to PortMaster's `gamecontrollerdb.txt`.
- [x] **Extra buttons** (owner, 2026-12-08): the TrimUI Brick's F1 / F2 (raw buttons 11 / 12, KEY_F1 / KEY_F2 on
  the pad's input device) are added to the mapping as `paddle1` / `paddle2` from `port/controller extras.txt`;
  optional, unbound by default, assignable in Preferences → Controls (`patches/0026`; verified with the virtual
  controller, not yet on the device).
- [ ] Debugging: an `ES_DEBUG_INPUT=1` variable that dumps `GamePad::DebugEvents` to the log (🔁 `ORBE_DEBUG_INPUT`).
- [ ] Hide the system mouse cursor while the pad is in use.

**Done when:** the game's first mission (from creating the pilot to collecting the reward) is completed on the Brick Pro **with the pad only** (no keyboard or mouse).

### Phase 5 — Resolutions and scaling (1–2 days)

- [x] Default UI zoom from the screen size (done differently, `patches/0007`, `0008`): 120 % by default, limited
  by a 780 px minimum logical width → measured in the preview 2026-12-08: 640×480 → 80 %, 720×720 → 90 %,
  1024×768 and 1280×720 → 120 %. First plan, kept for reference: 1024×768 → 100 %; 640×480 → 60 %; 1280×720 → 90 %; 720×720 → 70 % (square: check the panels); 480×320 → 50 % (optional, probably unreadable).
- [ ] Check in the headless preview (`tools/preview.sh -s WxH`) that no panel is cut off at those sizes: shop,
  outfitter, map, missions, player info, conversation, preferences. 2026-12-08, pad-only at 640×480, 720×720 and
  1280×720: planet, job board, outfitter and main menu fit (job board fixed for 1280×720 in `patches/0029`; at
  640×480 the HUD's "no target" label shows under the Bank button). Still to check: map, info, conversation,
  preferences; 1920×1080 and 480×320.
- [ ] Fullscreen: `SDL_WINDOW_FULLSCREEN_DESKTOP` and `pm_platform_helper` (sway/ROCKNIX). 0rbe's lesson: test 16:9 and 1:1 against **real SDL2**, not the Mac's `sdl2-compat`.
- [ ] Readable text at 640×480: consider larger fonts instead of such a low zoom ⚠️ (ES's fonts are bitmaps: `images/font`).
- [ ] **Readable text on the Brick (owner, 2026-12-08: too small at 100 %).** Decision: higher UI zoom plus narrower
  layouts, not larger fonts. `patches/0007`: zoom limit from a 780 px minimum logical width (130 % at 1024×768,
  80 % at 640×480). `tools/make_layout.py` → plugin `handheld_layout` (main menu, load, start conditions: side
  panels from x = ±360 to ±255; landed planet screen). Owner, 2026-12-08: 120 % and the 18 px font read well →
  defaults (`patches/0008`). Checked with `tools/preview.sh`; remaining: map, missions, info, hiring, boarding,
  conversation, HUD.

**Done when:** screenshots of the main panels at 640×480, 1024×768, 1280×720 and 720×720 with nothing cut off, saved in `docs/shots/`.

### Phase 6 — Performance (1–3 days)

- [ ] Measure FPS on the Brick Pro: an empty system, combat with more than 10 ships, nebulae and many projectiles.
- [ ] Levers, least to most invasive: drop the menu's animated background, lower the star/dust density, lower effect quality (existing preferences), limit the view zoom, set `--tq-threads` (TaskQueue threads) to the core count.
- [ ] Read `scaling_max_freq` while the port runs: when idle, NXRedux caps the CPU at 600 MHz–1.0 GHz (out of 2.0 GHz). See whether PortMaster or the firmware raises it, or whether the port must ask for it (and how, without branching on the CFW).
- [ ] Target: ≥ 50 FPS in normal flight and ≥ 30 FPS in large battles on the A133P. ES ties game speed to the frame rate: if it's slow, the game slows down (no frame skipping).

**Done when:** the FPS of the four scenarios are in `docs/logs/` and the targets are met, or there is a documented decision.

### Phase 7 — PortMaster packaging (1–2 days)

- [x] `port/Endless Sky.sh` (add no lines without a reason; **line 1 the shebang, then directly the PortMaster header, nothing in between**):
  ```bash
  #!/bin/bash

  XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

  if [ -d "/opt/system/Tools/PortMaster/" ]; then
    controlfolder="/opt/system/Tools/PortMaster"
  elif [ -d "/opt/tools/PortMaster/" ]; then
    controlfolder="/opt/tools/PortMaster"
  elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
    controlfolder="$XDG_DATA_HOME/PortMaster"
  else
    controlfolder="/roms/ports/PortMaster"
  fi

  source $controlfolder/control.txt
  [ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
  get_controls

  GAMEDIR="/$directory/ports/endlesssky"
  BINARY="endlesssky.${DEVICE_ARCH}"

  cd "$GAMEDIR"
  > "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

  mkdir -p "$GAMEDIR/conf"
  export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
  $ESUDO chmod +x "$GAMEDIR/$BINARY"

  $GPTOKEYB2 "$BINARY" -c "./endlesssky.ini" &
  pm_platform_helper "$GAMEDIR/$BINARY"
  ./$BINARY --resources "$GAMEDIR/gamedata" --config "$GAMEDIR/conf"

  pm_finish
  ```
  If libraries must be bundled: `export LD_LIBRARY_PATH="$GAMEDIR/libs.${DEVICE_ARCH}:$LD_LIBRARY_PATH"`. Before settling the script, compare it with a recent native port (e.g. a C++/GLES one) in PortMaster's repo.
- [x] Final layout (`make stage` + `make port`; `port.json`, `gameinfo.xml`, `README.md`, `licenses/` in `port/`):
  ```
  endlesssky/                         (PR folder: ports/endlesssky/)
  ├── Endless Sky.sh                  644, LF
  ├── port.json                       v4: rtr true, arch [aarch64], measured min_glibc, runtime []
  ├── README.md                       Notes (credits to Endless Sky and endless-mobile), Controls, Saves, Compile
  ├── gameinfo.xml
  ├── screenshot.png                  640×480, < 100 KB, captured on the device
  ├── cover.png                       640×480, < 100 KB
  └── endlesssky/
      ├── endlesssky.aarch64
      ├── endlesssky.ini              gptokeyb2
      ├── gamedata/                   data/ images/(.ktx) sounds/ shaders/ credits.txt keys.txt
      ├── licenses/                   LICENSE.endlesssky.txt (GPL-3.0), LICENSE.endlesssky-assets.txt (upstream's
      │                               `copyright` file: CC-BY-SA 4.0, CC-BY 4.0, CC0, PD…), LICENSE.openal-soft.txt,
      │                               LICENSE.libmad.txt, LICENSE.flac.txt, LICENSE.minizip.txt, LICENSE.libpng.txt,
      │                               LICENSE.libjpeg-turbo.txt, LICENSE.zlib.txt, LICENSE.libuuid.txt, LICENSE.libavif.txt
      └── libs.aarch64/               only if ldd on some CFW asks for it
  ```
  Saves go in `endlesssky/conf/` (`saves/`, `preferences.txt`, `keys.txt`, `errors.txt`).
- [x] Files > 90 MB: check `gamedata/` (none; `make port` checks it). The `.ktx` files are separate files (none over 90 MB ⚠️), so `build_data.py` shouldn't be needed.
- [x] `make port` (🔁, 2026-12-08; `shellcheck` and image-size checks still to add): assembles `out/endlesssky/`, validates (CRLF, JSON, **the first non-empty line after the shebang starts with `XDG_DATA_HOME=`**, `shellcheck -S error`, `find -type l`, image sizes, files > 90 MB, `readelf` NEEDED) and writes `out/endlesssky.zip` with `tools/port_zip.py`.
- [ ] Run the official checks on a PortMaster-New clone (🔁 as in 0rbe): `python3 tools/build_release.py --do-check` and `--quick-build endlesssky`, and `build_gameinfo.py`.
- [x] Screenshot (cover optional) captured **on the Brick Pro** (`SIGUSR1`, `patches/0027`, docs/TESTING.md §6), scaled to 640×480 and compressed under 100 KB (`pngquant`). Done 2026-12-08: in flight, 61 KB.

**Done when:** `build_release.py --do-check` is clean, and the zip installed through `autoinstall` on the Brick Pro starts, saves and quits with Select+Start.

### Phase 8 — Multi-CFW testing and PR (1–3 weeks, depends on testers)

- [ ] Test on the Brick Pro with PortMaster on the firmwares the owner has (TrimUI stock, Knulli, muOS…). Never present as tested what hasn't been.
- [x] Testing thread in `#testing-n-dev` (🔁 `testing-discord.md` template), asking explicitly for: rk3326 (640×480, Mali G31 GLES: **is 1 GB of RAM enough?**), h700 (RG35XX: 640×480, Mali G31), rk3566 (Mali G52, Panfrost and Libmali), sd865 (ROCKNIX, Adreno/Wayland) and square 720×720 screens. PortMaster requires this before accepting the PR. Opened 2026-12-08 by the owner with beta 1: https://discord.com/channels/1122861252088172575/1579960924767523017
- [ ] Decide from the results whether the port needs a restriction in `port.json`'s `reqs` (e.g. minimum RAM ⚠️ check whether PortMaster supports that) or a note in the README.
- [ ] Fork `PortsMaster/PortMaster-New`, branch `endlesssky`, copy the folder, open the PR with the template, honestly marking which parts an AI wrote. **The owner opens it** (or I do, with explicit permission).
- [ ] Maintain the PR: fixes go to the same PR; never close and reopen.

**Done when:** the PR is merged.

### Phase 9 (optional) — Offer improvements back to endless-mobile

The GLES-without-GLVND CMake patch, the on-screen keyboard for pads, zoom by resolution and handheld defaults: propose them to endless-mobile. It lowers the cost of keeping the port up to date with each release.

---

## 5. Risks and fallbacks

| Risk | Early sign | Fallback |
|---|---|---|
| A CFW's libstdc++ too old for C++20 | ✅ Brick: 3.4.28 → `g++-10`. Other CFWs (AmberELEC, dArkOS) may have less ⚠️ | If a CFW in the list has < 3.4.28: ask PortMaster's reviewers in the PR whether bundling `libstdc++.so.6` for it is acceptable |
| Out of memory with 1 GB | Phase 3: `MemAvailable` < 100 MB | Fewer preloaded landscapes, more aggressive culling, lower resolution for large sprites in the asset step (½ for `land`/`scene`) |
| Sprites > `GL_MAX_TEXTURE_SIZE` | Other GPUs (Phase 8) | Split or downscale in `make assets` |
| Performance on the GE8300 or the A53 | Phase 6: < 30 FPS in combat | Lower effects and density; if not enough, document it as a limitation |
| UI unreadable at 640×480 | Phase 5 | Larger fonts instead of 60 % zoom; mark 640×480 as "playable with limitations" |
| PowerVR's strict GLES (shaders) | Phase 2: shader compile errors | Adjust `precision` in the `.gles` files; endless-mobile already runs on mobile PowerVR GPUs ⚠️ |
| endless-mobile changes a lot between releases | Painful rebases | A `portmaster` branch with few, small commits; patches exported in `patches/`; always pin a release |
| Someone else ports it first | It shows up in the catalogue or in PortMaster-New PRs (`./tools/check_catalog.sh` before Phase 7) | Work with that person, or move to DDNet (next in the RTR ranking) |
| PortMaster reviewers reject "AI-made" work | PR comments | A short script copied from an accepted port; the owner understands and can explain every non-standard line |
| Package size (~300 MB+) | Phase 3 | KTX already saves space; mp3 instead of wav; make sure no assets are duplicated |

---

## 6. Decisions

1. **Base:** endless-mobile release 64 rather than upstream plus a hand-made gamepad port. → Recommended; in use.
2. **Where the code lives** → **decided:** the `EndlessSky-ARM-Port` git repo is this OneDrive folder; sources and build in `~/dev/endlesssky-port/` (see §3).
3. **Scope** → **decided:** the PortMaster release only, no NextUI pak.
4. **Device access** → **decided:** SSH to the Brick (`root@<ip>`, NXRedux 2.5.1).
5. **Git/GitHub** → **decided:** own public repo `mandresve/EndlessSky-ARM-Port` with `patches/`. A fork of endless-mobile is only needed if improvements are offered to its author (Phase 9).
6. **Prior contact** → **decided:** nobody is asked beforehand; work starts directly.
7. **Language** → **decided:** every document and `.md` file is in English.

---

## 7. "Before saying something is done" checklist (as in 0rbe)

- `make build` with no new warnings · `readelf -d` with only the allowed NEEDED entries · `min_glibc` measured and recorded in `port.json`
- Tested on the Brick Pro (anything that depends on the device stays "not verified" until the owner confirms it) · the device log saved in `docs/logs/`
- `make port` + `build_release.py --do-check` clean
- Documentation up to date, in English: `docs/CHANGELOG.md`, this PLAN.md (finished tasks marked) and `CLAUDE.md` if a command or pitfall changes

---

## 8. Sources

- Endless Sky: https://github.com/endless-sky/endless-sky (`CMakeLists.txt`, `CMakePresets.json`, `docs/readme-developer.md`, `source/GameWindow.cpp`, `source/Files.cpp`, `source/opengl.h`, `source/image/SpriteLoadManager.cpp`, `source/Preferences.cpp`). Gamepad PRs #7132 and #12016 (closed unmerged).
- endless-mobile: https://github.com/thewierdnut/endless-mobile (branch `android`: `source/GamePad.*`, `GamepadCursor.*`, `GamepadPanel.*`, `RadialSelectionPanel.*`, `Screen.cpp`, `Command.cpp`, `main.cpp`, `source/image/KtxFile.*`, `ImageBuffer.cpp`, `android/app/jni/src/texture_tool/`, `android/app/jni/src/CMakeLists.txt`). Releases `63` and `64`.
- PortMaster: https://github.com/PortsMaster/PortMaster-New (`AGENTS.md`, `.github/PULL_REQUEST_TEMPLATE.md`), https://portmaster.games/ (packaging guide), the `ports.json` catalogue of the latest release.
- 0rbe: `Documentos/R&D Personal/Trimui_Orbe/` (`CLAUDE.md`, `Makefile`, `docs/BUILD.md`, `docs/PORTMASTER.md`, `port/`, `src/pak/launch.sh`, `src/input_sdl.c`, `src/input.c`, `src/cursor.c`, `src/haptics_dev.c`, `testing-discord.md`, `docs/logs/2026-11-15-brick-pro-orbe-log.txt`).
- Why Endless Sky (summary of the 2026-12-05 research, whose documents were deleted): popular (~7.8k★, on Steam), fully free (RTR), not on PortMaster, an official GLES option and a fork with gamepad support, and its design resolution (1024×768) matches the Brick and Brick Pro. Alternatives if it falls through: DDNet, Hedgewars and Techmino.

### Considered and deferred: shorter texts ("lazy texts", owner's idea, 2026-12-08)

The game holds ~740 000 words of prose (2 347 missions, 1 881 conversations). A plugin can't change only a
mission's text: redefining a mission replaces all of it (conditions, triggers, rewards), so shortened copies would
fork the game's logic and drift with each upstream release; summarising that much text by machine risks errors in
plot-critical instructions. Readability is handled instead by the UI zoom, the 14/16/18 font, scrolling with the
right stick / L1-R1 and left alignment (Preferences → Text alignment). Revisit only for a narrow, stable set (e.g.
the generic job board texts) if the owner still wants it after playing.

