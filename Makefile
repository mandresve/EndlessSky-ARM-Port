# Endless Sky port — build orchestration (PLAN.md §3 and Phase 1).
#
# The repo (this folder) holds only light files, plus release/ (the finished port, owner's decision 2026-12-10). The
# game sources and the build live outside OneDrive, in $(WORK).
#
#   make image     build the Docker image (Ubuntu 20.04 arm64, g++-10, static deps)
#   make src       clone endless-mobile at the commit in UPSTREAM and apply patches/ (branch `portmaster`)
#   make patches   export the commits of branch `portmaster` to patches/
#   make build     configure and compile → $(WORK)/build/endlesssky.aarch64
#   make check-bin show what the binary needs (NEEDED libs, highest GLIBC / GLIBCXX)
#   make stage     assemble the port folder → $(WORK)/out/endlesssky/. ASSETS=ktx (default): endless-mobile's Android
#                  assets (ETC2 .ktx images, mp3 sounds + the sounds that only exist as wav, compact_layout plugin);
#                  ASSETS=png: the desktop PNG images and wav sounds
#   make port      check PortMaster's rules and write the zip → $(OUT)/endlesssky.zip
#   make release   unpack the zip into release/endlesssky/ (the folder the PortMaster-New PR adds as ports/endlesssky/)
#   make pmcheck   run PortMaster-New's own check (build_release.py --do-check) on release/endlesssky/
#   make shell     shell in the build container

WORK    ?= $(HOME)/dev/endlesssky-port
SRC     ?= $(WORK)/endless-mobile
BUILD   ?= $(WORK)/build
OUT     ?= $(WORK)/out
ASSETS  ?= ktx
ANDROID_ASSETS = $(SRC)/android/app/src/main/assets/endless-sky-data
IMAGE   ?= endlesssky-build:focal-gcc10
PREVIEW_IMAGE ?= endlesssky-preview:jammy
PMNEW   ?= $(HOME)/dev/PortMaster-New
RELEASE  = $(CURDIR)/release/endlesssky
JOBS    ?= 6

UPSTREAM_REPO   := $(shell sed -n 's/^repo=//p' UPSTREAM)
UPSTREAM_COMMIT := $(shell sed -n 's/^commit=//p' UPSTREAM)
UPSTREAM_TAG    := $(shell sed -n 's/^release=//p' UPSTREAM)

DOCKER = docker run --rm -v "$(WORK)":"$(WORK)" -v "$(CURDIR)":"$(CURDIR)" -w "$(WORK)" $(IMAGE)

# -mtune for the A53 (Brick, RG35XX, rk3326/rk3566); plain armv8-a runs on every PortMaster aarch64 device.
# CMAKE_CXX_STANDARD_LIBRARIES goes at the end of the link line: the static FLAC needs libogg and the static minizip
# needs zlib, which pkg-config only lists for shared linking. No RPATH: the port sets LD_LIBRARY_PATH if it must.
CMAKE_FLAGS = -G Ninja -DCMAKE_BUILD_TYPE=Release -DES_GLES=ON -DES_USE_VCPKG=OFF -DBUILD_TESTING=OFF \
              -DCMAKE_CXX_FLAGS="-march=armv8-a -mtune=cortex-a53" \
              -DCMAKE_EXE_LINKER_FLAGS="-Wl,--as-needed" \
              -DCMAKE_CXX_STANDARD_LIBRARIES="-logg -lz -lm" \
              -DCMAKE_SKIP_RPATH=ON

.PHONY: image src patches build check-bin stage port release pmcheck shell

image:
	docker build -t $(IMAGE) docker/

