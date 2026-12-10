## Notes

Endless Sky is a free, open-source space exploration, trading and combat game by Michael Zahniser and contributors
(https://github.com/endless-sky/endless-sky). This port is built from endless-mobile by thewierdnut
(https://github.com/thewierdnut/endless-mobile), which adds gamepad play, a UI zoom for small screens and
ETC2-compressed textures. Packaged for PortMaster by mandresve (https://github.com/mandresve/EndlessSky-ARM-Port),
who adapted it to handhelds: every screen works with the controller alone, with an on-screen keyboard, a larger
interface for 4:3 screens and help texts that name the controller's buttons. Thanks to the PortMaster team and
the testers.

Ready to run: all game data is included and is extracted on the first start (a few minutes, about 400 MB of free
space). Needs OpenGL ES 3.0 and a controller with two analog sticks.

Developed on a TrimUI Brick Pro (1024×768, 1 GB of RAM) and tested by the PortMaster community on dArkOS,
AmberELEC, muOS, Knulli and ROCKNIX, at screen sizes from 640×480 to 1920×1080; see "Compatibility" below.

## Controls

| Button | In flight | In menus and panels |
|--|--|--|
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
with the D-Pad or the stick and press A on a key, or use B delete, Y space, X shift and Start accept. L1 hides the
keyboard, to see and use what it covers (a dialog's buttons), and shows it again; A on a text field also brings it
back.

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

## Saves and logs

Saved games, preferences and key bindings are in `ports/endlesssky/conf/`. The log is `ports/endlesssky/log.txt`
and game warnings are in `ports/endlesssky/conf/errors.txt`; please attach both when reporting a problem.

## Compatibility

The port uses the firmware's own SDL2 and OpenGL ES driver and adapts its interface to the screen size, so it
should run on any AArch64 device with OpenGL ES 3.0 and two analog sticks. Endless Sky was written for desktops:
on devices with 1 GB of RAM it leaves little memory free. The list of devices and firmwares it has actually been
tested on is in the port's repository: https://github.com/mandresve/EndlessSky-ARM-Port#tested-platforms

## Compile

Built natively for AArch64 in Docker (Ubuntu 20.04, g++-10) from endless-mobile release 64 plus the port's patches:

```
git clone https://github.com/mandresve/EndlessSky-ARM-Port && cd EndlessSky-ARM-Port
make image && make src && make build && make stage && make port
```

It uses the firmware's SDL2 (2.0.20 or newer), libGLESv2, libstdc++ and glibc (2.29 or newer); OpenAL Soft and the
image, sound and archive libraries are linked statically (licenses in `endlesssky/licenses/`). See docs/BUILD.md in
the repository.
