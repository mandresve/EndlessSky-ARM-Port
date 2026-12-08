# Endless Sky ARM Handhelds Port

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

## About this port (EndlessSky-ARM-Port)

A port of **[Endless Sky](https://github.com/endless-sky/endless-sky)** — the free, open-source space exploration,
trading and combat game — to ARM64 handhelds through **[PortMaster](https://portmaster.games/)**. It is developed
on the TrimUI Brick Pro and aims at every AArch64 device and firmware PortMaster supports.

The port is built from **[endless-mobile](https://github.com/thewierdnut/endless-mobile)** by thewierdnut, which
adds gamepad play, a UI zoom for small screens and ETC2-compressed textures to Endless Sky. Packaged for PortMaster
by M.A. Vélez-Guerrero ([@mandresve](https://github.com/mandresve)), who adapted it to handhelds: every screen is
usable with the controller alone, an on-screen keyboard for names and quantities, a larger interface with 4:3
layouts, and help texts and hints that name the controller's buttons.

> **Status: first beta.** Playable on the TrimUI Brick Pro with the controller alone: creating a pilot, the
> planet's screens, the shops and flying. Other devices and firmwares are not tested yet: that is what the beta is
> for. See [Tested platforms](#tested-platforms) and [PLAN.md](PLAN.md) for the roadmap.
>
> **Testing thread:** [Endless Sky on the PortMaster Discord](https://discord.com/channels/1122861252088172575/1579960924767523017) (`#testing-n-dev`; join the
> [PortMaster Discord](https://discord.gg/portmaster) first if the link doesn't open). Reports welcome!

## Screenshots

![In flight on the TrimUI Brick Pro](port/screenshot.png)

In flight on the TrimUI Brick Pro (captured on the device, scaled to 640×480).

## Downloads & Installation

The beta is the standard PortMaster package, `endlesssky.zip` (about 96 MB), from the
[beta 1 release](https://github.com/mandresve/EndlessSky-ARM-Port/releases/tag/beta1) (a testing build for
the [PortMaster Discord testing thread](https://discord.com/channels/1122861252088172575/1579960924767523017), not yet in PortMaster's catalogue):

1. Copy `endlesssky.zip` as is (don't unzip and re-zip it) into PortMaster's `autoinstall` folder.
2. Open PortMaster; it installs the game.
3. Launch **Endless Sky** from your device's Ports menu. The first start takes a little longer.

Alternatively, extract the ZIP into your firmware's `ports` folder, so that it holds `Endless Sky.sh` and the
`endlesssky/` folder. The game is ready to run: all of its data is included.

## Controls

The minimum controller is the TrimUI Brick Pro's: D-Pad, A/B/X/Y, L1/R1, L2/R2, Start/Select and **two analog
sticks** (the game has too many actions for fewer controls). The game reads the controller through PortMaster's SDL
mapping. Every screen works with the controller alone; there is no mouse or keyboard on a handheld. Default layout:

| Button | In flight | In menus and panels |
|---|---|---|
| D-Pad | Thrust (up), reverse (down), turn (left / right) | Move the selection |
| Left stick | Point the ship (push fully to thrust) | Move the selection |
| A | Land on a planet or station (press again for another one) | Press the selected button |
| B | Board the selected ship (disabled ships only) | Back / close |
| X | Scan the selected ship | — |
| Y | Hyperspace jump (to the system picked on the map) | Ship info: rename the ship |
| L2 / R2 | Fire primary / secondary weapons | — |
| L1 (hold) | Radial menu (see below) | Landed: player info. Conversations: page up |
| R1 | Select the next secondary weapon | Conversations: page down |
| Right stick ← / → | Select the next ship / the nearest hostile ship | Map: switch between side panel, map and buttons |
| Right stick ↑ / ↓ | — | Scroll text and lists |
| L3 / R3 | Stop the ship / afterburner (hold) | — |
| Select | Star map | Cancel a dialog |
| Start | Game menu (preferences, pilots, quit) | Accept typed text |
| F1 / F2 (TrimUI Brick) | Not assigned: choose their actions in Preferences → Controls | — |

**Radial menu:** hold L1, push a stick towards an icon and let go of L1. It has player info, fast-forward, pause,
help, the message log, hail, cloak, fighters, turret tracking, the nearest asteroid and *Fleet orders*, a second
menu for your escorts: aim at an order with a stick and press A (B closes it). Orders go to all your escorts.

**Typing** (pilot name, ship names, quantities): an on-screen keyboard opens when the game asks for text. Move
with the D-Pad or the stick and press A on a key, or use B delete, Y space, X shift and Start accept. Press A on a
text field to open the keyboard again.

**Job Board:** the left stick moves over the map and the D-Pad through the mission lists; A acts on the
last one you used: on the map it picks the system (and its first mission), after the D-Pad it accepts the selected
mission (or offers to abort one of yours). Push the right stick right for Find / Done.

**Map** (Select): the left stick moves over the systems, A picks the destination, B closes the map, and Y (in
flight) jumps there.

**Changing the buttons:** Preferences → Controls lists every action with its button ("L1 menu" means the radial
menu). Press A on an action, then the new button; A again keeps the old one and Start unbinds it. To go back to the
port's defaults, delete `conf/keys.txt` in the port's folder.

**Quitting:** Start → Quit, or PortMaster's Select + Start. The game saves itself every time you take off.

**Getting started:** you begin landed on New Boston. The *Job Board* has missions (A on "Accept Mission"),
*Trading* buys cargo cheap to sell elsewhere, the *Shipyard* and *Outfitter* upgrade your ship, and *Depart* takes
off. In flight, Select opens the map to pick a destination, Y jumps there and A lands. The game's help messages
name the buttons to press; the player's manual explains the rest:
https://github.com/endless-sky/endless-sky/wiki/PlayersManual

## Compatibility

The port is meant to be device-agnostic: one AArch64 binary that uses each firmware's own SDL2 and OpenGL ES
driver, reads controllers through PortMaster's mappings and adapts its interface to the screen size. It needs
**OpenGL ES 3.0**, **glibc 2.29** or newer, libstdc++ from GCC 9 or newer (`GLIBCXX_3.4.26`) and a controller with
**two analog sticks**. Extra buttons that a firmware's mapping leaves out (the TrimUI Brick's F1 / F2) are added
from [`port/controller extras.txt`](port/controller%20extras.txt), matched by the controller's GUID.

Memory is the main constraint: Endless Sky was written for desktops, and handhelds with 1 GB of RAM share it with
the GPU. On the Brick Pro the game uses about 400 MB and leaves about 90 MB free in the menus and on a planet (in flight
and in large battles it is still to be measured).

### Tested platforms

Only what has actually run is listed. "Not tested" means nobody has tried it yet, not that it fails.

| Device | SoC / GPU | Firmware | PortMaster | Screen | Controller | Result | Date | By |
|---|---|---|---|---|---|---|---|---|
| TrimUI Brick Pro | A133P / PowerVR GE8300 | NXRedux 2.5.1 | 2026.11.17 | 1024×768 (4:3) | built-in (Xbox 360 mapping) | ✅ beta checklist passed with the controller (docs/logs/brick-beta-checklist.txt): new pilot, planet screens, shops, job board, flight, map, radial menu, F1/F2, audio; no freezes or slowdowns seen; *Fleet orders* not tried; memory tight (~71 MB free in flight) | 2026-12-08 | developer |

Wanted (PortMaster requires several firmwares and 640×480 before accepting a port):

| Kind of device | Example | Why it matters |
|---|---|---|
| rk3326, 640×480, 1 GB | R36S, RG351 (ArkOS / dArkOS / AmberELEC) | smallest screen, Mali-G31, oldest libraries |
| h700, 640×480 | RG35XX family (muOS / Knulli) | very common, Mali-G31 |
| rk3566, 640×480 or 720×720 | RG353, RGB30 (ROCKNIX Panfrost / Libmali) | two GPU drivers, square screen |
| Snapdragon, 16:9 | Retroid Pocket 5 / Odin (ROCKNIX) | Wayland/sway, wide screen, more RAM |
| TrimUI Brick / Brick Pro, other firmwares | stock, Knulli, muOS, NextUI | same device, other system libraries |

If you test it, please report as described in [Testing & Feedback](#testing--feedback).

## Saves & Logs

| What | Where |
|---|---|
| Saved games, preferences, key bindings | `ports/endlesssky/conf/` (`saves/`, `preferences.txt`, `keys.txt`) |
| Launch log (script, SDL, display, GPU, memory, controller) | `ports/endlesssky/log.txt` |
| Game warnings and errors | `ports/endlesssky/conf/errors.txt` |

The game data stays in `ports/endlesssky/gamedata/`, so saves never depend on the firmware's home folder.

## Technical Details

| Property | Value |
|---|---|
| Architecture | AArch64 |
| Graphics | OpenGL ES 3.0, ETC2-compressed textures (`.ktx`, from endless-mobile's Android build) |
| Libraries used from the firmware | SDL2 (2.0.20 or newer), libGLESv2, libstdc++, libc |
| Libraries built in (static) | OpenAL Soft, libpng, libjpeg-turbo, libmad, FLAC, libogg, minizip, zlib, libuuid, libavif |
| Base | endless-mobile release 64 (Endless Sky 0.11.4) plus the port's patches |

## Compile

The binary is built in Docker (Ubuntu 20.04 arm64, g++-10) from endless-mobile at the commit in
[`UPSTREAM`](UPSTREAM) plus the patches in [`patches/`](patches):

```sh
make image && make src && make build    # → ~/dev/endlesssky-port/build/endlesssky.aarch64
make stage && make port                 # → ~/dev/endlesssky-port/out/endlesssky/ (PR folder) and endlesssky.zip
```

Details: [docs/BUILD.md](docs/BUILD.md).

## Testing & Feedback

Please report in the [testing thread on PortMaster's Discord](https://discord.com/channels/1122861252088172575/1579960924767523017) (or open a GitHub issue).
When reporting a result, please include:

- device, firmware (and version), screen resolution;
- what happened (a photo of the screen helps);
- `ports/endlesssky/log.txt` and `ports/endlesssky/conf/errors.txt`;
- for controller problems: which physical button did what.

How reports are handled: [docs/TESTING.md](docs/TESTING.md).

## Repository layout

| Path | Contents |
|---|---|
| `PLAN.md` | Plan: verified facts, phases, risks, decisions |
| `CLAUDE.md` | Working rules and current status (hand-over document) |
| `UPSTREAM`, `patches/` | The exact endless-mobile commit and the port's changes to it |
| `port/` | Launch script, gptokeyb2 config, PortMaster metadata and README, licenses, the help-text plugin and the controller extras |
| `tools/` | Layout plugin generator, PortMaster zip builder, headless preview with a virtual controller |
| `docker/`, `Makefile` | Build and preview environments |
| `probe/` | Device probes (Phase 0) |
| `docs/` | Build and testing guides, device logs, execution log |

## License & Credits

The port's code and scripts are GPL-3.0, like Endless Sky. Endless Sky is by Michael Zahniser and its contributors;
its art and sounds keep their own licenses (Creative Commons and public domain, listed in its `copyright` file,
shipped as `endlesssky/licenses/LICENSE.endlesssky-assets.txt`). endless-mobile is by thewierdnut. Thanks to the
PortMaster team for the tooling.
