# PLAN — Porting Endless Sky to PortMaster (TrimUI Brick Pro and similar devices)

**Started:** 2026-12-06 · **Status (2026-12-08):** beta 1 released and in the Discord testing thread (Phase 8);
phases 0–1 done, 2–7 partly done (current state: CLAUDE.md).
**Goal:** publish Endless Sky in PortMaster's official catalogue (`PortsMaster/PortMaster-New`) as a *Ready to Run* (RTR) port, playable with a gamepad, working on the Brick Pro (1024×768, 1 GB) and on the other devices and CFWs the PR template requires.

Legend: ✅ verified (code, repo or catalogue, 2026-12-06) · ⚠️ to be verified · 🔁 reused from 0rbe

---

## 0. Summary in 10 lines

1. **Code base: the `thewierdnut/endless-mobile` fork (branch `android`, pinned to release `64`)**, not upstream. It has gamepad support, a gamepad cursor, a radial menu, UI zoom below 100 % and ETC2-compressed textures (`.ktx`). Upstream rejected gamepad integration (PRs #7132 and #12016 closed unmerged).
2. **Build:** native arm64 Docker on Colima (🔁 as in 0rbe), but with an **Ubuntu 20.04 + `g++-10` image** (the Brick tops out at GLIBCXX_3.4.28, measured in Phase 0), not the `tg5040-toolchain` (GCC 8.3 can't compile C++20, which Endless Sky requires).
3. **Graphics:** `ES_GLES=ON` (GLES 3.0 context). CMake must be patched to link `libGLESv2`/`libEGL` by SONAME instead of GLVND (`libOpenGL`).
4. **Third-party libraries linked statically** (png, jpeg, mad, flac, minizip, avif, uuid, openal-soft). Only SDL2, GLES/EGL and libc/libstdc++ stay dynamic, as PortMaster requires.
5. **Memory (1 GB shared by CPU and GPU):** ETC2 images (4× less VRAM than RGBA) + deferred image loading on by default. Measured in Phase 3.
6. **Small screens:** endless-mobile's UI zoom (50 % and up) plus a handheld layout plugin: 120 % on the Brick, 80 % at 640×480 (Phase 5).
7. **Controls:** SDL's GameController API with PortMaster's controller mapping, gptokeyb2 only for the exit hotkey. Minimum pad: the Brick Pro's, with two analog sticks.
8. **Port folder:** `endlesssky/`, binary `endlesssky.aarch64`, data in `gamedata/`, saves in `conf/` through `--config` (no symlinks).
9. **Reused from 0rbe:** the infrastructure — Colima/Docker, the `Makefile` structure, the launch script, `port.json`, `gameinfo.xml`, `tools/port_zip.py`, the packaging checks, the testing-thread template and the hardware facts.
10. **Device facts:** measured in Phase 0 (results table there).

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
| ✅ No on-screen keyboard (Android uses the system IME). | The port draws its own (`patches/0011`). |

### 1.3 PortMaster (AGENTS.md and the PR template, read 2026-12-06)

- ✅ Endless Sky is **not** in the catalogue (1537 ports; `./tools/check_catalog.sh "endless sky"`).
- ✅ Layout: `endlesssky/` (lowercase, **no dashes or underscores**), binary `endlesssky.aarch64`, no gptokeyb2 `.ini` (PR review, 2026-12-12), `libs.aarch64/` (only what `ldd` reports missing), a flat `licenses/` with `LICENSE.<component>.txt`, data in `gamedata/` or `assets/`.
- ✅ **Never bundle or statically link** `libSDL2`, `libc`/`libstdc++`/`libpthread`/`librt` or `libGL`/`libEGL`/mesa. Any other library may be linked statically.
- ✅ **gptokeyb2 without an `.ini`** (PR review, 2026-12-12: an empty `.ini` is pointless; `-c` dropped) (classic gptokeyb with a `.gptk` is only for older ports). `$GPTOKEYB2 "$BINARY" &` gives the Select+Start exit, and `-x` suits games that read the pad. *(2026-12-10: the port passes `"endlesssky"` instead of `"$BINARY"`: on dArkOS gptokeyb2 failed to stop with the 18-character `endlesssky.aarch64`, longer than the kernel's 15-character process name; PortMaster tester's request.)*
- ✅ **Nothing may come before the PortMaster header** in the `.sh`: line 1 is `#!/bin/bash` and what follows is directly the `XDG_DATA_HOME=…` / `controlfolder` block. No comments (not even an author signature), variables or `cd` before it. *(Rule given by the owner on 2026-12-06. 0rbe's `0RBE.sh` breaks it: it has `# Orbe — Developed by @mandresve` right after the shebang.)*
- ✅ Script: standard header, `get_controls`, `$ESUDO`, `pm_platform_helper`, `pm_finish`, `bind_directories` for saves. No `trap`/`pkill`, no `SDL_VIDEODRIVER`, no branching on `CFW_NAME`. `shellcheck -S error`, LF line endings, the `.sh` committed as 644.
- ✅ Screenshot and cover **640×480, < 100 KB, captured on a real device** (rendering them on the Mac, as 0rbe's `make port-shots` does, is no longer accepted).
- ✅ No file over **90 MB** (split with `tools/build_data.py`). No symlinks, no `.gitkeep`.
- ✅ At most **100 files** per package (PortMaster's bot, 2026-12-08: bulk data in one `.7z` extracted on the first launch with PortMaster's `7zzs`; binary, libs, licenses and the `.ini` stay outside). `gameinfo.xml` needs `<releasedate>`: the game's first release, 2015-04-17 (PR review, 2026-12-12).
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
EndlessSky-ARM-Port/                    ← this git repo (OneDrive; GitHub: mandresve)
├── PLAN.md, CLAUDE.md, README.md, LICENSE (GPL-3.0)
├── release/endlesssky/                 the finished port (`make release`): binary and data parts, as the PR adds it
├── UPSTREAM                            endless-mobile repo, branch, release and commit (release 64 = e97bd6d0)
├── Makefile                            image | src | patches | build | check-bin | stage | port | shell
├── docker/                             build image (Ubuntu 20.04 arm64, g++-10); preview/ (Xvfb + Mesa)
├── patches/                            `git format-patch` series on top of UPSTREAM: the port's changes to the game
├── port/                               Endless Sky.sh, port.json, gameinfo.xml, README.md,
│                                       screenshot.png, licenses/, plugin/help.txt, controller extras.txt
├── probe/                              probe.sh, glesinfo.c, memlog.sh, padtest/ (dev-only port)
├── tools/                              check_catalog.sh, make_layout.py, port_zip.py, preview.sh, vpad.py
└── docs/                               BUILD.md, TESTING.md, testing-discord.md, logs/ (execution and device logs)

~/dev/endlesssky-port/                  ← LOCAL, outside OneDrive and outside the repo
├── endless-mobile/                     clone at the UPSTREAM commit, local branch `portmaster`
├── build/                              CMake output (inside the container)
├── bin/                                small tools built for the device (glesinfo)
├── backup/                             copies of the Brick's conf/ before deleting it
└── out/                                assembled port: out/endlesssky/ (PR folder) and out/endlesssky.zip
```

Flow: changes to the game are commits on the `portmaster` branch of the local clone; `make patches` exports them, `make src` rebuilds the clone from `UPSTREAM` + `patches/`.

---

## 4. Phases

Each phase ends in something that can be checked. Checkboxes are tasks; "**Done when**" is the acceptance criterion. The port is developed and maintained over the long term: phases are an order of work, not a schedule, so they
carry no time estimates.

### 4.0 Cross-cutting — compatibility support (other devices, CFWs, screen shapes, pad mappings)

Process and details: [`docs/TESTING.md`](docs/TESTING.md). The README's **Tested platforms** table is the public
record of what has actually run; it is updated with every device result (ours or a tester's), and nothing untested
is ever listed as working. What is still left to test: [`docs/TEST-MATRIX.md`](docs/TEST-MATRIX.md).

- [x] **Startup diagnostics** (`patches/0026`, `0028`): controller name / GUID / raw buttons / mapping; SDL version
      and video driver, display / window / drawable size, UI zoom, GL vendor / renderer / version / max texture, RAM.
      Not yet: peak memory, re-print on window resize.
- [ ] **`ES_DEBUG_INPUT=1`** logs every controller event (Phase 4).
- [x] **No device or CFW branches**, in the game or the script (kept so far; the Brick's F1/F2 are data in
      `port/controller extras.txt`, matched by GUID and raw button count); capabilities are detected (screen size, GL limits,
      RAM, pad features). The Brick's own data (e.g. `ANALOG_STICKS=0`) shows why.
- [x] **Controls work with the minimum pad, the Brick Pro's** (pad-only audit of every screen, patches 0017–0026): D-Pad, A/B/X/Y, L1/R1, L2/R2, Start/Select and **two analog sticks** (owner, 2026-12-08). L3/R3 and Guide are extras. Accept/back follow SDL's `a`/`b`.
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

### Phase 2 — First start on the Brick Pro

- [x] Assemble `endlesssky/` (`make stage`) with the binary and `gamedata/` = `data/`, `images/` (original PNGs for now), `sounds/`, `shaders/`, `credits.txt` and `keys.txt` from the endless-mobile tree.
- [x] Launch with a minimal `.sh` (🔁 `0RBE.sh`): `./endlesssky.aarch64 --resources "$GAMEDIR/gamedata" --config "$GAMEDIR/conf"` → `port/Endless Sky.sh`.
- [x] Record load time, peak RSS and `conf/errors.txt` in `docs/logs/` (playability: Phase 6).
- [x] No GLES shader errors on the GE8300.

**Done when:** it reaches the main menu and a game can be started (even if it runs out of memory later). If it dies earlier, the log says why.

**First starts (2026-12-06, `docs/logs/brick-phase2-first-start.txt`), PNG images + wav sounds:** the binary runs
(GLES context on the `mali` SDL driver at 1024×768, pad detected as "Xbox 360 Controller", no shader error), shows
the loading screen, then **the kernel kills it for lack of memory** while it loads images: run 1 at 442 MB anon RSS
with `MemAvailable` down from 770 MB to 133 MB (the rest is GPU/driver memory outside the RSS); run 2, with
endless-mobile's crash recovery forcing "Reduce large graphics = all", reached 451 MB and the system thrashed for
~2 minutes before the kill. → Phase 3; with KTX images the "Done when" above is met.

### Phase 3 — Memory and assets (critical)

- [x] **Assets from the Android build** (`make stage`): images = its prebuilt `.ktx` (one file per sprite, 291 MB), sounds = its mp3 plus the 49 sounds that only exist as wav. **Reaches the main menu** in ~10 s (2026-12-06, `docs/logs/brick-phase3-ktx-run1.txt`).
- [x] Measured: menu 404 MB RSS / `MemAvailable` ~90 MB; landed ~407 / ~91 MB; in flight 417 MB (peak 428) / 71 MB (`docs/logs/brick-beta-checklist.txt`). Not yet: map, large battles.
- [ ] Lower it: endless-mobile's Android low-RAM default ("Reduce large graphics" when RAM < 4 GB) on Linux too, fewer loader threads (`--tq-threads`).
- [ ] Sprites larger than `GL_MAX_TEXTURE_SIZE` on other GPUs: split or downscale them in the asset step.
- [ ] Port defaults (a code patch, not the script): `Defer loading images` on, VSync on, UI zoom from the resolution (Phase 5), no expensive effects ⚠️ (review the graphics options in `Preferences.cpp`).
- [ ] If still tight: fewer preloaded landscapes (20 → 5), a smaller thumbnail cache, earlier `CullOldImages`.

**Done when:** 30 minutes of play on the Brick Pro (several jumps, landings, shop, map) without running out of memory, with `MemAvailable` > 100 MB at the worst moment, and a data package ≤ ~320 MB.

### Phase 4 — Controls

Base: endless-mobile's `GamePad`/`GamepadCursor`/`RadialSelectionPanel`, fed by PortMaster's controller mapping.

- [x] **D-Pad moves the selection in menus** (`patches/0004`).
- [x] **Every button reachable with the gamepad cursor**: panels that only handle mouse clicks get cursor zones (patches 0005, 0006, 0009, 0010, 0017–0026; pad-only audit with the virtual controller). Not yet seen in a real game: boarding, hailing, conversation choices.
- [x] Check that the Brick Pro shows up as a game controller in the game and that A is the right-hand button (🔁 0rbe's checklist; ✅ true for SDL itself in Phase 0).
- [x] Port's default bindings (README → Controls): D-pad flies (`patches/0013`), B boards, L1 radial menu, right stick scrolls text (`0012`), L1/R1 page through conversations (`0014`), Start = game menu, Select = map (`0016`). Menu/Guide is never bound (SDL can't see it on the Brick).
- [x] **Text entry** (a new game asks for a name and nothing could be typed with the pad): a random pre-filled name (`patches/0003`) and an in-game on-screen keyboard for names and quantity boxes (`0011`, `0015`). Verified on the Brick.
- [ ] gptokeyb2 (no `.ini` since 2026-12-12): only the exit hotkey (Select+Start, `-x` mode ⚠️ read gptokeyb2's docs and code), no emulated keys, so no input arrives twice.
- [x] Fallback for a wrong mapping: every game action can be rebound in Preferences → Controls (README →
  "Changing the buttons"). endless-mobile's raw mapping editor (`GamepadPanel`) is hidden with a controller
  (`patches/0020`); a wrong mapping is reported to PortMaster's `gamecontrollerdb.txt`.
- [x] **Extra buttons**: the TrimUI Brick's F1 / F2 (raw buttons 11 / 12) are added to the mapping as `paddle1` /
  `paddle2` from `port/controller extras.txt`; unbound by default, assignable in Preferences → Controls
  (`patches/0026`, `0031`; verified on the Brick).
- [ ] Debugging: an `ES_DEBUG_INPUT=1` variable that dumps `GamePad::DebugEvents` to the log (🔁 `ORBE_DEBUG_INPUT`).
- [ ] Hide the system mouse cursor while the pad is in use.

**Done when:** the game's first mission (from creating the pilot to collecting the reward) is completed on the Brick Pro **with the pad only** (no keyboard or mouse).

### Phase 5 — Resolutions and scaling

- [x] Default UI zoom from the screen size (done differently, `patches/0007`, `0008`): 120 % by default, limited
  by a 780 px minimum logical width → measured in the preview 2026-12-08: 640×480 → 80 %, 720×720 → 90 %,
  1024×768 and 1280×720 → 120 %.
- [ ] Check in the headless preview (`tools/preview.sh -s WxH`) that no panel is cut off at those sizes: shop,
  outfitter, map, missions, player info, conversation, preferences. 2026-12-08, pad-only at 640×480, 720×720 and
  1280×720: planet, job board, outfitter and main menu fit (job board fixed for 1280×720 in `patches/0029`; at
  640×480 the HUD's "no target" label shows under the Bank button). Still to check: map, info, conversation,
  preferences; 1920×1080 and 480×320.
- [ ] Fullscreen: `SDL_WINDOW_FULLSCREEN_DESKTOP` and `pm_platform_helper` (sway/ROCKNIX). 0rbe's lesson: test 16:9 and 1:1 against **real SDL2**, not the Mac's `sdl2-compat`.
- [x] **Readable text on the Brick** (owner: too small at 100 %): 120 % UI zoom plus the `handheld_layout` plugin
  (`tools/make_layout.py`: menu side panels, planet screen and its sub-panels moved in for 4:3) and a 16 px UI font
  by default (`patches/0007`, `0008`, `0014`, `0032`).
- [ ] Readable text at 640×480 (80 %): check on a device.

**Done when:** screenshots of the main panels at 640×480, 1024×768, 1280×720 and 720×720 with nothing cut off, saved in `docs/shots/`.

### Phase 6 — Playability

FPS is hard to measure on a handheld and doesn't say whether the game plays well (owner, 2026-12-08), so the port is
judged by how it plays: **smooth** · **playable** (some slowdown, nothing that gets in the way) · **too slow** (slow
motion, stutter or lagging controls). ES ties game speed to the frame rate, so a device that can't keep up shows as
slow motion. It is question 4 of `docs/TEST-MATRIX.md`.

- [ ] Rate the Brick Pro in four scenes: an empty system, a battle with more than 10 ships, nebulae, many projectiles.
- [ ] Levers if a scene is too slow, least to most invasive: drop the menu's animated background, lower the star/dust density, lower effect quality (existing preferences), limit the view zoom, set `--tq-threads` (TaskQueue threads) to the core count.
- [ ] Read `scaling_max_freq` while the port runs: when idle, NXRedux caps the CPU at 600 MHz–1.0 GHz (out of 2.0 GHz). See whether PortMaster or the firmware raises it, or whether the port must ask for it (and how, without branching on the CFW).

**Done when:** normal flight is smooth and large battles at least playable on the Brick Pro, with the ratings in
`docs/TEST-MATRIX.md`, or there is a documented decision.

### Phase 7 — PortMaster packaging

- [x] `port/Endless Sky.sh`: the PortMaster header first (nothing between it and the shebang), `get_controls`, gptokeyb2 (no `.ini`), `pm_platform_helper`, `--resources "$GAMEDIR/gamedata" --config "$GAMEDIR/conf"`, `pm_finish`.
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
      ├── gamedata.7z                 gamedata/ (data/ images/(.ktx) sounds/ shaders/ plugins/ …) as one 7z (68 MB);
      │                               the script extracts it with PortMaster's 7zzs on the first launch, then deletes it
      ├── licenses/                   LICENSE.endlesssky.txt (GPL-3.0), LICENSE.endlesssky-assets.txt (upstream's
      │                               `copyright` file: CC-BY-SA 4.0, CC-BY 4.0, CC0, PD…), LICENSE.openal-soft.txt,
      │                               LICENSE.libmad.txt, LICENSE.flac.txt, LICENSE.minizip.txt, LICENSE.libpng.txt,
      │                               LICENSE.libjpeg-turbo.txt, LICENSE.zlib.txt, LICENSE.libuuid.txt, LICENSE.libavif.txt
      └── libs.aarch64/               only if ldd on some CFW asks for it
  ```
  Saves go in `endlesssky/conf/` (`saves/`, `preferences.txt`, `keys.txt`, `errors.txt`).
- [x] Files > 90 MB and > 100 files (bot warning on beta 1): `tools/port_zip.py` packs `gamedata/` (3878 files, 315 MB) into a reproducible `.tar.gz` (fixed dates since 2026-12-10) split in 80 MB parts (87 MB in all; a per-part progress message was tried on 2026-12-10 and dropped: portmsg can't update a card, so each update blanked the screen); `Endless Sky.sh` joins and extracts them on the first launch (`cat | gunzip -c | tar -xf -`: BusyBox 1.27's tar has no `--no-same-owner`), with `pm_message` / `pm_show_error`. 21 files in the zip. Verified on the Brick (2026-12-08): extracted and started.
- [x] PR review (2026-12-13): the data ships as one `gamedata.7z` (68 MB, reproducible, `7zz` on the Mac), extracted with PortMaster's `"$controlfolder/7zzs.$DEVICE_ARCH" x -y -o"$GAMEDIR"` (no `tar`, no owners); 20 files in the zip; `port.json` byte for byte (`items_opt: []`). `make pmcheck` clean; extraction checked on the Mac (identical to `gamedata/`). Verified on the Brick (2026-12-13, clean manual install, `docs/logs/brick-2026-12-13-7z.txt`): 3879 files extracted by 7zzs 24.09, archive deleted, game and Select + Start exit OK. Pushed to the PR branch (f2c3099).
- [x] `make port` (🔁): checks CRLF, the script header, `port.json`, symlinks, files > 90 MB and stray files, writes `out/endlesssky.zip` and checks its layout and ≤ 100 files. Also `shellcheck -S error` and the screenshot's size (640×480, < 100 KB), added 2026-12-10.
- [x] Run the official checks on a PortMaster-New clone (🔁 as in 0rbe): `python3 tools/build_release.py --do-check` clean on 2026-12-10 (sparse clone in `~/dev/PortMaster-New`, `ports/endlesssky/` laid out from the zip: the PR folder holds the `.tar.gz` parts, not `gamedata/`; 21 files). `--quick-build endlesssky` gives the same zip as ours (only `README.md` vs `endlesssky.md`) and `build_gameinfo.py` is clean (2026-12-10).
- [x] Screenshot (cover optional) captured **on the Brick Pro** (`SIGUSR1`, `patches/0027`, docs/TESTING.md §6), scaled to 640×480 and compressed under 100 KB: in flight, 61 KB.

**Done when:** `build_release.py --do-check` is clean, and the zip installed through `autoinstall` on the Brick Pro starts, saves and quits with Select+Start.

### Phase 8 — Multi-CFW testing and PR

- [ ] Test on the Brick Pro with PortMaster on the firmwares the owner has (TrimUI stock, Knulli, muOS…). Never present as tested what hasn't been.
- [x] Testing thread in `#testing-n-dev` (PortMaster requires it before accepting the PR), opened 2026-12-08 with beta 1: https://discord.com/channels/1122861252088172575/1579960924767523017 — wanted: rk3326 and h700 at 640×480 (**is 1 GB enough?**), rk3566 (Panfrost and Libmali), sd865 (ROCKNIX, Wayland), 720×720.
- [x] Every CFW and resolution in the PR template reported (2026-12-10): RG353V dArkOS, RG351V AmberELEC (rk3326, 1 GB), RGSP muOS, RG CubeXX Knulli (720×720), X55 ROCKNIX Libmali and Panfrost, plus RP5 ROCKNIX Adreno and the Brick Pro. dArkOS didn't exit properly → gptokeyb2 gets `"endlesssky"` (next beta).
- [x] Release folder in the repo (owner, 2026-12-10): `make release` → `release/endlesssky/`, the PR's `ports/endlesssky/`; `make pmcheck` runs `build_release.py --do-check` on it (clean).
- [x] Next release with the gptokeyb2 fix and `reqs`, re-checked on the Brick Pro by the owner: 0.11.4, the first release (2026-12-10, `v0.11.4`).
- [ ] Announce 0.11.4 in the thread; ask for a dArkOS re-check of the exit.
- [x] PortMaster-New PR: PortsMaster/PortMaster-New#2939 (2026-12-10). Review pending.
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
| Performance on the GE8300 or the A53 | Phase 6: battles rated "too slow" | Lower effects and density; if not enough, document it as a limitation |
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
7. **Language** → **decided:** every document and `.md` file is in English (CLAUDE.md rule 1).
8. **Testing** → **decided (owner, 2026-12-08):** platform-agnostic: one list of checks for any device
   (`docs/TEST-MATRIX.md`); a platform only appears once someone reports on it. Playability is rated (smooth /
   playable / too slow), not measured in FPS.

---

## 7. "Before saying something is done" checklist (as in 0rbe)

- `make build` with no new warnings · `readelf -d` with only the allowed NEEDED entries · `min_glibc` measured and recorded in `port.json`
- Tested on the Brick Pro (anything that depends on the device stays "not verified" until the owner confirms it) · the device log saved in `docs/logs/`
- `make port` + `build_release.py --do-check` clean
- Documentation up to date, in English: the execution log in `docs/logs/`, this PLAN.md (finished tasks marked) and `CLAUDE.md`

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

