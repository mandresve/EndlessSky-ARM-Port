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

| Button | In flight | In menus |
|--|--|--|
| Left stick / D-Pad | Turn, thrust, reverse | Move the selection |
| A | Land / interact | Accept |
| B | Afterburner | Back |
| X | Hyperspace jump | |
| Y | Radial menu (scan, hail, board, fleet orders…) | |
| R2 / L2 | Primary / secondary weapons | |
| R1 / L1 | Next target / select secondary weapon | Next / previous tab |
| Select | Star map | |
| Start | Main menu / pause | |
| Start + Select | Exit | Exit |

Everything can be played with the D-Pad and buttons. Buttons can be remapped in-game (to verify).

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
