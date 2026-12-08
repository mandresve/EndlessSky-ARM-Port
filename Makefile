# Endless Sky port — build orchestration (PLAN.md §3 and Phase 1).
#
# The repo (this folder) holds only light files. The game sources and the build live outside OneDrive, in $(WORK).
#
#   make image     build the Docker image (Ubuntu 20.04 arm64, g++-10, static deps)
#   make src       clone endless-mobile at the commit in UPSTREAM and apply patches/ (branch `portmaster`)
#   make patches   export the commits of branch `portmaster` to patches/
#   make build     configure and compile → $(WORK)/build/endlesssky.aarch64
#   make check-bin show what the binary needs (NEEDED libs, highest GLIBC / GLIBCXX)
#   make stage     assemble the port folder → $(WORK)/out/endlesssky/. ASSETS=ktx (default): endless-mobile's Android
#                  assets (ETC2 .ktx images, mp3 sounds + the sounds that only exist as wav, compact_layout plugin);
#                  ASSETS=png: the desktop PNG images and wav sounds
#   make shell     shell in the build container

WORK    ?= $(HOME)/dev/endlesssky-port
SRC     ?= $(WORK)/endless-mobile
BUILD   ?= $(WORK)/build
OUT     ?= $(WORK)/out
ASSETS  ?= ktx
ANDROID_ASSETS = $(SRC)/android/app/src/main/assets/endless-sky-data
IMAGE   ?= endlesssky-build:focal-gcc10
PREVIEW_IMAGE ?= endlesssky-preview:jammy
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

.PHONY: image src patches build check-bin stage shell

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
	@# 16 px UI font: the 18 px atlas (98 glyphs of 36x36) scaled to 32x32 glyphs (patch "Gamepad: …16 px font").
	mkdir -p "$(OUT)/endlesssky/endlesssky/gamedata/plugins/handheld_layout/images/font"
	docker run --rm -v "$(WORK)":"$(WORK)" $(PREVIEW_IMAGE) convert "$(SRC)/images/font/ubuntu18r.png" \
	  -filter Lanczos -resize 3136x32! -define png:color-type=6 "$(OUT)/endlesssky/endlesssky/gamedata/plugins/handheld_layout/images/font/ubuntu16r.png"
	@echo "images: $$(find "$(OUT)/endlesssky/endlesssky/gamedata/images" -type f | wc -l) files," \
	  "sounds: $$(find "$(OUT)/endlesssky/endlesssky/gamedata/sounds" -type f | wc -l) files," \
	  "$$(find "$(OUT)/endlesssky" | wc -l) entries in all"
	du -sh "$(OUT)/endlesssky"

shell:
	docker run --rm -it -v "$(WORK)":"$(WORK)" -v "$(CURDIR)":"$(CURDIR)" -w "$(WORK)" $(IMAGE) bash
