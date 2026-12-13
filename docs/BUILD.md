# Building endlesssky.aarch64

The game is built natively for arm64 inside Docker (Colima on an Apple Silicon Mac), from endless-mobile at the
commit pinned in `UPSTREAM` plus the patch series in `patches/`.

## Requirements

- Apple Silicon Mac (any arm64 Linux host with Docker also works) with ~10 GB of free disk.
- `brew install colima docker`, then once per boot: `colima start --cpu 6 --memory 8 --vm-type vz`.
  Link-time optimisation needs the memory. Colima only shares `$HOME` with containers, so `WORK` must be under it.

## Steps

```sh
make image    # Ubuntu 20.04 arm64, g++-10, static deps, SDL2 2.0.20 for linking
make src      # endless-mobile at UPSTREAM (+ its release tag) → ~/dev/endlesssky-port/endless-mobile, applies patches/
make build    # configure + compile + strip → ~/dev/endlesssky-port/build/endlesssky.aarch64, then make check-bin
make stage && make port    # the PortMaster folder and zip (see Package)
```

`make shell` opens a shell in the build container.

## What the image provides and why

| Piece | Version | How | Why |
|---|---|---|---|
| Base | Ubuntu 20.04 arm64 | — | glibc 2.31: the binary needs at most `GLIBC_2.29` |
| Compiler | g++-10 | apt | libstdc++ ≤ `GLIBCXX_3.4.28` (the Brick's limit; GCC 11 would need 3.4.29) |
| CMake | 3.31.6 | pip | the game needs ≥ 3.21 |
| SDL2 | 2.0.20 | source, shared, video backends off | link-only; each firmware's own SDL2 is used at run time. 2.0.20 is the API baseline (endless-mobile's Android version) |
| openal-soft | 1.23.1 | source, static | ALSA required, SDL2 backend on |
| libavif | 1.0.4 | source, static, no codecs | required by CMake; no AVIF image in the game. `VCPKG_TARGET_TRIPLET` is set only so it installs its CMake config |
| zlib, libpng, libjpeg-turbo, libmad, FLAC/FLAC++, libogg, minizip, libuuid | Ubuntu 20.04 | apt `.a` | static; their `.so` link symlinks are deleted so the linker can't pick them |

## Build flags (Makefile)

- `-DES_GLES=ON` (GLES 3.0 context), `-DCMAKE_BUILD_TYPE=Release` (LTO on), `-DBUILD_TESTING=OFF`, no vcpkg.
- `-march=armv8-a -mtune=cortex-a53`: runs on every aarch64 device PortMaster supports.
- `-Wl,--as-needed`; `CMAKE_CXX_STANDARD_LIBRARIES="-logg -lz -lm"` completes the static FLAC and minizip link;
  `CMAKE_SKIP_RPATH=ON`.
- CMake runs from inside the source tree so `git describe --tags` gives the version (`0.11.4-64-<n>-g<hash>`).

## Patches (`patches/`, branch `portmaster`)

34 patches on endless-mobile release 64; each file's header explains its change. By topic:

| Topic | Patches | What |
|---|---|---|
| Build | 0001, 0002 | Link GLESv2 directly (no GLVND on handhelds); build against SDL 2.0.20 headers |
| Startup and diagnostics | 0003, 0027, 0028 | Random pre-filled pilot name; screenshots on `SIGUSR1`; display / GL / RAM lines in the log |
| Screen | 0007, 0008, 0014, 0025, 0029, 0032 | Zoom in on 4:3 screens (120 % default), 16 px UI font by default (14/16/18), job board fits narrow screens |
| Every screen with the pad | 0004–0006, 0009, 0010, 0015, 0017–0019, 0023, 0024 | Cursor zones for dialogs, preferences, scenarios, gamerules, shops, fleet list, ship info, logbook; D-Pad drives lists |
| Typing | 0011, 0015, 0033 | On-screen keyboard for names and quantity boxes; L1 hides it and shows it again |
| Help for the pad | 0034 | First-time help on conversations, landing and the keyboard (texts in `port/plugin/help.txt`) |
| Pad bindings and hints | 0012, 0013, 0016, 0020–0022, 0026, 0030, 0031 | D-Pad flies, right stick scrolls, Start / Select / L1 / R3, B goes back, radial menu with every command and fleet orders, pad-only Controls page, hints name pad buttons, F1 / F2 from `controller extras.txt` |

