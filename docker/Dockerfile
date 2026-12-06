# Build image for the Endless Sky port (PLAN.md, Phase 1).
#
# Ubuntu 20.04 arm64: glibc 2.31 and g++-10, whose libstdc++ needs at most GLIBCXX_3.4.28 — the newest the
# TrimUI Brick Pro has (measured in Phase 0). Third-party libraries are linked statically; only SDL2, GLESv2 and
# the C/C++ runtime stay dynamic, as PortMaster requires.
FROM arm64v8/ubuntu:20.04

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential gcc-10 g++-10 git ca-certificates curl xz-utils file binutils \
        python3 python3-pip ninja-build pkg-config \
        zlib1g-dev libpng-dev libjpeg-turbo8-dev libmad0-dev libflac++-dev libogg-dev libminizip-dev uuid-dev \
        libasound2-dev libgles-dev libegl-dev \
    && rm -rf /var/lib/apt/lists/* \
    && update-alternatives --install /usr/bin/gcc gcc /usr/bin/gcc-10 100 \
    && update-alternatives --install /usr/bin/g++ g++ /usr/bin/g++-10 100 \
    && update-alternatives --install /usr/bin/cc cc /usr/bin/gcc-10 100 \
    && update-alternatives --install /usr/bin/c++ c++ /usr/bin/g++-10 100

# Endless Sky needs CMake >= 3.21 (focal ships 3.16).
RUN pip3 install --no-cache-dir "cmake==3.31.6"

ARG JOBS=6
WORKDIR /tmp/deps

# SDL2: only headers and an import library to link against. At run time each firmware's own libSDL2-2.0.so.0 is used.
# 2.0.20 is the version endless-mobile builds for Android, so the game uses no newer API than that. Video backends
# are off: the library is never shipped, only linked against, so it needs no X11/Wayland/KMS headers.
ARG SDL_VERSION=2.0.20
RUN curl -fsSL https://github.com/libsdl-org/SDL/releases/download/release-${SDL_VERSION}/SDL2-${SDL_VERSION}.tar.gz | tar xz \
    && cmake -S SDL2-${SDL_VERSION} -B sdl-build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
         -DSDL_SHARED=ON -DSDL_STATIC=OFF -DSDL_TEST=OFF -DSDL_X11=OFF -DSDL_WAYLAND=OFF -DSDL_KMSDRM=OFF \
    && cmake --build sdl-build -j${JOBS} && cmake --install sdl-build \
    && rm -rf SDL2-${SDL_VERSION} sdl-build

# OpenAL Soft, static. Backends are loaded at run time (ALSA here; PulseAudio/PipeWire where present) and SDL2 as a
# fallback, so audio goes through whatever the firmware provides.
ARG OPENAL_VERSION=1.23.1
RUN curl -fsSL https://github.com/kcat/openal-soft/archive/refs/tags/${OPENAL_VERSION}.tar.gz | tar xz \
    && cmake -S openal-soft-${OPENAL_VERSION} -B openal-build -G Ninja -DCMAKE_BUILD_TYPE=Release \
         -DCMAKE_INSTALL_PREFIX=/usr/local -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DLIBTYPE=STATIC \
         -DALSOFT_UTILS=OFF -DALSOFT_EXAMPLES=OFF -DALSOFT_INSTALL_EXAMPLES=OFF -DALSOFT_INSTALL_UTILS=OFF \
         -DALSOFT_BACKEND_SDL2=ON -DALSOFT_REQUIRE_ALSA=ON -DALSOFT_BACKEND_WAVE=OFF \
    && cmake --build openal-build -j${JOBS} && cmake --install openal-build \
    && rm -rf openal-soft-${OPENAL_VERSION} openal-build

# libavif, static and without codecs: Endless Sky requires the library, but no image in the game is AVIF.
# libavif installs its CMake config (which the game's find_package needs) only for shared or vcpkg builds; setting
# VCPKG_TARGET_TRIPLET changes nothing else in libavif 1.0.4.
ARG AVIF_VERSION=1.0.4
RUN curl -fsSL https://github.com/AOMediaCodec/libavif/archive/refs/tags/v${AVIF_VERSION}.tar.gz | tar xz \
    && cmake -S libavif-${AVIF_VERSION} -B avif-build -G Ninja -DCMAKE_BUILD_TYPE=Release \
         -DCMAKE_INSTALL_PREFIX=/usr/local -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DBUILD_SHARED_LIBS=OFF \
         -DAVIF_BUILD_APPS=OFF -DAVIF_BUILD_TESTS=OFF -DVCPKG_TARGET_TRIPLET=arm64-linux \
    && cmake --build avif-build -j${JOBS} && cmake --install avif-build \
    && rm -rf libavif-${AVIF_VERSION} avif-build

# Leave only the static archives of the bundled libraries, so the linker can't pick their shared versions.
RUN cd /usr/lib/aarch64-linux-gnu \
    && rm -f libz.so libpng.so libpng16.so libjpeg.so libmad.so libFLAC.so libFLAC++.so libogg.so libminizip.so libuuid.so

# The sources are mounted from the host with another owner; let git (`git describe` in CMake) read them.
RUN git config --system --add safe.directory '*'

WORKDIR /work
