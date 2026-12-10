# Testing matrix — what to test, and what has been reported

Legend: ✅ yes · ◐ partly answered · ⚠️ with problems · ❌ no · ⬜ not reported.

## Submission Requirements

### CFW Tests
Ensure your game has been tested on all major CFWs:

- [x] AmberELEC
- [x] dArkOS
- [x] muOS
- [x] Knulli
- ROCKNIX
-> [x] Libmali
-> [x] Panfrost
-> [x] Adreno (Optional)
- [x] NXRedux (TrimUI Brick Pro)

### Resolution Tests
Test all major resolutions:
- [ ] 480x320 (Optional)
- [x] 640x480
- [x] 720x720 (Optional)
- [x] Higher resolutions (e.g., 1280x720)
- [x] 1024x768 (TrimUI Brick Pro)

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

## 2. Reports

| Device | Firmware | Screen | Build | 1 Starts | 2 Read | 3 Controls | 4 Plays | 5 Stays up | 6 Sound, saves | Extras | Source |
|---|---|---|---|---|---|---|---|---|---|---|---|
| TrimUI Brick Pro (A133P, PowerVR GE8300, 1 GB) | NXRedux 2.5.1 | 1024×768 | beta 1, beta 2, 0.11.4 | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ◐ | owner, 2026-12-10; `docs/logs/brick-beta-checklist.txt`, `docs/logs/brick-2026-12-10-release.txt` |
| Retroid Pocket 5 (Snapdragon 865, Adreno 650) | ROCKNIX (version ?) | 1920×1080 ? | beta 2 | ✅ | ✅ | ✅ | ✅ | ✅ | ◐ | ⬜ | tester, 2026-12-08; `docs/logs/testers/2026-12-08-rp5-rocknix.txt` |
| Anbernic RG353V (RK3566, Mali-G52) | dArkOS | 640×480 | beta 2 ? | ✅ | ◐ | ◐ | ◐ | ◐ | ⚠️ | ⬜ | tester, 2026-12-10; `docs/logs/testers/2026-12-10-ganimoth-multi-cfw.txt` |
| Anbernic RG351V (RK3326, Mali-G31, 1 GB) | AmberELEC | 640×480 | beta 2 ? | ✅ | ◐ | ◐ | ◐ | ◐ | ◐ | ⬜ | tester, 2026-12-10; `docs/logs/testers/2026-12-10-ganimoth-multi-cfw.txt` |
| Anbernic RGSP (H700, Mali-G31) | muOS | ? | beta 2 ? | ✅ | ◐ | ◐ | ◐ | ◐ | ◐ | ⬜ | tester, 2026-12-10; `docs/logs/testers/2026-12-10-ganimoth-multi-cfw.txt` |
| Anbernic RG CubeXX (H700, Mali-G31) | Knulli | 720×720 | beta 2 ? | ✅ | ◐ | ◐ | ◐ | ◐ | ◐ | ⬜ | tester, 2026-12-10; `docs/logs/testers/2026-12-10-ganimoth-multi-cfw.txt` |
| Powkiddy X55 (RK3566, Mali-G52) | ROCKNIX Libmali, Panfrost | 1280×720 | beta 2 ? | ✅ | ◐ | ◐ | ◐ | ◐ | ◐ | ⬜ | tester, 2026-12-10; `docs/logs/testers/2026-12-10-ganimoth-multi-cfw.txt` |

## 3. Screen sizes

| Panel | 480×320 | 640×480 (80 %) | 720×720 (90 %) | 1024×768 (120 %) | 1280×720 (120 %) | 1920×1080 |
|---|---|---|---|---|---|---|
| Main menu | ⬜ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Planet | ⬜ | ⚠️ | ✅ | ✅ | ✅ | ✅ |
| Job Board | ⬜ | ✅ | ✅ | ✅ | ✅ | ⬜ |
| Outfitter | ⬜ | ✅ | ✅ | ✅ | ✅ | ⬜ |
| Shipyard, Trading, Bank, Hire Crew, Spaceport | ⬜ | ⬜ | ⬜ | ✅ | ⬜ | ⬜ |
| Map | ⬜ | ⬜ | ⬜ | ✅ | ⬜ | ✅ |
| Player info | ⬜ | ⬜ | ⬜ | ✅ | ⬜ | ⬜ |
| Conversation | ⬜ | ⬜ | ⬜ | ⚠️ | ⬜ | ⬜ |
| Preferences (Controls) | ⬜ | ⬜ | ⬜ | ✅ | ⬜ | ⬜ |
| On-screen keyboard | ⬜ | ⬜ | ⬜ | ✅ | ⬜ | ⬜ |
| Flight HUD | ⬜ | ⬜ | ⬜ | ✅ | ⬜ | ✅ |
