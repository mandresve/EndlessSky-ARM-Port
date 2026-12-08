# Testing matrix — what has been checked and what is still open

The current state of testing for the **latest beta (beta 2, 2026-12-08)**. Update it with every result (ours or a
tester's) and with every new beta. README.md → *Tested platforms* is the public list of devices that ran;
`docs/TESTING.md` covers how reports are handled; this file tracks **what is still left to test**.

Beta 2 has the same game as beta 1 (binary md5 b7302ef6…); only the packaging changed (game data in
`gamedata.tar.gz.00/.01`, extracted on the first launch). Results from beta 1 still count for the game. Anything
about installing or the first launch must be checked again on beta 2.

Legend: ✅ works · ⚠️ works with problems · ❌ fails · ⬜ not tested · — does not apply.
Mark a cell only with what actually ran; put the source (log file, tester, date) in the notes.

## 1. Platforms

One row per device class and firmware. Columns follow a tester's first session.

| Platform | Install (autoinstall) | First-launch extraction | Starts (libs, GL) | Fullscreen | Text readable, nothing cut off | Pad (A/B, sticks, L2/R2) | Audio | Memory (no OOM) | Quit + save kept | FPS |
|---|---|---|---|---|---|---|---|---|---|---|
| TrimUI Brick Pro, NXRedux 2.5.1, 1024×768 | ⚠️ ¹ | ✅ ² | ✅ | ✅ | ⚠️ ³ | ✅ | ✅ | ⚠️ ⁴ | ✅ ⁵ | ⬜ |
| TrimUI Brick / Brick Pro, other firmwares (stock, Knulli, muOS, NextUI) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |
| rk3326, 640×480, 1 GB (R36S, RG351; ArkOS, dArkOS, AmberELEC) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |
| h700, 640×480 (RG35XX family; muOS, Knulli) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |
| rk3566, ROCKNIX Panfrost (RG353, RGB30) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |
| rk3566, ROCKNIX Libmali | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |
| 720×720 (RGB30 and others) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |
| Snapdragon, 16:9, ROCKNIX / Wayland (Retroid Pocket 5, Odin) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |

1. Autoinstall worked with a pre-beta zip (patches up to 0030, owner's run). The beta 2 zip was copied by hand as
   an update over beta 1, not through `autoinstall`. Still to do: beta 2 through `autoinstall`, and
   `harbourmaster install <url>`.
2. Beta 2 as an update over beta 1, launched by the owner: extracted and started (2026-12-08). Not yet done: a fresh
   install with no `conf/`, and the "not enough free space" error message.
3. The conversation panel sits left of centre at 120 % and its name labels overlap the fields.
4. One reading in flight: `MemAvailable` 71 MB (the beta's limit is 50 MB; Phase 3's target is 100 MB). Not
   measured yet: the map, large battles, a 30-minute session.
5. Beta 1 game. The pilot was kept after relaunching. Select + Start quits.

PortMaster wants at least **640×480** and **several firmwares** before it accepts the PR, so the rk3326 and h700
rows come first.

## 2. Game features on the Brick Pro, pad only

What a player meets in a normal game, checked with the controller alone (no keyboard or mouse).

| Feature | Status | How to test / notes |
|---|---|---|
| New pilot: pre-filled name, on-screen keyboard | ✅ | beta checklist |
| Planet screen and its sub-panels (Trading, Outfitter, Shipyard, Bank, Hire Crew, Spaceport) at 120 % | ✅ | beta checklist |
| Job Board: pick and accept a mission | ✅ | beta checklist |
| Flight: D-Pad, left stick, L2/R2 fire, R3 afterburner, L3 stop | ✅ | beta checklist |
| Map: pick a system, jump (Y), land (A) | ✅ | beta checklist |
| L1 radial menu: help, pause, fast-forward | ✅ | beta checklist |
| Start (game menu), Select (map), B = back everywhere | ✅ | beta checklist |
| Preferences → Controls: rebind with the pad, F1/F2 | ✅ | beta checklist; F2 since patch 0031 |
| Help messages name pad buttons | ✅ | beta checklist |
| Audio | ✅ | beta checklist |
| Quit and relaunch keeps the pilot | ✅ | beta checklist |
| Default 16 px UI font on a **fresh** install (patch 0032) | ⬜ | delete `conf/` (back it up), start, check Preferences → font size |
| R1: next secondary weapon | ⬜ | buy a second secondary weapon (e.g. missiles), R1 in flight, check the HUD |
| Hailing (radial menu → hail) | ⬜ | hail a ship, then a planet; the dialogue closes with B |
| Boarding (B on a disabled ship) | ⬜ | disable a pirate, B, take cargo/outfits, try capturing |
| Conversations with choices | ⬜ | a mission with a conversation (e.g. the first storyline jobs); choose with the D-Pad and A, page with L1/R1 |
| *Fleet orders* (radial menu → Fleet) | ⬜ | buy a second ship in the Shipyard (it becomes an escort), then each order with a stick and A |
| First mission from start to reward (PLAN.md Phase 4 "done when") | ⬜ | new pilot → Job Board → deliver → collect the payment |
| 30 minutes of play without running out of memory (Phase 3 "done when") | ⬜ | several jumps, landings, shop, map; `probe/memlog.sh` running |
| Large battle (> 10 ships): memory and FPS (Phase 6) | ⬜ | `probe/memlog.sh`; the game's performance info for FPS |
| Upgrade from beta 1 keeps the pilot and settings | ⬜ | the owner's update started, but the pilot wasn't checked |

## 3. Screen sizes in the headless preview (Mac)

`tools/preview.sh -s WxH`, pad only (`tools/vpad.py`). Device results count too (1024×768 = the Brick Pro).
The UI zoom each size gets is in brackets.

| Panel | 640×480 (80 %) | 720×720 (90 %) | 1024×768 (120 %) | 1280×720 (120 %) | 1920×1080 | 480×320 |
|---|---|---|---|---|---|---|
| Main menu | ✅ | ✅ | ✅ device | ✅ | ⬜ | ⬜ |
| Planet | ⚠️ ⁶ | ✅ | ✅ device | ✅ | ⬜ | ⬜ |
| Job Board | ✅ | ✅ | ✅ device | ✅ (patch 0029) | ⬜ | ⬜ |
| Outfitter | ✅ | ✅ | ✅ device | ✅ | ⬜ | ⬜ |
| Shipyard, Trading, Bank, Hire Crew, Spaceport | ⬜ | ⬜ | ✅ device | ⬜ | ⬜ | ⬜ |
| Map | ⬜ | ⬜ | ✅ device | ⬜ | ⬜ | ⬜ |
| Player info | ⬜ | ⬜ | ✅ device | ⬜ | ⬜ | ⬜ |
| Conversation | ⬜ | ⬜ | ⚠️ device ³ | ⬜ | ⬜ | ⬜ |
| Preferences (Controls) | ⬜ | ⬜ | ✅ device | ⬜ | ⬜ | ⬜ |
| On-screen keyboard | ⬜ | ⬜ | ✅ device | ⬜ | ⬜ | ⬜ |
| Flight HUD | ⬜ | ⬜ | ✅ device | ⬜ | ⬜ | ⬜ |

6. The HUD's "no target" label shows under the planet's Bank button.

Also open: a window that changes size after start (sway on ROCKNIX), and 16:9 / 1:1 checked against real SDL2
rather than the Mac's `sdl2-compat` (PLAN.md Phase 5). Screenshots of each checked size go in `docs/shots/`.

## 4. Controllers

| Variant | Status | Notes |
|---|---|---|
| Nintendo labels (A on the right), Xbox 360 mapping — the Brick Pro | ✅ | accept = SDL `a`, back = SDL `b` |
| Xbox labels (A at the bottom) | ⬜ | check that accept/back feel right; rebinding in Preferences → Controls works |
| Digital L2/R2 | ⬜ | firing must work as with analog triggers |
| Extra buttons from `port/controller extras.txt` (Brick F1/F2) | ✅ | another device with the same GUID but other keys must stay unchanged: ⬜ |
| Pad not in PortMaster's `gamecontrollerdb.txt` | ⬜ | what the log says, and whether the game still starts |
| External controller (Bluetooth / USB) | ⬜ | not required; note if it works |
