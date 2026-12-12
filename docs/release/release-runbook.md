# First release — runbook

Every step to ship the first release (0.11.4, the Endless Sky version it is built from) and open the PortMaster PR, in order. Modelled on 0rbe's
`docs/release/release-3.5-runbook.md`. **Nothing public (§3, §4, §5) runs until the owner says go.**

Order and why: the GitHub release comes first (the PR, the README and the Discord post link to it); PortMaster's
review takes days or weeks (0rbe: opened 2026-11-17, merged 2026-12-05), so meanwhile the README points at the GitHub
release.

## 1. Blockers

- [x] The owner's run of the release candidate on the Brick Pro, from a clean manual install (the test list in the
      chat of 2026-12-10, logged in `docs/logs/`): first start, the new help messages (conversations, landing,
      on-screen keyboard, flight, job board, bank), the keyboard's L1, Select + Start exit, saves.
- [x] Fix what it finds; `make stage port release pmcheck`; reinstall; repeat.
- [x] Optional: a `cover.png` captured on the device (`kill -USR1 $(pidof endlesssky.aarch64)` while the owner holds
      the main menu; scale to 640×480, under 100 KB; `port.json` → `image.covers`). The screenshot is already a
      device capture.

## 2. Freeze

- [x] `port/gameinfo.xml`: `<releasedate>` = the game's first release (`YYYYMMDDT000000`; Endless Sky's first GitHub release, v0.7.9, 2015-04-17), not the port's date (PortMaster review, 2026-12-12).
- [x] README: badges and links from "beta 2" to "0.11.4"; *Tested platforms* from `docs/TEST-MATRIX.md`.
- [x] `docs/release/portmaster-pr.md`: tests from the matrix.
- [x] `make stage port release pmcheck` → clean; `python3 tools/build_gameinfo.py` in `~/dev/PortMaster-New` with
      `ports/endlesssky/` in place → no errors; `python3 tools/build_release.py --quick-build endlesssky` → compare
      its zip with ours file by file (only the README's name may differ: theirs is `endlesssky.md`).
- [ ] Commit and push (`release/endlesssky/` included).

## 3. GitHub release (owner's go)

Tag `v0.11.4`, asset `endlesssky.zip` **exactly as `make port` wrote it** (never re-zip: autoinstall rejects an
enclosing folder). Not a pre-release.

```sh
gh release create v0.11.4 ~/dev/endlesssky-port/out/endlesssky.zip -R mandresve/EndlessSky-ARM-Port \
  --target main --title "Endless Sky 0.11.4" --notes-file <notes>
```

Notes: install (autoinstall or unzip into `ports/`), what changed since beta 2, the testers who reported, where to
report (Discord thread, issues, with `log.txt`).

## 4. PortMaster PR (owner's go)

From a sparse clone of **upstream**, pushed to the fork `mandresve/PortMaster-New` (0rbe's lesson: the fork's main
can't be synced without the `workflow` scope):

```sh
W=$(mktemp -d) && cd "$W"
git clone --depth 1 --filter=blob:none --sparse https://github.com/PortsMaster/PortMaster-New.git pmn && cd pmn
git sparse-checkout set tools .github ports/endlesssky
git checkout -b endlesssky
cp -R "<repo>/release/endlesssky" ports/endlesssky
python3 tools/build_release.py --do-check          # no errors, no warnings
git add ports/endlesssky && git commit -m "New Port: Endless Sky"
git remote add fork git@github.com:mandresve/PortMaster-New.git && git push fork endlesssky
gh pr create -R PortsMaster/PortMaster-New --head mandresve:endlesssky --title "New Port: Endless Sky" \
  --body-file <the text of docs/release/portmaster-pr.md between the --- lines>
```

During review: fixes go to the same branch; never close and reopen.

## 5. After

- [ ] Post in the Discord testing thread: 0.11.4 is out, the PR link.
- [ ] CLAUDE.md status, PLAN.md Phase 8, execution log.
- [ ] Remove the port from the Brick's SD card when testing ends, unless the owner wants to keep it.
