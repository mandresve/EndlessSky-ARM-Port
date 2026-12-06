# EndlessSky-ARM-Port

Port of [Endless Sky](https://github.com/endless-sky/endless-sky) to ARM64 handhelds through
[PortMaster](https://portmaster.games/), targeting the TrimUI Brick / Brick Pro first (Allwinner A133P,
PowerVR GE8300, 1 GB RAM, 1024×768) and every device PortMaster supports.

Based on [endless-mobile](https://github.com/thewierdnut/endless-mobile) by thewierdnut, which adds gamepad
support, UI zoom for small screens and ETC2-compressed textures.

**Status:** planning. See [PLAN.md](PLAN.md) (in Spanish).

## Layout

| Path | Contents |
|---|---|
| `PLAN.md` | The plan: verified facts, phases, risks, open decisions |
| `UPSTREAM` | The exact endless-mobile commit the port is built from |
| `probe/` | Read-only platform probe run on the device over SSH (Phase 0) |
| `tools/` | Helper scripts |

The game sources and build outputs are kept outside this repository (`~/dev/endlesssky-port/`); the port's
changes to the game live here as patches.

## License

GPL-3.0, like Endless Sky. Game assets keep their own licenses (Endless Sky's `copyright` file).
