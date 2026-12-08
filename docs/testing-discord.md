# Discord testing thread — draft

For PortMaster's `#testing-n-dev` channel (PLAN.md Phase 8). The owner opens the thread; the links point at the
`beta1` GitHub release. Everything below must stay true: update it when the port changes.

---

**Endless Sky — testing thread (beta 1)**

Instructions to install the testing zip:
Drop `endlesssky.zip` into your PortMaster `autoinstall` folder and run PortMaster (don't unzip and re-zip it).
Or via ssh: `harbourmaster install "https://github.com/mandresve/EndlessSky-ARM-Port/releases/download/beta1/endlesssky.zip"`
Download: https://github.com/mandresve/EndlessSky-ARM-Port/releases/download/beta1/endlesssky.zip (about 96 MB)

**Game information**
Title: Endless Sky (free, open source, GPL-3.0)
URL: https://github.com/endless-sky/endless-sky — port repository: https://github.com/mandresve/EndlessSky-ARM-Port
Built from endless-mobile release 64 (Endless Sky 0.11.4) by thewierdnut, plus the port's patches for handhelds.
Developed and played on: TrimUI Brick Pro · NXRedux 2.5.1 · 1024×768 · 1 GB RAM · PowerVR GE8300 · SDL2 2.30.8
Needs: aarch64, OpenGL ES 3.0, glibc ≥ 2.29, SDL2 ≥ 2.0.20, a controller with **two analog sticks**.

Space exploration, trading and combat. Native aarch64 build using the firmware's SDL2 and GLES driver; ready to
run, all data included. Every screen works with the controller alone: on-screen keyboard, radial menu (hold L1),
larger interface with 4:3 layouts, help texts that name the controller's buttons.

**Controls** (full table in the README, Preferences → Controls to change them):
D-Pad: fly (up thrust, down reverse, left/right turn) · menus: move the selection
Left stick: point the ship · A: land / select · B: board / back · X: scan · Y: jump · L2/R2: fire
L1 (hold): radial menu (player info, pause, help, fleet orders…) · R1: next secondary weapon
Right stick: pick targets (←/→), scroll text (↑/↓) · L3: stop · R3: afterburner
Select: map · Start: game menu · Select + Start: quit
On-screen keyboard: A types, B delete, Y space, X shift, Start accept

**Please check and report:**
- Does it start? How long does the first start take? Does the picture fill the screen?
- Is the text readable and nothing cut off (main menu, planet, shops, map, job board)? A photo helps.
- Does A select and B go back? Do the sticks and L2/R2 work?
- Sound? Does Start → Quit (or Select + Start) quit, and is the pilot kept after relaunching?
- Does it run out of memory (the game closes by itself), especially on 1 GB devices?
- Attach `ports/endlesssky/log.txt` and `ports/endlesssky/conf/errors.txt` (they list the device's display, GPU,
  memory and controller).

**CFW tests:**
[] AmberELEC
[] ArkOS / dArkOS
[] muOS
[] Knulli
[] ROCKNIX (Panfrost)
[] ROCKNIX (Libmali)
[] TrimUI stock / NextUI / NXRedux

**Resolutions:**
[] 640x480 (required)
[] 720x720
[] 1024x768 (TrimUI Brick / Brick Pro)
[] 1280x720 or larger

Thanks for testing!
