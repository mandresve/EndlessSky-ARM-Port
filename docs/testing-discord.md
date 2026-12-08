# Discord testing thread — draft

For PortMaster's `#testing-n-dev` channel (PLAN.md Phase 8). **Posted 2026-12-08 (beta 1):**
https://discord.com/channels/1122861252088172575/1579960924767523017
For a new beta, post an update in the same thread. The owner posts; the links point at the
`beta1` GitHub release. Everything below must stay true: update it when the port changes.

Discord cuts a message at 2000 characters, so the post is in **two parts**: paste part 1 as the thread's first
message and part 2 as the next one. Copy only what is between the `---` lines.

## Part 1 — what it is, and how to get it

---

# 🚀 Endless Sky — testing thread (beta 1)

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
<https://github.com/mandresve/EndlessSky-ARM-Port/releases/download/beta1/endlesssky.zip> (~96 MB)
Drop the zip **as is** (don't unzip and re-zip it) into PortMaster's `autoinstall` folder and open PortMaster.
Or over SSH: `harbourmaster install "https://github.com/mandresve/EndlessSky-ARM-Port/releases/download/beta1/endlesssky.zip"`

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
