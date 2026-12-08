# Discord testing thread — draft

For PortMaster's `#testing-n-dev` channel (PLAN.md Phase 8). **Posted 2026-12-08 (beta 1):**
https://discord.com/channels/1122861252088172575/1579960924767523017
For each new beta, post a short update in the same thread (template at the end) and point the links below at the
new release, so the first post stays correct. The owner posts.

Discord cuts a message at 2000 characters, so the post is in **two parts**: paste part 1 as the thread's first
message and part 2 as the next one. Copy only what is between the `---` lines.

## Part 1 — what it is, and how to get it

---

# 🚀 Endless Sky — testing thread

Hi everyone! I'd love some help testing a port of **Endless Sky** 🌌

**What's Endless Sky?**
A free, open-source sandbox space game, in the spirit of *Escape Velocity*, *Elite* and *Star Control*. You start as the captain of a tiny ship, then trade, carry passengers, take missions, hunt pirates, upgrade your ship, follow the big storyline or just wander off and find some aliens. 👽 It's a big game: hundreds of systems and thousands of missions.
🔗 <https://endless-sky.github.io/>

**About the port**
It's built from **endless-mobile** by thewierdnut (the Android version, which already adds gamepad play and a zoomable UI), compiled natively for aarch64 with the firmware's SDL2 and GLES. All game data is included, ready to play.
On top of that I adapted it to handhelds 🎮:
• every screen works with the **controller alone**, no mouse or keyboard needed
• an **on-screen keyboard** for pilot names and quantities
• a **bigger interface** with layouts for 4:3 screens
• a **radial menu** (hold L1) for everything that has no button
• help texts that name your controller's buttons

**📥 Download and install**
Latest: **beta 2** <https://github.com/mandresve/EndlessSky-ARM-Port/releases/download/beta2/endlesssky.zip> (~95 MB)
Drop the zip **as is** (don't unzip and re-zip it) into PortMaster's `autoinstall` folder and open PortMaster.
Or over SSH: `harbourmaster install "https://github.com/mandresve/EndlessSky-ARM-Port/releases/download/beta2/endlesssky.zip"`
The first launch extracts the game data (a few minutes, ~400 MB free space).

**Needs:** aarch64, GLES 3.0, glibc ≥ 2.29, a controller with **two analog sticks**.
Developed on a TrimUI Brick Pro (NXRedux, 1024×768, 1 GB RAM). Source and README: <https://github.com/mandresve/EndlessSky-ARM-Port>

---

## Part 2 — controls, and what to report

---

**🕹️ Controls** (change them in Preferences → Controls)
**D-Pad**: fly (up thrust, down reverse, left/right turn) · in menus: move
**Left stick**: point the ship · **A**: land / select · **B**: board / back
**X**: scan · **Y**: jump · **L2 / R2**: fire · **R1**: next secondary weapon
**L1 (hold)**: radial menu (player info, pause, help, fleet orders…)
**Right stick**: targets (← →), scroll text (↑ ↓) · **L3**: stop · **R3**: afterburner
**Select**: map · **Start**: game menu · **Select + Start**: quit
Keyboard: A types, B deletes, Y space, X shift, Start accepts

**🧪 How you can help**
Any device, any firmware, even just "it starts / it doesn't" is useful! I'm especially curious about:
• Does it start, and how long does the first start take? Does the picture fill the screen?
• Is the text readable, and is anything cut off (main menu, planet, shops, map, job board)? A photo helps 📸
• Do A / B, the sticks and L2 / R2 do what they should?
• Sound OK? Does quitting work, and is your pilot still there after relaunching?
• **1 GB devices:** does the game close by itself (out of memory)? It's tight on the Brick Pro.

If something goes wrong, please attach `ports/endlesssky/log.txt` and `ports/endlesssky/conf/errors.txt`: they list your display, GPU, memory and controller, so I can usually tell what happened from those alone.

**CFW tested:**
[] AmberELEC  [] ArkOS / dArkOS  [] muOS  [] Knulli
[] ROCKNIX (Panfrost)  [] ROCKNIX (Libmali)  [] TrimUI stock / NextUI / NXRedux
**Resolutions:**
[] 640x480 (required)  [] 720x720  [] 1024x768  [] 1280x720 or larger

Thanks a lot for testing, and have fun out there! 🌠

---

## Update posts (one per new beta, in the same thread)

### Beta 2 (2026-12-08)

---

📦 **Beta 2 is up!**
<https://github.com/mandresve/EndlessSky-ARM-Port/releases/download/beta2/endlesssky.zip>

What changed: only the **packaging**, to follow PortMaster's checks: the zip now has 21 files instead of ~3900. The game data is **extracted on the first launch** (you'll see "Extracting game data…", it takes a few minutes and needs ~400 MB free). After that it starts as before. The game itself is the same as beta 1.

Coming from beta 1? Just install it over the top, your pilot and settings are kept 👍

If the extraction fails or takes forever on your device, please tell me which device / CFW and attach `ports/endlesssky/log.txt`. Thanks! 🌠

---

## Follow-up for a short report ("works")

A "works" says it starts, not whether it's playable. Reply to the tester with this (fill in the device), and copy
the answers into `docs/TEST-MATRIX.md` §2.

---

Thanks for testing on the <device>! 🙌 Could you tell me a bit more?
• Which beta, firmware version and screen resolution?
• Is the text readable, and does everything fit on the screen (planet, shops, map, job board)?
• Do the controls respond: A / B in menus, flying with the D-Pad and the stick, L2 / R2 to fire, L1 radial menu?
• How does it play: **smooth**, **playable** (a bit slow sometimes) or **too slow**? In normal flight, in a battle, on the map?
• Did it ever close by itself? Sound OK? Is your pilot still there after quitting and relaunching?
`ports/endlesssky/log.txt` would help a lot too 🌠

---
