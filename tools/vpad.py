#!/usr/bin/env python3
"""A virtual Xbox 360 controller (Linux uinput) for testing the game with a pad only, inside the preview container.

  vpad.py FIFO

Creates the controller, then reads commands from FIFO, one per line:

  press BUTTON [SECONDS]      press and release (default 0.1 s held)
  hold BUTTON SECONDS         same, explicit
  down BUTTON / up BUTTON     press / release only (to combine with a stick)
  axis AXIS VALUE [SECONDS]   move an axis (-1..1; triggers 0..1), then centre it after SECONDS (default 0.3;
                              0 leaves it there)
  quit

BUTTON: a b x y lb rb back start guide ls rs f1 f2 up down left right
AXIS:   lx ly rx ry lt rt  (ly/ry: -1 is up)

Used by tools/preview.sh (steps pad:..., stick:...). SDL sees it as "Xbox 360 Controller", which its built-in
mapping database knows, like PortMaster's mapping of a real handheld.
"""
import sys
import time

from evdev import AbsInfo, UInput, ecodes as e

BUTTONS = {
    "a": e.BTN_SOUTH, "b": e.BTN_EAST, "x": e.BTN_NORTH, "y": e.BTN_WEST,
    "lb": e.BTN_TL, "rb": e.BTN_TR, "back": e.BTN_SELECT, "start": e.BTN_START, "guide": e.BTN_MODE,
    "ls": e.BTN_THUMBL, "rs": e.BTN_THUMBR,
    # Like the TrimUI Brick's F1 / F2: keyboard keys on the pad's device (SDL raw buttons 11 and 12).
    "f1": e.KEY_F1, "f2": e.KEY_F2,
}
HAT = {"up": (e.ABS_HAT0Y, -1), "down": (e.ABS_HAT0Y, 1), "left": (e.ABS_HAT0X, -1), "right": (e.ABS_HAT0X, 1)}
STICK = AbsInfo(value=0, min=-32768, max=32767, fuzz=16, flat=128, resolution=0)
TRIGGER = AbsInfo(value=0, min=0, max=255, fuzz=0, flat=0, resolution=0)
HATINFO = AbsInfo(value=0, min=-1, max=1, fuzz=0, flat=0, resolution=0)
AXES = {"lx": (e.ABS_X, STICK), "ly": (e.ABS_Y, STICK), "rx": (e.ABS_RX, STICK), "ry": (e.ABS_RY, STICK),
        "lt": (e.ABS_Z, TRIGGER), "rt": (e.ABS_RZ, TRIGGER)}


def main() -> None:
    caps = {
        e.EV_KEY: list(BUTTONS.values()),
        e.EV_ABS: [(code, info) for code, info in AXES.values()]
        + [(e.ABS_HAT0X, HATINFO), (e.ABS_HAT0Y, HATINFO)],
    }
    pad = UInput(caps, name="Microsoft X-Box 360 pad", vendor=0x045E, product=0x028E, version=0x110,
                 bustype=e.BUS_USB)
    print("vpad ready", flush=True)

    def press(name: str, secs: float) -> None:
        if name in HAT:
            code, value = HAT[name]
            pad.write(e.EV_ABS, code, value); pad.syn()
            time.sleep(secs)
            pad.write(e.EV_ABS, code, 0); pad.syn()
        else:
            pad.write(e.EV_KEY, BUTTONS[name], 1); pad.syn()
            time.sleep(secs)
            pad.write(e.EV_KEY, BUTTONS[name], 0); pad.syn()

    def axis(name: str, value: float, secs: float) -> None:
        code, info = AXES[name]
        raw = int(value * (info.max if value >= 0 else -info.min))
        pad.write(e.EV_ABS, code, raw); pad.syn()
        if secs <= 0:
            return  # leave it there (centre it later with VALUE 0)
        time.sleep(secs)
        pad.write(e.EV_ABS, code, 0); pad.syn()

    while True:
        with open(sys.argv[1]) as fifo:
            for line in fifo:
                words = line.split()
                if not words:
                    continue
                if words[0] == "quit":
                    pad.close()
                    return
                if words[0] in ("down", "up"):
                    value = 1 if words[0] == "down" else 0
                    if words[1] in HAT:
                        code, v = HAT[words[1]]
                        pad.write(e.EV_ABS, code, v * value)
                    else:
                        pad.write(e.EV_KEY, BUTTONS[words[1]], value)
                    pad.syn()
                elif words[0] in ("press", "hold"):
                    press(words[1], float(words[2]) if len(words) > 2 else 0.1)
                elif words[0] == "axis":
                    axis(words[1], float(words[2]), float(words[3]) if len(words) > 3 else 0.3)
                print("done", line.strip(), flush=True)


if __name__ == "__main__":
    main()
