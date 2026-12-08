# Discord testing thread — draft

For PortMaster's `#testing-n-dev` channel (PLAN.md Phase 8). **Posted 2026-12-08 (beta 1), simplified for beta 2:**
https://discord.com/channels/1122861252088172575/1579960924767523017
For each new beta, post a short update in the same thread (template at the end) and point the links below at the
new release, so the first post stays correct. The owner posts.

The first post is one message (Discord cuts at 2000 characters). Copy only what is between the `---` lines.

## First post

---

Hi everyone! I'd love some help testing a port of **Endless Sky** 🌌

**What's Endless Sky?** A free, open-source sandbox space game: start as the captain of a tiny ship, then trade, take missions, hunt pirates or wander off and find some aliens 👽 <https://endless-sky.github.io/>

**About the port:** built from endless-mobile by thewierdnut (the Android version, with gamepad play and a zoomable UI), compiled natively for aarch64 and adapted to handhelds 🎮. All game data is included.

**📥 Download (beta 2, ~95 MB):** <https://github.com/mandresve/EndlessSky-ARM-Port/releases/download/beta2/endlesssky.zip>
Drop the zip as is into PortMaster's `autoinstall` folder and open PortMaster. The first launch extracts the game data (a few minutes, ~400 MB free).

**Needs:** aarch64, GLES 3.0, glibc ≥ 2.29, two analog sticks. Developed on a TrimUI Brick Pro (NXRedux, 1024×768, 1 GB).

**🧪 How to help:** any device, any firmware, even "it starts / it doesn't" helps! The **testing matrix** has 6 quick questions, a report template and what's still missing (640×480 and most CFWs): <https://github.com/mandresve/EndlessSky-ARM-Port/blob/main/docs/TEST-MATRIX.md>
Please attach `ports/endlesssky/log.txt` and `ports/endlesssky/conf/errors.txt` 📎

Source and README: <https://github.com/mandresve/EndlessSky-ARM-Port>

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

Thanks for testing on the <device>! 🙌 Which beta, firmware version and screen resolution? (Skip what you already said.) And if you can:
1. Can you read the text, and does everything fit (planet, shops, map)?
2. Do the controls respond (A / B, flying, L2 / R2, L1 menu)?
3. How does it play: **smooth**, **playable** or **too slow**?
4. Did it ever close by itself? Sound OK? Pilot still there after relaunching?
`ports/endlesssky/log.txt` would help a lot too 🌠

---
