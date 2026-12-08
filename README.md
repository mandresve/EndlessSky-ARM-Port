# Endless Sky

Explore other star systems. Earn money by trading, carrying passengers, or completing missions. Use your earnings to
buy a better ship or to upgrade the weapons and engines on your current one. Blow up pirates. Take sides in a civil
war. Or leave human space behind and hope to find some friendly aliens whose culture is more civilized than your
own...

Endless Sky is a sandbox-style space exploration game similar to Elite, Escape Velocity, or Star Control. You start
out as the captain of a tiny spaceship and can choose what to do from there. The game includes a major plot line and
many minor missions, but you can choose whether you want to play through the plot or strike out on your own as a
merchant or bounty hunter or explorer.

See the [player's manual](https://github.com/endless-sky/endless-sky/wiki/PlayersManual) for more information, or
the [home page](https://endless-sky.github.io/) for screenshots and the occasional blog post.

*(Introduction from [Endless Sky's README](https://github.com/endless-sky/endless-sky#readme).)*

## About this port (EndlessSky-ARM-Port)

A port of **[Endless Sky](https://github.com/endless-sky/endless-sky)** — the free, open-source space exploration,
trading and combat game — to ARM64 handhelds through **[PortMaster](https://portmaster.games/)**. It is developed
on the TrimUI Brick Pro and aims at every AArch64 device and firmware PortMaster supports.

The port is built from **[endless-mobile](https://github.com/thewierdnut/endless-mobile)** by thewierdnut, which
adds gamepad play, a UI zoom for small screens and ETC2-compressed textures to Endless Sky. Packaged for PortMaster
by M.A. Vélez-Guerrero ([@mandresve](https://github.com/mandresve)).

> **Status: in development — not released yet.** The game runs on the TrimUI Brick Pro: a new pilot can be
> created and played with the pad, with a larger UI (120 % zoom, 4:3 menu layouts) and an on-screen keyboard.
> Controls, memory and the remaining screens are being worked on.
> See [PLAN.md](PLAN.md) for the roadmap and [Tested platforms](#tested-platforms) for what has actually run.

## Screenshots

None yet. PortMaster requires screenshots captured on a real device; they will be added once the game is playable.

## Downloads & Installation

There is no release yet. When there is one, it will be the standard PortMaster package, `endlesssky.zip`:

1. Copy `endlesssky.zip` as is (don't unzip and re-zip it) into PortMaster's `autoinstall` folder.
2. Open PortMaster; it installs the game.
3. Launch **Endless Sky** from your device's Ports menu.

Alternatively, extract the ZIP into your firmware's `ports` folder, so that it holds `Endless Sky.sh` and the
`endlesssky/` folder. The game is Ready to Run: all of its data is included.

## Controls

Planned default layout (Phase 4 of the plan; it will be confirmed by playing). The game reads the controller itself
through PortMaster's SDL mapping; endless-mobile also lets you remap every button in-game.

| Button | In flight | In menus |
|---|---|---|
| Left stick / D-Pad | Turn, thrust, reverse | Move the selection |
| A | Land / interact | Accept |
| B | Afterburner | Back |
| X | Hyperspace jump | — |
| Y | Radial menu (scan, hail, board, fleet orders…) | — |
| R2 / L2 | Primary / secondary weapons | — |
| R1 / L1 | Next target / select secondary weapon | Next / previous tab |
| Select | Star map | — |
| Start | Main menu / pause | — |
| Start + Select | Exit | Exit |

Everything is meant to be playable with the D-Pad and buttons alone.

## Compatibility

The port is meant to be device-agnostic: one AArch64 binary that uses each firmware's own SDL2 and OpenGL ES
driver, reads controllers through PortMaster's mappings, picks its UI zoom from the screen size and works on 4:3,
16:9 and 1:1 screens. It needs **OpenGL ES 3.0**, **glibc 2.29** or newer, and libstdc++ from GCC 9 or newer
(`GLIBCXX_3.4.26`).

Memory is the main constraint: Endless Sky was written for desktops, and handhelds with 1 GB of RAM share it with
the GPU. Reducing its memory use is the current work (Phase 3).

### Tested platforms

Only what has actually run is listed. "Not tested" means nobody has tried it yet, not that it fails.

| Device | SoC / GPU | Firmware | PortMaster | Screen | Controller | Result | Date | By |
|---|---|---|---|---|---|---|---|---|
| TrimUI Brick Pro | A133P / PowerVR GE8300 | NXRedux 2.5.1 | 2026.11.17 | 1024×768 (4:3) | built-in (Xbox 360 mapping) | ⚠️ reaches the main menu (KTX build), memory very tight; gameplay not yet checked. The PNG build ran out of memory while loading | 2026-12-06 | developer |

Wanted, before the PortMaster pull request (PortMaster requires several firmwares and 640×480):

| Kind of device | Example | Why it matters |
|---|---|---|
| rk3326, 640×480, 1 GB | R36S, RG351 (ArkOS / dArkOS / AmberELEC) | smallest screen, Mali-G31, oldest libraries |
| h700, 640×480 | RG35XX family (muOS / Knulli) | very common, Mali-G31 |
| rk3566, 640×480 or 720×720 | RG353, RGB30 (ROCKNIX Panfrost / Libmali) | two GPU drivers, square screen |
| Snapdragon, 16:9 | Retroid Pocket 5 / Odin (ROCKNIX) | Wayland/sway, wide screen, more RAM |

If you test it, please report as described in [Testing & Feedback](#testing--feedback).

## Saves & Logs

| What | Where |
|---|---|
| Saved games, preferences, key bindings | `ports/endlesssky/conf/` (`saves/`, `preferences.txt`, `keys.txt`) |
| Launch log (script, SDL, driver messages) | `ports/endlesssky/log.txt` |
| Game warnings and errors | `ports/endlesssky/conf/errors.txt` |

The game data stays in `ports/endlesssky/gamedata/`, so saves never depend on the firmware's home folder.

## Technical Details

| Property | Value |
|---|---|
| Architecture | AArch64 |
| Graphics | OpenGL ES 3.0 (GLES 3.0 context, ETC2 textures planned) |
| Libraries used from the firmware | SDL2 (2.0.20 or newer), libGLESv2, libstdc++, libc |
| Libraries built in (static) | OpenAL Soft, libpng, libjpeg-turbo, libmad, FLAC, minizip, zlib, libuuid, libavif |
| Base | endless-mobile release 64 (Endless Sky 0.11.4) |

## Compile

The binary is built in Docker (Ubuntu 20.04 arm64, g++-10) from endless-mobile at the commit in
[`UPSTREAM`](UPSTREAM) plus the patches in [`patches/`](patches):

```sh
make image && make src && make build    # → ~/dev/endlesssky-port/build/endlesssky.aarch64
```

Details: [docs/BUILD.md](docs/BUILD.md).

## Testing & Feedback

When reporting a result, please include:

- device, firmware (and version), screen resolution;
- what happened (a photo of the screen helps);
- `ports/endlesssky/log.txt` and `ports/endlesssky/conf/errors.txt`;
- for controller problems: which physical button did what.

How reports are handled: [docs/TESTING.md](docs/TESTING.md). A PortMaster Discord testing thread will be opened
when there is a playable build.

## Repository layout

| Path | Contents |
|---|---|
| `PLAN.md` | Plan: verified facts, phases, risks, decisions |
| `CLAUDE.md` | Working rules and current status (hand-over document) |
| `UPSTREAM`, `patches/` | The exact endless-mobile commit and the port's changes to it |
| `port/` | Launch script, gptokeyb2 config and (later) PortMaster metadata |
| `docker/`, `Makefile` | Build environment |
| `probe/` | Device probes (Phase 0) |
| `docs/` | Build and testing guides, device logs, execution log |

## License & Credits

The port's code and scripts are GPL-3.0, like Endless Sky. Endless Sky is by Michael Zahniser and its contributors;
its art and sounds keep their own licenses (Creative Commons and public domain, listed in its `copyright` file).
endless-mobile is by thewierdnut. Thanks to the PortMaster team for the tooling.
