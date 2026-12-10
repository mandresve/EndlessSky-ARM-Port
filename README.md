<p align="center">
  <img src="port/screenshot.png" alt="Endless Sky on the TrimUI Brick Pro" width="560">
</p>

<h1 align="center">Endless Sky — ARM handhelds port</h1>

<p align="center"><i>Explore the galaxy, trade, fight and take sides in a civil war — on a handheld, with the controller alone.</i></p>

<p align="center">
  <img src="https://img.shields.io/badge/release-0.11.4-2ea043?style=flat-square" alt="Release 0.11.4">
  <img src="https://img.shields.io/badge/for-PortMaster-f0a020?style=flat-square" alt="PortMaster">
  <img src="https://img.shields.io/badge/arch-AArch64-1f6feb?style=flat-square" alt="AArch64">
  <img src="https://img.shields.io/badge/OpenGL%20ES-3.0-1f6feb?style=flat-square" alt="OpenGL ES 3.0">
  <img src="https://img.shields.io/badge/license-GPL--3.0-2ea043?style=flat-square" alt="GPL-3.0">
  <a href="https://discord.com/channels/1122861252088172575/1579960924767523017"><img src="https://img.shields.io/badge/testing-Discord-5865f2?style=flat-square" alt="Testing thread"></a>
</p>

<p align="center">
  <a href="https://github.com/mandresve/EndlessSky-ARM-Port/releases/tag/v0.11.4"><b>Download 0.11.4</b></a> ·
  <a href="https://discord.com/channels/1122861252088172575/1579960924767523017"><b>Testing thread</b></a> ·
  <a href="docs/TEST-MATRIX.md">Test matrix</a> ·
  <a href="PLAN.md">Plan</a> ·
  <a href="https://github.com/endless-sky/endless-sky/wiki/PlayersManual">Player's manual</a>
</p>

---

## About this port

