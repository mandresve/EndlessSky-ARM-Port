# Testing matrix — what to test, and what has been reported

PortMaster players use many devices, firmwares and screens, so testing is **platform-agnostic**: §1 is the same
six questions for any device, and a platform only gets a row in §2 once someone reports on it. The list below is
what PortMaster needs before it accepts the port. README.md → *Tested platforms* is the public summary;
`docs/TESTING.md` covers how reports are handled.

Legend: ✅ yes · ◐ partly answered · ⚠️ with problems · ❌ no · ⬜ not reported.

## What the PortMaster PR needs

PortMaster's PR template asks for this list; it decides whether the port is accepted. A box is ticked when someone
has played on it (questions 1–6 below) and it is playable. Filled from §2.

**CFW tests**

- [ ] AmberELEC
- [ ] dArkOS
- [ ] muOS
- ROCKNIX
  - [ ] Libmali
  - [ ] Panfrost
  - [ ] Adreno (optional) — Retroid Pocket 5, beta 2: starts; questions 2–6 not answered yet
- [ ] Knulli

**Resolutions**

- [ ] 480×320 (optional)
- [ ] 640×480
- [ ] 720×720 (RGB30) (optional)
- [x] Higher resolutions (e.g. 1280) — 1024×768, TrimUI Brick Pro (NXRedux, not in the list above)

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
| TrimUI Brick Pro (A133P, PowerVR GE8300, 1 GB) | NXRedux 2.5.1 | 1024×768 | beta 1, beta 2 | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ◐ | owner, 2026-12-08; `docs/logs/brick-beta-checklist.txt` |
| Retroid Pocket 5 (Snapdragon 865, Adreno 650) | ROCKNIX (version ?) | 1920×1080 ? | beta 2 | ◐ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | tester, Discord thread, 2026-12-08: "works" |

## 3. Screen sizes in the headless preview (Mac)

Checked before testers report, with `tools/preview.sh -s WxH`, pad only (`tools/vpad.py`). UI zoom in brackets.
Device results count too (1024×768 = the Brick Pro).

| Panel | 640×480 (80 %) | 720×720 (90 %) | 1024×768 (120 %) | 1280×720 (120 %) | 1920×1080 | 480×320 |
|---|---|---|---|---|---|---|
| Main menu | ✅ | ✅ | ✅ device | ✅ | ⬜ | ⬜ |
| Planet | ⚠️ ¹ | ✅ | ✅ device | ✅ | ⬜ | ⬜ |
| Job Board | ✅ | ✅ | ✅ device | ✅ | ⬜ | ⬜ |
| Outfitter | ✅ | ✅ | ✅ device | ✅ | ⬜ | ⬜ |
| Shipyard, Trading, Bank, Hire Crew, Spaceport | ⬜ | ⬜ | ✅ device | ⬜ | ⬜ | ⬜ |
| Map | ⬜ | ⬜ | ✅ device | ⬜ | ⬜ | ⬜ |
| Player info | ⬜ | ⬜ | ✅ device | ⬜ | ⬜ | ⬜ |
| Conversation | ⬜ | ⬜ | ⚠️ device ² | ⬜ | ⬜ | ⬜ |
| Preferences (Controls) | ⬜ | ⬜ | ✅ device | ⬜ | ⬜ | ⬜ |
| On-screen keyboard | ⬜ | ⬜ | ✅ device | ⬜ | ⬜ | ⬜ |
| Flight HUD | ⬜ | ⬜ | ✅ device | ⬜ | ⬜ | ⬜ |

1. The HUD's "no target" label shows under the planet's Bank button.
2. The panel sits left of centre and its name labels overlap the fields.

Also open: a window that changes size after start (sway), and 16:9 / 1:1 against real SDL2 rather than the Mac's
`sdl2-compat` (PLAN.md Phase 5).