src:
	@test -n "$(UPSTREAM_COMMIT)" || { echo "UPSTREAM has no commit"; exit 1; }
	@if [ ! -d "$(SRC)/.git" ]; then \
	  git init -q "$(SRC)" && git -C "$(SRC)" remote add origin "$(UPSTREAM_REPO)"; \
	fi
	git -C "$(SRC)" fetch --depth 1 -q origin $(UPSTREAM_COMMIT)
	@# The release tag gives the game its version string (CMake runs `git describe --tags`).
	git -C "$(SRC)" fetch --depth 1 -q origin tag $(UPSTREAM_TAG)
	git -C "$(SRC)" checkout -q -B portmaster $(UPSTREAM_COMMIT)
	@if ls patches/*.patch >/dev/null 2>&1; then git -C "$(SRC)" am -q --3way "$(CURDIR)"/patches/*.patch; fi
	git -C "$(SRC)" log --oneline -n 20 $(UPSTREAM_COMMIT)..portmaster

patches:
	rm -f patches/*.patch && mkdir -p patches
	git -C "$(SRC)" format-patch -q --no-signature --zero-commit -o "$(CURDIR)/patches" $(UPSTREAM_COMMIT)..portmaster
	ls patches

build:
	@# cd into the sources: CMake takes the version from `git describe --tags` run in its working directory.
	$(DOCKER) sh -c 'cd "$(SRC)" && cmake -S "$(SRC)" -B "$(BUILD)" $(CMAKE_FLAGS) && cmake --build "$(BUILD)" -j$(JOBS) --target EndlessSky \
	  && cp "$(BUILD)/endless-sky" "$(BUILD)/endlesssky.aarch64" && strip "$(BUILD)/endlesssky.aarch64"'
	@$(MAKE) --no-print-directory check-bin

check-bin:
	@$(DOCKER) sh -c 'B="$(BUILD)/endlesssky.aarch64"; file "$$B"; ls -la "$$B"; \
	  echo "NEEDED:"; readelf -d "$$B" | sed -n "s/.*NEEDED.*\[\(.*\)\]/  \1/p"; readelf -d "$$B" | grep -E "RPATH|RUNPATH" || true; \
	  echo "highest GLIBC:   $$(objdump -T "$$B" | grep -o "GLIBC_[0-9.]*" | sort -uV | tail -1)"; \
	  echo "highest GLIBCXX: $$(objdump -T "$$B" | grep -o "GLIBCXX_[0-9.]*" | sort -uV | tail -1)"; \
	  echo "highest CXXABI:  $$(objdump -T "$$B" | grep -o "CXXABI_[0-9.]*" | sort -uV | tail -1)"'

# Layout of PortMaster-New's ports/endlesssky/: the launch script next to the game folder of the same name.
stage:
	@test -f "$(BUILD)/endlesssky.aarch64" || { echo "run make build first"; exit 1; }
	rm -rf "$(OUT)/endlesssky" && mkdir -p "$(OUT)/endlesssky/endlesssky/gamedata"
	cp "port/Endless Sky.sh" "$(OUT)/endlesssky/"
	cp port/endlesssky.ini "$(BUILD)/endlesssky.aarch64" "$(OUT)/endlesssky/endlesssky/"
	cp -R "$(SRC)/data" "$(SRC)/shaders" "$(SRC)/credits.txt" "$(SRC)/keys.txt" "$(OUT)/endlesssky/endlesssky/gamedata/"
ifeq ($(ASSETS),png)
	cp -R "$(SRC)/images" "$(SRC)/sounds" "$(OUT)/endlesssky/endlesssky/gamedata/"
else
	cp -R "$(ANDROID_ASSETS)/images" "$(ANDROID_ASSETS)/sounds" "$(ANDROID_ASSETS)/plugins" \
	  "$(OUT)/endlesssky/endlesssky/gamedata/"
	@# Sounds missing from the Android set are taken from the desktop set, whatever their format.
	cd "$(SRC)/sounds" && find . -type f | while read -r f; do \
	  b="$${f%.*}"; ls "$(OUT)/endlesssky/endlesssky/gamedata/sounds/$$b".* >/dev/null 2>&1 || \
	  { mkdir -p "$(OUT)/endlesssky/endlesssky/gamedata/sounds/$$(dirname "$$f")"; \
	    cp "$$f" "$(OUT)/endlesssky/endlesssky/gamedata/sounds/$$f"; }; done
endif
	python3 tools/make_layout.py "$(SRC)" "$(OUT)/endlesssky/endlesssky/gamedata/plugins/handheld_layout"
	@# Help texts and tooltips for the pad (no keyboard or mouse on handhelds).
	cp port/plugin/help.txt "$(OUT)/endlesssky/endlesssky/gamedata/plugins/handheld_layout/data/help.txt"
	@# The porter's credit on the main menu, above the game version.
	cp port/plugin/porter.txt "$(OUT)/endlesssky/endlesssky/gamedata/plugins/handheld_layout/data/porter.txt"
	@# Extra pad buttons the firmware's mapping leaves out (the TrimUI Brick's F1 / F2).
	cp "port/controller extras.txt" "$(OUT)/endlesssky/endlesssky/gamedata/controller extras.txt"
	@# 16 px UI font: the 18 px atlas (98 glyphs of 36x36) scaled to 32x32 glyphs (patch "Gamepad: …16 px font").
	mkdir -p "$(OUT)/endlesssky/endlesssky/gamedata/plugins/handheld_layout/images/font"
	docker run --rm -v "$(WORK)":"$(WORK)" $(PREVIEW_IMAGE) convert "$(SRC)/images/font/ubuntu18r.png" \
	  -filter Lanczos -resize 3136x32! -define png:color-type=6 -define png:exclude-chunks=date,time "$(OUT)/endlesssky/endlesssky/gamedata/plugins/handheld_layout/images/font/ubuntu16r.png"
	@echo "images: $$(find "$(OUT)/endlesssky/endlesssky/gamedata/images" -type f | wc -l) files," \
	  "sounds: $$(find "$(OUT)/endlesssky/endlesssky/gamedata/sounds" -type f | wc -l) files," \
	  "$$(find "$(OUT)/endlesssky" | wc -l) entries in all"
	du -sh "$(OUT)/endlesssky"

# PortMaster package: the PR folder $(OUT)/endlesssky (after `make stage`) completed with the metadata and the
# licenses, checked against PortMaster's rules, and the zip $(OUT)/endlesssky.zip (share it as is).
port:
	@test -f "$(OUT)/endlesssky/endlesssky/endlesssky.aarch64" || { echo "run make stage first"; exit 1; }
	cp port/port.json port/gameinfo.xml port/README.md "$(OUT)/endlesssky/"
	@# The launch script and the .ini again, so a change in port/ never misses the zip (make stage copies them too).
	cp "port/Endless Sky.sh" "$(OUT)/endlesssky/" && cp port/endlesssky.ini "$(OUT)/endlesssky/endlesssky/"
	@# Screenshots must be captured on a device (docs/TESTING.md → Screenshots); the zip is valid without one.
	if [ -f port/screenshot.png ]; then cp port/screenshot.png "$(OUT)/endlesssky/"; \
	else echo "WARNING: port/screenshot.png is missing (needed for the pull request, not for testing)"; fi
	if [ -f port/cover.png ]; then cp port/cover.png "$(OUT)/endlesssky/"; fi
	rm -rf "$(OUT)/endlesssky/endlesssky/licenses" && cp -R port/licenses "$(OUT)/endlesssky/endlesssky/licenses"
	find "$(OUT)/endlesssky" -type d -exec chmod 755 {} + && find "$(OUT)/endlesssky" -type f -exec chmod 644 {} +
	chmod 755 "$(OUT)/endlesssky/endlesssky/endlesssky.aarch64"
	@# PortMaster's rules (PLAN.md §1.3).
	@! grep -l "$$(printf '\r')" "$(OUT)/endlesssky/Endless Sky.sh" "$(OUT)/endlesssky/port.json" \
	  "$(OUT)/endlesssky/gameinfo.xml" "$(OUT)/endlesssky/endlesssky/endlesssky.ini" || { echo "ERROR: CRLF line endings"; exit 1; }
	@test "$$(sed -n 1p "$(OUT)/endlesssky/Endless Sky.sh")" = "#!/bin/bash" \
	  && test "$$(grep -v '^$$' "$(OUT)/endlesssky/Endless Sky.sh" | sed -n 2p | cut -c1-14)" = "XDG_DATA_HOME=" \
	  || { echo "ERROR: the script must start with the shebang and then the PortMaster header"; exit 1; }
	@python3 -c "import json; json.load(open('$(OUT)/endlesssky/port.json'))"
	@if command -v shellcheck >/dev/null; then shellcheck -S error "$(OUT)/endlesssky/Endless Sky.sh"; \
	else echo "WARNING: shellcheck not installed (brew install shellcheck); the script was not checked"; fi
	@for img in screenshot.png cover.png; do f="$(OUT)/endlesssky/$$img"; [ -f "$$f" ] || continue; \
	  test "$$(python3 -c "import struct; d=open('$$f','rb').read(24); print('%dx%d' % struct.unpack('>II', d[16:24]))")" = 640x480 \
	  && test "$$(wc -c < "$$f")" -lt 102400 \
	  || { echo "ERROR: $$img must be 640x480 and under 100 KB"; exit 1; }; done
	@test -z "$$(find "$(OUT)/endlesssky" -type l)" || { echo "ERROR: symlinks"; exit 1; }
	@test -z "$$(find "$(OUT)/endlesssky" -type f -size +90M)" || { echo "ERROR: files over 90 MB"; exit 1; }
	@test -z "$$(find "$(OUT)/endlesssky" -name .gitkeep -o -name .DS_Store)" || { echo "ERROR: stray files"; exit 1; }
	rm -f "$(OUT)/endlesssky.zip" && python3 tools/port_zip.py "$(OUT)/endlesssky" "$(OUT)/endlesssky.zip"
	@# autoinstall needs the script and the port folder at the zip's root (no enclosing folder).
	@unzip -Z1 "$(OUT)/endlesssky.zip" | grep -qx 'Endless Sky.sh' \
	  && unzip -Z1 "$(OUT)/endlesssky.zip" | grep -qx 'endlesssky/endlesssky.aarch64' \
	  && unzip -Z1 "$(OUT)/endlesssky.zip" | grep -qx 'endlesssky/README.md' \
	  || { echo "ERROR: the zip must hold Endless Sky.sh and endlesssky/ (with README.md) at its root"; exit 1; }
	@test "$$(unzip -Z1 "$(OUT)/endlesssky.zip" | grep -vc '/$$')" -le 100 || { echo "ERROR: more than 100 files in the zip"; exit 1; }
	@ls -la "$(OUT)/endlesssky.zip"

# The release folder in the repo: exactly the zip's content, laid out as PortMaster-New's ports/endlesssky/ (README,
# port.json, gameinfo.xml and the screenshot next to the script instead of inside endlesssky/). Run after `make port`.
release:
	@test -f "$(OUT)/endlesssky.zip" || { echo "run make port first"; exit 1; }
	rm -rf "$(OUT)/release" "$(RELEASE)" && mkdir -p "$(OUT)/release" "$(RELEASE)"
	cd "$(OUT)/release" && unzip -q "$(OUT)/endlesssky.zip"
	cd "$(OUT)/release/endlesssky" && mv README.md port.json gameinfo.xml screenshot.png "$(RELEASE)/" \
	  && if [ -f cover.png ]; then mv cover.png "$(RELEASE)/"; fi
	mv "$(OUT)/release/Endless Sky.sh" "$(OUT)/release/endlesssky" "$(RELEASE)/" && rm -rf "$(OUT)/release"
	chmod 644 "$(RELEASE)/Endless Sky.sh"
	@echo "$(RELEASE): $$(find "$(RELEASE)" -type f | wc -l | tr -d ' ') files, $$(du -sh "$(RELEASE)" | cut -f1)"

# PortMaster-New's own check on the release folder. PMNEW: a clone of PortsMaster/PortMaster-New (a sparse one with
# tools/ is enough: git clone --depth 1 --filter=blob:none --sparse …, then git sparse-checkout set tools .github).
pmcheck:
	@test -f "$(PMNEW)/tools/build_release.py" || { echo "no PortMaster-New clone in $(PMNEW)"; exit 1; }
	@test -d "$(RELEASE)" || { echo "run make release first"; exit 1; }
	rm -rf "$(PMNEW)/ports/endlesssky" && mkdir -p "$(PMNEW)/ports" && cp -R "$(RELEASE)" "$(PMNEW)/ports/endlesssky"
	cd "$(PMNEW)" && python3 tools/build_release.py --do-check

shell:
	docker run --rm -it -v "$(WORK)":"$(WORK)" -v "$(CURDIR)":"$(CURDIR)" -w "$(WORK)" $(IMAGE) bash
