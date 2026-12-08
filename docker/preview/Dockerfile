# Preview image: runs the aarch64 game binary under Xvfb with Mesa's software GLES (llvmpipe), so panels can be
# screenshotted at any window size on the Mac without the device (PLAN.md Phase 5). Development only: PortMaster's
# screenshots must still be captured on a real device.
FROM ubuntu:22.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
      libsdl2-2.0-0 libgles2 libegl1 libegl-mesa0 libgl1-mesa-dri libgbm1 \
      xvfb xdotool imagemagick x11-utils python3-evdev \
    && rm -rf /var/lib/apt/lists/*