A port of **[Endless Sky](https://github.com/endless-sky/endless-sky)** — the free, open-source space exploration,
trading and combat game — to ARM64 handhelds through **[PortMaster](https://portmaster.games/)**. It is developed
on the TrimUI Brick Pro and aims at every AArch64 device and firmware PortMaster supports.

The port is built from **[endless-mobile](https://github.com/thewierdnut/endless-mobile)** by thewierdnut, which
adds gamepad play, a UI zoom for small screens and ETC2-compressed textures to Endless Sky. Packaged for PortMaster
by M.A. Vélez-Guerrero ([@mandresve](https://github.com/mandresve)), who adapted it to handhelds: every screen is
usable with the controller alone, an on-screen keyboard for names and quantities, a larger interface with 4:3
layouts, and help texts and hints that name the controller's buttons.

> **Status: 0.11.4, the first release** (Endless Sky 0.11.4, the game's latest version). Developed on the TrimUI
> Brick Pro and tested by the PortMaster community on dArkOS, AmberELEC, muOS, Knulli and ROCKNIX (*Tested
> platforms* below). Submitted to PortMaster's catalogue; until it is there, install it from the release. Reports go
> to the [testing thread on PortMaster's Discord](https://discord.com/channels/1122861252088172575/1579960924767523017) (join the
> [PortMaster Discord](https://discord.gg/eqjK6yNQS4) first if the link doesn't open) or to this repo's issues.
> Roadmap: [PLAN.md](PLAN.md).

## The game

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

## Downloads & Installation

Download `endlesssky.zip` (about 96 MB) from the [0.11.4 release](https://github.com/mandresve/EndlessSky-ARM-Port/releases/tag/v0.11.4)
(until the port is in PortMaster's catalogue):

1. Copy `endlesssky.zip` as is (don't unzip and re-zip it) into PortMaster's `autoinstall` folder.
2. Open PortMaster; it installs the game.
3. Launch **Endless Sky** from your device's Ports menu. The first start extracts the game data (a few minutes;
   about 400 MB free space needed).

Alternatively, extract the ZIP into your firmware's `ports` folder, so that it holds `Endless Sky.sh` and the
`endlesssky/` folder. All game data is included.

## Controls

Minimum controller: D-Pad, A/B/X/Y, L1/R1, L2/R2, Start/Select and **two analog sticks** (the game has too many
actions for fewer). Every screen works with the controller alone; the first time you open a screen, a help message
explains its buttons (to see them all again: Preferences → Settings → "Reactivate first-time help").

### Everywhere

| Button | Does |
|--|--|
| D-Pad / left stick | Move the cursor between buttons, list rows and fields |
| A | Press the button or row under the cursor |
| B | Back / close the panel (in flight: board a disabled ship) |
| Start | Game menu (preferences, pilots, quit); in a text field: accept |
| Select | Star map; in a dialog: cancel |
| Right stick ↑ / ↓ | Scroll long texts and lists (descriptions, conversations, help) |

### In flight

| Button | Does |
|--|--|
| D-Pad | Thrust (up), reverse (down), turn (left / right) |
| Left stick | Point the ship; push it fully to thrust |
| L2 / R2 | Fire primary / secondary weapons |
| R1 | Select the next secondary weapon |
| Right stick ← / → | Select the next ship / the nearest hostile ship |
| A | Land on a planet or station (press again for another one) |
| B | Board the selected ship (disabled ships only) |
| X | Scan the selected ship |
| Y | Hyperspace jump to the system picked on the map |
| L3 / R3 | Stop the ship / afterburner (hold) |
| L1 (hold) | Radial menu, below |
| F1 / F2 (TrimUI Brick) | Free: give them an action in Preferences → Controls |

**Radial menu:** hold L1, push a stick towards an icon and let go of L1. It has player info, fast-forward, pause,
help, the message log, hail, cloak, fighters, turret tracking, the nearest asteroid and *Fleet orders*, a second menu
for your escorts: aim at an order with a stick and press A (B closes it). Orders go to all your escorts.

### Screens with their own controls

| Screen | Controls |
|--|--|
| **Landed** (planet) | D-Pad + A on Trading, Job Board, Shipyard, Outfitter, Spaceport…; B closes it; **L1** = player info; *Depart* takes off |
| **Conversations** | Right stick ↑ / ↓ scrolls; **L1 / R1 = page up / down**; D-Pad + A picks an answer |
| **On-screen keyboard** (names, quantities) | D-Pad / left stick + A on a key; B delete, Y space, X capitals, Start accept; **L1 hides it** (to reach what it covers, e.g. a dialog's buttons) and shows it again; A on the text field also brings it back |
| **Star map** (Select) | Left stick moves over the systems, A picks the destination, B closes; **right stick → / ←** moves between the side panel, the map and the buttons (Find, map modes) |
| **Job Board** | **D-Pad** moves through the job lists, A accepts the selected job (or offers to abort one of yours); **left stick** moves over the map, A then picks the system under it; **right stick →** reaches Find / Done (← comes back) |
| **Shipyard / Outfitter** | D-Pad chooses an item, A goes to the buttons on the right (Buy, Sell…); right stick scrolls the description; A on *Quantity* opens the keyboard; on a ship icon: A selects it, B adds it to the selection, Y picks it up to reorder |
| **Trading** | D-Pad to [buy] / [sell] and A; A on the "x 1" boxes changes the amount |
| **Player info** (L1 landed, radial menu in flight) | A on a ship selects it, A again opens its ship info; A on a column header sorts |
| **Ship info** | **Y renames the ship**; A on a weapon hardpoint, then A on another, swaps them (landed) |
| **Preferences → Controls** | A on an action, then the new button; A again keeps the old one, Start unbinds it |

**Quitting:** Start → Quit, or PortMaster's Select + Start. The game saves itself every time you take off. To go back
to the port's default buttons, delete `conf/keys.txt` in the port's folder.

**Getting started:** you begin landed on New Boston. The *Job Board* has missions, *Trading* buys cargo cheap to sell
elsewhere, the *Shipyard* and *Outfitter* upgrade your ship, and *Depart* takes off. In flight, Select opens the map to
pick a destination, Y jumps there and A lands. The player's manual explains the rest:
https://github.com/endless-sky/endless-sky/wiki/PlayersManual

## Compatibility

One AArch64 binary for every device: it uses the firmware's own SDL2 and OpenGL ES driver, PortMaster's controller
mappings, and adapts its interface to the screen size. It needs **OpenGL ES 3.0**, **glibc 2.29** or newer,
libstdc++ from GCC 9 or newer (`GLIBCXX_3.4.26`) and two analog sticks. Buttons a firmware's mapping leaves out (the
TrimUI Brick's F1 / F2) are added from [`port/controller extras.txt`](port/controller%20extras.txt).

Memory is the main constraint: on 1 GB devices the GPU shares the RAM. On the Brick Pro the game uses about 420 MB
and leaves 70–90 MB free (large battles not yet measured).

### Tested platforms

Only what has actually run is listed. "Not tested" means nobody has tried it yet, not that it fails. What is still
left to test: [`docs/TEST-MATRIX.md`](docs/TEST-MATRIX.md) (the checks, every report, and which kinds of hardware are
still missing).

| Device | SoC / GPU | Firmware | PortMaster | Screen | Controller | Result | Date | By |
|---|---|---|---|---|---|---|---|---|
| TrimUI Brick Pro | A133P / PowerVR GE8300 | NXRedux 2.5.1 | 2026.11.17 | 1024×768 (4:3) | built-in (Xbox 360 mapping) | ✅ [beta checklist](docs/logs/brick-beta-checklist.txt) passed with the controller; 0.11.4 [release run](docs/logs/brick-2026-12-10-release.txt) from a clean install; *Fleet orders* not tried; ~71 MB RAM free in flight | 2026-12-10 | developer |
| Retroid Pocket 5 | Snapdragon 865 / Adreno 650 | ROCKNIX | ? | 1920×1080 (16:9) | built-in | ✅ beta 2 "worked well": readable, saves kept | 2026-12-08 | tester (Discord) |
| Anbernic RG353V | RK3566 / Mali-G52 | dArkOS | ? | 640×480 (4:3) | built-in | ⚠️ works, but didn't exit properly on beta 2 (gptokeyb2; fixed in 0.11.4, re-check pending) | 2026-12-10 | tester (Discord) |
| Anbernic RG351V | RK3326 / Mali-G31 | AmberELEC | ? | 640×480 (4:3) | built-in | ✅ | 2026-12-10 | tester (Discord) |
| Anbernic RGSP (RG35XX SP or RG34XX SP) | H700 / Mali-G31 | muOS | ? | ? | built-in | ✅ | 2026-12-10 | tester (Discord) |
| Anbernic RG CubeXX | H700 / Mali-G31 | Knulli | ? | 720×720 (1:1) | built-in | ✅ | 2026-12-10 | tester (Discord) |
| Powkiddy X55 | RK3566 / Mali-G52 | ROCKNIX (Libmali and Panfrost) | ? | 1280×720 (16:9) | built-in | ✅ | 2026-12-10 | tester (Discord) |

Any device is welcome. Every CFW and resolution PortMaster requires has now been reported
([the list](docs/TEST-MATRIX.md#submission-requirements)); only the optional 480×320 is still open.

## Saves & Logs

| What | Where |
|---|---|
| Saved games, preferences, key bindings | `ports/endlesssky/conf/` (`saves/`, `preferences.txt`, `keys.txt`) |
| Launch log (script, SDL, display, GPU, memory, controller) | `ports/endlesssky/log.txt` |
| Game warnings and errors | `ports/endlesssky/conf/errors.txt` |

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

Report in the [Discord testing thread](https://discord.com/channels/1122861252088172575/1579960924767523017) or in a GitHub issue, with:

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
| `port/` | Launch script, gptokeyb2 config, PortMaster metadata and README, licenses, the plugin files (help texts, porter credit) and the controller extras |
| `release/endlesssky/` | The finished port as PortMaster-New's `ports/endlesssky/`: the zip's content, unpacked (binary and the data as split `.tar.gz`) |
| `tools/` | Layout plugin generator, PortMaster zip builder, headless preview with a virtual controller |
| `docker/`, `Makefile` | Build and preview environments |
| `probe/` | Device probes (Phase 0) |
| `docs/` | Build and testing guides, device logs, execution log |

## License & Credits

The port's code and scripts are GPL-3.0, like Endless Sky. Endless Sky is by Michael Zahniser and its contributors;
its art and sounds keep their own licenses (Creative Commons and public domain, listed in its `copyright` file,
shipped as `endlesssky/licenses/LICENSE.endlesssky-assets.txt`). endless-mobile is by thewierdnut. Thanks to the
PortMaster team for the tooling.

---

<p align="center">
  Ported by <b>M.A. Vélez-Guerrero</b> (<a href="https://github.com/mandresve">@mandresve</a>) ·
  Endless Sky by Michael Zahniser and contributors · endless-mobile by thewierdnut
</p>
