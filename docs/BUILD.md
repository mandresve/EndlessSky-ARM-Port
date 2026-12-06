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

1. `CMake: with ES_GLES, link GLESv2 directly and don't require GLEW` — handheld firmwares have no GLVND.
2. `GameWindow: build against SDL 2.0.20 headers` — `SDL_HINT_VIDEODRIVER` (2.0.22+) only in headless mode.
3. `ConversationPanel: pre-fill a random pilot name` — a new game needs a name and a pad can't type one.
4. `UI: move the gamepad cursor with the D-Pad in menus` — only the left stick did.
5. `DialogPanel: make the dialog buttons selectable with the gamepad cursor` — dialogs had no zones.

To change the game: commit on branch `portmaster` in `~/dev/endlesssky-port/endless-mobile`, then `make patches`
and commit `patches/` here. `make src` rebuilds the clone from scratch with them.

## Expected result

`make check-bin` (output of the first good build: `docs/logs/build-check-bin.txt`):

- NEEDED: `libSDL2-2.0.so.0`, `libGLESv2.so.2`, `libstdc++.so.6`, `libm.so.6`, `libgcc_s.so.1`, `libc.so.6`,
  `libpthread.so.0`, `libdl.so.2`, `ld-linux-aarch64.so.1` — only system libraries PortMaster allows.
- Highest `GLIBC_2.29`, `GLIBCXX_3.4.26`, `CXXABI_1.3.9`. Size ~5.6 MB stripped.
- All 81 SDL functions it imports exist in SDL 2.0.20.

## Harmless messages

- `CMake Error: failed to create symbolic link '…/endless-mobile/build/compile_commands.json'` — upstream's IDE
  helper; the build directory lives elsewhere. Configuration continues.
- `lto1: note: parameter passing for argument of type 'struct pair' … changed … in GCC 10.1` — ABI note, no effect.
- One upstream warning: `PreferencesPanel.cpp: unused variable 'isConflicted'`.
