<!-- DRAFT for the PortMaster package (Phase 7). Every claim must be true on a device before the PR; the items
     marked (to verify) are not yet. -->
## Notes

Endless Sky is a free, open-source space exploration, trading and combat game by Michael Zahniser and contributors
(https://github.com/endless-sky/endless-sky). This port is built from endless-mobile by thewierdnut
(https://github.com/thewierdnut/endless-mobile), which adds gamepad play, UI zoom for small screens and
ETC2-compressed textures. Packaged for PortMaster by mandresve (https://github.com/mandresve/EndlessSky-ARM-Port).
Thanks to the PortMaster team and testers.

Ready to run: all game data is included. The game needs OpenGL ES 3.0. It adapts its interface to the screen size
(4:3, 16:9 and 1:1); on 640×480 the text is small.

Endless Sky was written for desktops: on devices with 1 GB of RAM it uses reduced graphics (to verify).

## Controls

Needs a controller with D-Pad, A/B/X/Y, L1/R1, L2/R2, Start/Select and two analog sticks.

| Button | In flight | In menus and panels |
|--|--|--|
| D-Pad | Thrust (up), reverse (down), turn (left / right) | Move the selection |
| Left stick | Steer and thrust | Move the selection |
| A | Land on a planet or station (press again for another one) | Press the selected button |
| B | Board the selected ship (disabled ships only) | Back / close (on the planet: back to its description) |
| X | Scan the selected ship | — |
| Y | Hyperspace jump (to the system picked on the map) | Ship info: rename the ship |
| L2 / R2 | Fire primary / secondary weapons | — |
| L1 (hold) | Radial menu (push a stick to an icon, let go of L1): fighters, hail, cloak, fast-forward, player info, turret tracking, nearest asteroid, message log, help, pause, *Fleet orders* | Landed: player info. Conversations: page up |
| R1 | Select the next secondary weapon | Conversations: page down |
| Right stick ← / → | Select the next ship / the nearest hostile ship | Map: switch between side panel, map and buttons |
| Right stick ↑ / ↓ | — | Scroll text and lists |
| L3 / R3 | Stop the ship / afterburner (hold) | — |
| Select | Star map | — |
| Start | Game menu (save, preferences, quit to the main menu) | — |
| Select + Start | Quit the game | Quit the game |

**Typing** (pilot name, ship names, quantities): when the game asks for text, an on-screen keyboard opens at the
bottom of the screen. Move with the D-Pad or the stick and press A on a key, or use **B** delete, **Y** space,
**X** shift and **Start** accept. **Select** cancels a dialog. Press A on a text field to open the keyboard
again.

**Changing the buttons:** Settings → Controls lists the pad's buttons. Press A on an action, then the new button
(A again keeps the old one, Start unbinds it). A and Start can't be rebound. To go back to the port's defaults,
delete `conf/keys.txt` in the port's folder.

**On the map** (Select): the left stick moves over the systems, A picks the destination, Y (in flight) jumps.

**Fleet orders:** in the L1 radial menu pick *Fleet orders*; a second menu opens: aim at an order with a stick and
press A (B closes it). Orders go to all your escorts.

**Dialogs and help:** A presses the highlighted button, B closes. The help texts name the pad's buttons
("L1 menu: …" for the radial menu).

**Getting started:** you begin landed on New Boston. A pilot's first steps: *Job Board* for missions (A on
"Accept"), *Trading* to buy cargo cheap and sell it elsewhere, *Shipyard* and *Outfitter* to upgrade, *Depart* to
take off. In flight, Select opens the map to pick a destination, Y jumps there, A lands. Missions show their
destination on the map; the game's [player's manual](https://github.com/endless-sky/endless-sky/wiki/PlayersManual)
explains the rest.

## Saves

Saved games, preferences and key bindings are in `ports/endlesssky/conf/`. The log is `ports/endlesssky/log.txt`;
game warnings are in `ports/endlesssky/conf/errors.txt`.

## Compatibility

Developed on a TrimUI Brick Pro (NXRedux, 1024×768); not yet playable there. The up-to-date list of tested devices and firmwares is in
the port's repository: https://github.com/mandresve/EndlessSky-ARM-Port#tested-platforms

## Compile

Built natively for AArch64 in Docker (Ubuntu 20.04, g++-10) from endless-mobile release 64 plus the port's patches:

```
git clone https://github.com/mandresve/EndlessSky-ARM-Port && cd EndlessSky-ARM-Port
make image && make src && make build
```

It uses the firmware's SDL2 (2.0.20 or newer), libGLESv2, libstdc++ and glibc (2.29 or newer); OpenAL Soft and the
image, sound and archive libraries are linked statically. See docs/BUILD.md in the repository.
