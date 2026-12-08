# Testing matrix — what to test, and what has been reported

PortMaster players use many devices, firmwares and screens, so this matrix is **platform-agnostic**: §1 is one list
of checks that applies to any device, and a platform only appears in §2 once someone reports on it. §3 shows which
kinds of hardware have been covered so far, without naming devices in advance. README.md → *Tested platforms* is the
public summary; `docs/TESTING.md` covers how reports are handled.

**Playability, not FPS.** FPS is hard to measure on handhelds and doesn't say whether the game is fun to play. The
checks ask how the game feels instead (§1, group D), with three ratings: **smooth** · **playable** (some slowdown,
nothing that gets in the way) · **too slow** (slow motion, stutter, or controls that lag).

Legend: ✅ works · ◐ partly tested (the note says what is left) · ⚠️ works with problems · ❌ fails · ⬜ not reported.
Mark only what actually ran, with the source (log, tester, date) in the notes. Update this file with every report
and every new beta.

## 1. Checks (any device)

| ID | Check | Passes when |
|---|---|---|
| **A** | **Install and start** | |
| A1 | Install the zip as downloaded (`autoinstall`, or `harbourmaster install <url>`) | *Endless Sky* shows up in Ports |
| A2 | First launch | "Extracting game data…", then the game starts; later launches skip it |
| A3 | Main menu | reached without errors; `log.txt` has the diagnostics (`sdl:`, `gl:`, `memory:`, `Added controller`) |
| A4 | Picture | fills the screen, not offset or stretched |
| **B** | **Screen and text** | |
| B1 | Text readable | menu, planet, shops, job board, map, conversations can be read without effort |
| B2 | Nothing cut off | every panel and button fits on the screen |
| **C** | **Controls (pad only, no keyboard or mouse)** | |
| C1 | Menus | D-Pad moves, A accepts, B goes back everywhere |
| C2 | Flight | D-Pad and left stick steer, L2 / R2 fire, R3 afterburner, L3 stops |
| C3 | Shortcuts | Select = map, Start = game menu, hold L1 = radial menu |
| C4 | Typing | on-screen keyboard for the pilot's name and quantities |
| C5 | Rebinding | Preferences → Controls changes a button with the pad |
| **D** | **Playability** (rate: smooth / playable / too slow) | |
| D1 | Normal flight | the ship reacts at once; the game runs at normal speed (it slows down when the device can't keep up) |
| D2 | Battle with several ships | still playable with many ships and projectiles on screen |
| D3 | Map, landing, jumping | no long freezes or stutter |
| D4 | First mission | from a new pilot to the reward, without getting stuck |
| **E** | **Stability and memory** | |
| E1 | 30 minutes of play | jumps, landings, shops, map: the game never closes by itself |
| E2 | Large battle | no crash or "out of memory" (`dmesg`) |
| **F** | **Sound** | music and effects play |
| **G** | **Quit and saves** | Start → Quit and Select + Start return to the firmware; the pilot is there after relaunching |
| **H** | **Game features** | |
| H1 | Hailing | radial menu → hail a ship and a planet; B closes |
| H2 | Boarding | B on a disabled ship; take cargo / capture |
| H3 | Conversations with choices | D-Pad and A choose; L1 / R1 page |
| H4 | *Fleet orders* | with an escort (buy a second ship), radial menu → Fleet, each order with a stick and A |
| H5 | Secondary weapons | R1 cycles them; the HUD shows the change |

## 2. Reports

One row per device + firmware + screen that someone has reported on. Add a row when a report arrives; the log goes
in `docs/logs/testers/`.

| Device | Firmware | Screen | Build | A | B | C | D | E | F | G | H | Source / notes |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| TrimUI Brick Pro (A133P, PowerVR GE8300, 1 GB) | NXRedux 2.5.1 | 1024×768 | beta 1, beta 2 | ✅ | ✅ ¹ | ✅ | ✅ | ✅ ² | ✅ | ✅ | ◐ ³ | owner, 2026-12-08; `docs/logs/brick-beta-checklist.txt` |
| Retroid Pocket 5 (Snapdragon 865, Adreno 650) | ROCKNIX (version ?) | 1920×1080 ? | ? | ◐ ⁴ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | tester, Discord thread, 2026-12-08: "works" |

1. Known: the conversation panel sits left of centre at 120 % and its name labels overlap the fields.
2. ~71 MB RAM free in flight; Phase 3 aims for 100 MB at the worst moment.
3. Not yet: H1 hailing, H2 boarding, H3 conversations with choices, H4 *Fleet orders*, H5 R1 weapon swap.
4. Starts. Still to ask: beta, firmware version, screen, and groups B–H (`docs/testing-discord.md` has a follow-up
   message for this).

## 3. Coverage

Which kinds of hardware have reported (from §2), so it's clear what kind of device is still missing. PortMaster
wants **640×480** and **several firmwares** before it accepts the port.

| Dimension | Values | Covered by | Still missing |
|---|---|---|---|
| Screen | 640×480 · 4:3 larger · 16:9 · 1:1 · 3:2 | 4:3 1024×768 (Brick Pro) ✅; 16:9 (RP5) ◐ | **640×480**, 1:1, 3:2 |
| GPU / driver | PowerVR · Mali (Libmali) · Mali (Panfrost) · Adreno | PowerVR ✅; Adreno ◐ | Mali, both drivers |
| RAM | 1 GB · 2 GB+ | 1 GB ✅ | 2 GB+ (in full), 1 GB with Mali |
| Display stack | fbdev / KMS · Wayland (sway) | fbdev / KMS ✅; Wayland ◐ | Wayland in full (window resized after start) |
| Firmware | one per family | NXRedux ✅; ROCKNIX ◐ | ArkOS / dArkOS, AmberELEC, muOS, Knulli, other TrimUI firmwares |
| Controller labels | Nintendo (A right) · Xbox (A bottom) | Nintendo ✅ | Xbox labels; digital L2 / R2 |

## 4. Screen sizes in the headless preview (Mac)

Checked before testers report, with `tools/preview.sh -s WxH`, pad only (`tools/vpad.py`). UI zoom in brackets.
Device results count too (1024×768 = the Brick Pro).

| Panel | 640×480 (80 %) | 720×720 (90 %) | 1024×768 (120 %) | 1280×720 (120 %) | 1920×1080 | 480×320 |
|---|---|---|---|---|---|---|
| Main menu | ✅ | ✅ | ✅ device | ✅ | ⬜ | ⬜ |
| Planet | ⚠️ ⁵ | ✅ | ✅ device | ✅ | ⬜ | ⬜ |
| Job Board | ✅ | ✅ | ✅ device | ✅ | ⬜ | ⬜ |
| Outfitter | ✅ | ✅ | ✅ device | ✅ | ⬜ | ⬜ |
| Shipyard, Trading, Bank, Hire Crew, Spaceport | ⬜ | ⬜ | ✅ device | ⬜ | ⬜ | ⬜ |
| Map | ⬜ | ⬜ | ✅ device | ⬜ | ⬜ | ⬜ |
| Player info | ⬜ | ⬜ | ✅ device | ⬜ | ⬜ | ⬜ |
| Conversation | ⬜ | ⬜ | ⚠️ device ¹ | ⬜ | ⬜ | ⬜ |
| Preferences (Controls) | ⬜ | ⬜ | ✅ device | ⬜ | ⬜ | ⬜ |
| On-screen keyboard | ⬜ | ⬜ | ✅ device | ⬜ | ⬜ | ⬜ |
| Flight HUD | ⬜ | ⬜ | ✅ device | ⬜ | ⬜ | ⬜ |

5. The HUD's "no target" label shows under the planet's Bank button.

Also open: a window that changes size after start (sway), and 16:9 / 1:1 against real SDL2 rather than the Mac's
`sdl2-compat` (PLAN.md Phase 5).
