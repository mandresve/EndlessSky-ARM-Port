# Testing and supporting other devices

The port is developed on one device (TrimUI Brick Pro), but PortMaster players use many: other SoCs and GPUs,
other firmwares (CFWs), 4:3, 16:9, 1:1 and 3:2 screens, and controllers whose buttons are laid out and mapped
differently, and each breaks something the developer's device never shows (0rbe: not fullscreen on a 16:9
ROCKNIX device; a re-zipped archive that didn't autoinstall). This document covers how the port prepares for that
and how tester reports are handled. What is still left to test: [`TEST-MATRIX.md`](TEST-MATRIX.md).

## 1. What varies, and what the port must do about it

| Dimension | Range in PortMaster | What the port does | How we check it |
|---|---|---|---|
| CPU | AArch64 only: A53 (rk3326, h700, A133P), A55 (rk3566), Kryo (Snapdragon) | one `endlesssky.aarch64`, `-march=armv8-a` | `port.json` `arch: ["aarch64"]` |
| GPU / driver | Mali-G31/G52 (Libmali or Panfrost), PowerVR GE8300, Adreno (Freedreno, Wayland) | GLES 3.0 context, ETC2 textures (mandatory in GLES 3.0), no vendor extensions | the startup diagnostics (§2): `GL_RENDERER`, `GL_MAX_TEXTURE_SIZE` |
| RAM | 1 GB (most) to 8 GB+ | memory budget measured on 1 GB (Phase 3); low-memory defaults | `MemTotal`/`MemAvailable` in the diagnostics; OOM lines in `dmesg` |
| Firmware libraries | glibc and SDL2 versions differ per CFW (the Brick: glibc 2.33, SDL2 2.30.8) | needs glibc ≥ 2.29, GLIBCXX ≥ 3.4.26, SDL2 ≥ 2.0.20; everything else static | `make check-bin`; `ldd` on the tester's device if it fails to start |
| Display stack | fbdev/KMS (most), sway/Wayland (ROCKNIX) | `SDL_WINDOW_FULLSCREEN_DESKTOP`, follow window-size events, `pm_platform_helper` | the diagnostics: window and drawable size, after any resize |
| Screen shape | 640×480 and 1024×768 (4:3), 720×720 (1:1), 1280×720 / 1920×1080 (16:9), 480×320 / 960×640 (3:2) | the game draws at the real resolution; UI zoom chosen from the screen size (Phase 5) | screenshots of the main panels at each size (Phase 5), then on devices |
| Controller | built-in pads reported as Xbox 360 or vendor pads; Nintendo (A right) or Xbox (A bottom) labels; 0, 1 or 2 sticks; analog or digital L2/R2; no Guide button on some | SDL GameController API with PortMaster's mapping; **minimum: the Brick Pro's pad — D-Pad, A/B/X/Y, L1/R1, L2/R2, Start/Select and two analog sticks** (devices with fewer controls are not supported); L3/R3, F1/F2 and Guide only as extras; every game action can be rebound in Preferences → Controls; extra buttons a firmware's mapping leaves out come from `port/controller extras.txt` (by GUID and raw button count) | the diagnostics: pad name, GUID, raw button count and mapping |
| Packaging | autoinstall zip, manual extraction, exFAT/FAT32/ext4 SD cards | no symlinks; script and folder at the zip root; data as a split `.tar.gz` extracted on the first launch | `make port` checks (Phase 7) |

Rules that follow from this:

- **Never branch on the device or the CFW** (`CFW_NAME`, `DEVICE_NAME`, `ANALOG_STICKS`): they are unreliable (the
  Brick Pro reports `ANALOG_STICKS=0`) and PortMaster rejects it. Detect capabilities at run time instead (screen
  size, GL limits, RAM, what the pad reports).