To change the game: commit on branch `portmaster` in `~/dev/endlesssky-port/endless-mobile`, then `make patches`
and commit `patches/` here. `make src` rebuilds the clone from scratch with them.

## Package

```sh
make stage    # → ~/dev/endlesssky-port/out/endlesssky/: binary, gamedata (Android .ktx images, sounds, data,
              #   the handheld_layout plugin from tools/make_layout.py and port/plugin/help.txt, controller extras)
make port     # adds port.json, gameinfo.xml, README.md, the screenshot and licenses/, checks PortMaster's rules
              #   (CRLF, script header, JSON, shellcheck -S error, screenshot 640x480 < 100 KB, symlinks,
              #   files > 90 MB, ≤ 100 files) and writes out/endlesssky.zip
make release  # unpacks the zip into release/endlesssky/ in this repo: the folder the PortMaster-New pull request
              #   adds as ports/endlesssky/ (README, port.json, gameinfo.xml, screenshot next to the script)
make pmcheck  # PortMaster-New's own check (tools/build_release.py --do-check) on release/endlesssky/;
              #   needs a clone in ~/dev/PortMaster-New (PMNEW=…), a sparse one with tools/ is enough
```

`make port` doesn't re-stage: after `make build` or a change in `port/`, run `make stage port`. In the zip,
`gamedata/` becomes `endlesssky/gamedata.7z` (one LZMA2 archive of ~68 MB, by `tools/port_zip.py`, which needs
`7zz`: `brew install sevenzip`; PortMaster allows 100 files per package and 90 MB per file); `Endless Sky.sh`
extracts it on the first launch with PortMaster's own `$controlfolder/7zzs.$DEVICE_ARCH`. The staged folder keeps
`gamedata/` unpacked for the preview and manual copies. The archive is reproducible (fixed dates, no creation or
access times, a fixed thread count), so it only changes when the data does: git stores `release/` without a new
68 MB copy for every rebuild. `port.json` goes into the zip byte for byte as `port/port.json`.

`release/endlesssky/` is the only place in the repo with the binary and the data (owner's decision, 2026-12-10).
Refresh it with `make stage port release` whenever the binary, the data or anything in `port/` changes, and commit
it with that change.

## Testing without the device

`tools/preview.sh` runs the aarch64 binary headless in Docker (Xvfb + Mesa; image from `docker/preview/`:
`docker build -t endlesssky-preview:jammy docker/preview`) and drives it with a virtual Xbox 360 controller only
(`tools/vpad.py`; no mouse or keyboard, CLAUDE.md rule 10). Steps: `pad:`, `stick:`, `down:` / `up:`, `wait:`,
`shot:`, `usr1`. See the script's header.

## Expected result

`make check-bin` (output of the first good build: `docs/logs/build-check-bin.txt`):

- NEEDED: `libSDL2-2.0.so.0`, `libGLESv2.so.2`, `libstdc++.so.6`, `libm.so.6`, `libgcc_s.so.1`, `libc.so.6`,
  `libpthread.so.0`, `libdl.so.2`, `ld-linux-aarch64.so.1` — only system libraries PortMaster allows.
- Highest `GLIBC_2.29`, `GLIBCXX_3.4.26`, `CXXABI_1.3.9`. About 5.7 MB stripped.
- All 81 SDL functions it imports exist in SDL 2.0.20.

## Harmless messages

- `CMake Error: failed to create symbolic link '…/endless-mobile/build/compile_commands.json'` — upstream's IDE
  helper; the build directory lives elsewhere. Configuration continues.
- `lto1: note: parameter passing for argument of type 'struct pair' … changed … in GCC 10.1` — ABI note, no effect.
- One upstream warning: `PreferencesPanel.cpp: unused variable 'isConflicted'`.
