# Testing matrix — what to test, and what has been reported

PortMaster players use many devices, firmwares and screens, so testing is **platform-agnostic**: §1 is the same
six questions for any device, and a platform only gets a row in §2 once someone reports on it. §3 shows which kinds
of hardware are still missing. README.md → *Tested platforms* is the public summary; `docs/TESTING.md` covers how
reports are handled.

Legend: ✅ yes · ◐ partly answered · ⚠️ with problems · ❌ no · ⬜ not reported.

## 1. What to test (any device)

**Thanks for testing!** 🌠 Play for about 15 minutes and answer what you can in the
[Discord testing thread](https://discord.com/channels/1122861252088172575/1579960924767523017). Any answer helps,
even "it doesn't start". Problems are just as useful as successes.

| # | Question | Look at |
|---|---|---|
| 1 | **Does it start?** | installs from the zip, the first launch extracts the data, the main menu fills the screen |
| 2 | **Can you read it?** | text readable, nothing cut off (planet, shops, map, job board) |
| 3 | **Do the controls respond?** | A / B in menus, flying with the D-Pad and the stick, L2 / R2 fire, hold L1 for the radial menu |
| 4 | **How does it play?** | **smooth**, **playable** (a bit slow sometimes) or **too slow** (slow motion, stutter), in flight and in a battle |
| 5 | **Does it stay up?** | it never closes by itself |
| 6 | **Sound and saves?** | sound plays; the pilot is still there after quitting and relaunching |

Extras, if they play longer: hailing, boarding, conversations with choices, *Fleet orders* (needs an escort: buy a
second ship), R1 to change secondary weapon.

**How to report** (copy, fill in, paste in the thread):

```
Device / firmware + version / screen:  (e.g. RG35XX H / muOS 2508.1 / 640x480)
Beta:                                  (e.g. beta 2)
1-6:                                   (short answers; for 4: smooth / playable / too slow)
Problems:                              (what you did, what happened; a photo of the screen helps)
```

Please attach **`ports/endlesssky/log.txt`** and, if it exists, **`ports/endlesssky/conf/errors.txt`**: they list
your screen, GPU, memory and controller, so we can usually tell what happened from them alone.

No FPS: it is hard to measure on a handheld and doesn't say whether the game plays well. Question 4 asks how it
feels instead.

## 2. Reports

One row per device + firmware + screen. Add it when a report arrives; the log goes in `docs/logs/testers/`.

| Device | Firmware | Screen | Build | 1 Starts | 2 Read | 3 Controls | 4 Plays | 5 Stays up | 6 Sound, saves | Extras | Source / notes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| TrimUI Brick Pro (A133P, PowerVR GE8300, 1 GB) | NXRedux 2.5.1 | 1024×768 | beta 1, beta 2 | ✅ | ✅ ¹ | ✅ | ✅ | ✅ ² | ✅ | ◐ ³ | owner, 2026-12-08; `docs/logs/brick-beta-checklist.txt` |
| Retroid Pocket 5 (Snapdragon 865, Adreno 650) | ROCKNIX (version ?) | 1920×1080 ? | beta 2 | ◐ ⁴ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | tester, Discord thread, 2026-12-08: "works" |

1. Known: the conversation panel sits left of centre at 120 % and its name labels overlap the fields.
2. ~71 MB RAM free in flight; Phase 3 aims for 100 MB at the worst moment.
3. Not yet: hailing, boarding, conversations with choices, *Fleet orders*, R1 weapon swap.
4. Starts, so the first-launch extraction of beta 2 worked. Still to ask: firmware version, screen, whether the
   picture fills the screen, and questions 2–6 (follow-up message in
   `docs/testing-discord.md`).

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