- **The SDL mapping decides what "A" is.** On the Brick SDL's `a` is the right button (Nintendo labels); on Xbox-style
  pads it's the bottom one. The port follows SDL (accept = `a`, back = `b`), as other PortMaster ports do. A wrong
  mapping for a device is fixed in PortMaster's `gamecontrollerdb.txt` (report it to PortMaster); meanwhile the game
  actions can be rebound in Preferences → Controls (menu navigation stays on SDL's `a` / `b`). The only
  device knowledge the port carries is data: `port/controller extras.txt`, for buttons a mapping leaves out.
- **A fix for one device must not change another.** Every fix is re-checked on the Brick Pro (4:3, 1 GB) before it
  ships.

## 2. Diagnostics the port prints (so a tester's log is enough)

A tester's `log.txt` answers "what device, screen, GPU, pad and memory" without asking. At start the game prints
(values shown are the Brick Pro's):

```
| I | Logger session beginning. Game version: 0.11.4.0. Detected operating system version: Linux <kernel>.
INFO: Added controller <name>, GUID <guid>, <n> raw buttons, mapping: <SDL mapping string>
| I | sdl: linked 2.30.8, video driver <name>; display 1024x768 @ 60 Hz; window 1024x768; drawable 1024x768; UI zoom 120%
gl: <GL_VENDOR> | <GL_RENDERER> | OpenGL ES 3.2 …; max texture 8192
memory: RAM total <MB> MB, available <MB> MB
```

`INFO: Controller extras for <guid>: …` means `port/controller extras.txt` added buttons to the mapping. Not yet
logged: peak memory and every controller event (`ES_DEBUG_INPUT=1`, PLAN.md §4.0); until then, ask which physical
button did what.

## 3. Handling a report

1. **Record it as received**: save the tester's log to `docs/logs/testers/<date>-<device>-<cfw>.txt` (no personal
   data: no names other than the public handle they chose, no IPs) and add or update its row in README.md →
   *Tested platforms* (result ✅ works / ⚠️ works with problems / ❌ fails, with the problem in a few words), and add or update its row in
   [`TEST-MATRIX.md`](TEST-MATRIX.md) §2 (its six questions; a platform only gets a row once someone reports on it).
   A bare "works" covers only A (it starts): ask for the rest with the follow-up in `docs/testing-discord.md`.
2. **Classify it** with the table below; reproduce what can be reproduced on the Mac (screen sizes) or the Brick.
3. **Fix it generally** (a capability check, a layout rule), as a small commit on `portmaster` or in `port/`.
4. **Re-check on the Brick Pro**, then publish a new test build and ask the tester to retest. Keep the row as
   "retest pending" until they confirm. Never mark untested combinations as working.

| Symptom | Usual cause | What to ask / do |
|---|---|---|
| Doesn't start, log mentions a `.so` or `GLIBC_`/`GLIBCXX_` | firmware libraries older than the binary needs | their CFW version; `ldd endlesssky.aarch64` output; consider a lower baseline |
| Starts, then quits during loading; `dmesg` shows "Out of memory" | not enough RAM | RAM size; the `memory:` line; tune Phase 3 defaults |
| Black screen, sound plays | GL context / driver (Panfrost vs Libmali) or shader rejected | the `gl:` line and `errors.txt`; try the other driver if the CFW offers it |
| Picture not fullscreen, offset or stretched | window size changed after start (sway), or viewport assumptions | the `sdl:` line (display / window / drawable), a photo; check resize handling |
| UI cut off or text unreadable | screen shape / size vs UI zoom | resolution, a photo; adjust the zoom rule (Phase 5) |
| Buttons do the wrong thing, A/B swapped | that device's SDL mapping | the `Added controller` line; in-game remap; report the mapping to PortMaster |
| Controller not detected | no mapping for that pad in PortMaster's database | the GUID in the log; `SDL_GAMECONTROLLERCONFIG` from the CFW |
| Exit hotkey doesn't work | gptokeyb2 hotkey on that CFW | which buttons they pressed; PortMaster's hotkey for the device |
| No sound | OpenAL backend vs the CFW's audio (ALSA, PulseAudio, PipeWire) | `errors.txt` |
| Slow motion, stutter or lagging controls | GPU/CPU or the firmware's CPU frequency cap | in which scene (flight, battle, map); their rating (smooth / playable / too slow, TEST-MATRIX.md question 4); `scaling_max_freq` if they can read it |
| "Extraction failed" on the first launch | not enough free space, or a part missing / damaged | free space (about 400 MB); reinstall from the original zip |
| Didn't install from `autoinstall` | the zip was re-compressed or has an extra folder | ask them to use the zip as downloaded |

## 4. Checking screen shapes without the device

Endless Sky draws at the real resolution, so most layout problems show on any computer. Before asking testers,
the main panels (main menu, shop, outfitter, map, missions, player info, conversation, preferences) are checked at
640×480, 1024×768, 1280×720, 720×720, 480×320 and 1920×1080 (Phase 5), and the screenshots are kept in
`docs/shots/`. 0rbe's lesson: check 16:9 and 1:1 against real SDL2, and check a window that changes size after
start, as sway does.

## 5. Report template for testers

For the [Discord testing thread](https://discord.com/channels/1122861252088172575/1579960924767523017):

```
Device:            (e.g. Anbernic RG35XX H)
Firmware + version: (e.g. muOS 2508.1)
Screen:            (e.g. 640x480)
Result:            works / works with problems / doesn't start
What happened:     (a photo of the screen helps)
Controls:          did A accept and B go back? anything not working?
Playability:       smooth / playable / too slow (flight, a battle, the map)
Files:             ports/endlesssky/log.txt and ports/endlesssky/conf/errors.txt
```

## 6. Screenshots on the device

PortMaster wants screenshots captured on a real device. On `SIGUSR1` the game saves its next frame as a BMP in
`conf/`:

```sh
ssh root@<ip> 'kill -USR1 $(pidof endlesssky.aarch64)'      # while the owner plays the scene
# → ports/endlesssky/conf/screenshot-<n>.bmp (and "Saved …" in log.txt)
```

Copy the BMP to the Mac, then scale and compress it: `sips -s format png -z 480 640 shot.bmp --out port/screenshot.png`
and `pngquant` until it is under 100 KB (or Pillow: `resize((640, 480), LANCZOS)`, `quantize(256)`,
`save(optimize=True)`). Delete the BMPs from the device afterwards.
