#!/bin/sh
# Read-only platform probe for the Endless Sky port (Phase 0 of PLAN.md).
# The default run only reads. --pm also sources PortMaster's control.txt and runs get_controls, as a port does
# (PortMaster may write its own logs). BusyBox-compatible.
#
#   ssh root@<brick-ip> 'sh -s' < probe/probe.sh > docs/logs/brick-probe.txt 2>&1
#   ssh root@<brick-ip> 'sh -s -- --pm' < probe/probe.sh > docs/logs/brick-probe-pm.txt 2>&1   # + PortMaster env

section() { printf '\n===== %s =====\n' "$1"; }
LIBDIRS="/lib /lib64 /usr/lib /usr/lib64 /usr/lib/aarch64-linux-gnu /usr/trimui/lib /mnt/SDCARD/.system/lib /mnt/SDCARD/.system/shared/lib"

section "system"
date
uname -a
cat /etc/os-release 2>/dev/null || cat /etc/issue 2>/dev/null
echo "PATH=$PATH"
echo "LD_LIBRARY_PATH=$LD_LIBRARY_PATH"
id
ls -d /mnt/SDCARD/.system /mnt/SDCARD/.tmp_update /mnt/SDCARD/Emus /mnt/SDCARD/Roms /usr/trimui /userdata /roms /opt/muos /mnt/mmc 2>/dev/null

section "cpu"
grep -E 'processor|CPU part|Features' /proc/cpuinfo | sort | uniq -c
nproc 2>/dev/null
for f in /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor /sys/devices/system/cpu/cpu0/cpufreq/scaling_max_freq /sys/devices/system/cpu/cpu0/cpufreq/scaling_available_frequencies; do
  [ -f "$f" ] && echo "$f: $(cat "$f")"
done

section "memory"
free -m 2>/dev/null
grep -E 'MemTotal|MemFree|MemAvailable|Cached|SwapTotal|SwapFree|CmaTotal|CmaFree' /proc/meminfo
cat /proc/swaps
ls /sys/block 2>/dev/null | grep zram && cat /sys/block/zram0/disksize 2>/dev/null
cat /proc/sys/vm/overcommit_memory /proc/sys/vm/swappiness 2>/dev/null

section "storage"
df -h 2>/dev/null
mount | grep -E 'SDCARD|mmc|roms|userdata' 2>/dev/null

section "gpu / display"
ls -la /dev/dri /dev/pvr* /dev/fb* /dev/mali* /dev/galcore 2>/dev/null
cat /sys/class/graphics/fb0/virtual_size /sys/class/graphics/fb0/bits_per_pixel 2>/dev/null
cat /proc/driver/pvr/version 2>/dev/null || cat /sys/kernel/debug/pvr/version 2>/dev/null
dmesg 2>/dev/null | grep -i -E 'pvr|rogue|gpu|powervr' | tail -10

section "glibc"
ls -la /lib/ld-linux-aarch64.so.1 /lib/libc.so.6 /lib/libc-* 2>/dev/null
/lib/libc.so.6 2>/dev/null | head -1

section "libstdc++ (GLIBCXX / CXXABI max)"
for d in $LIBDIRS; do
  for f in "$d"/libstdc++.so.6*; do
    [ -f "$f" ] || continue
    echo "$f -> $(readlink -f "$f" 2>/dev/null)"
    # BusyBox: no version sort, and an in-shell `grep -q` closes stdout. Test each version (GCC 9..13 = GLIBCXX 3.4.26..3.4.31)
    for v in 26 27 28 29 30 31; do grep -a "GLIBCXX_3.4.$v" "$f" >/dev/null 2>&1 && echo "  GLIBCXX_3.4.$v"; done
    for v in 11 12 13 14; do grep -a "CXXABI_1.3.$v" "$f" >/dev/null 2>&1 && echo "  CXXABI_1.3.$v"; done
  done
done
for d in $LIBDIRS; do
  for f in "$d"/libgcc_s.so.1; do [ -f "$f" ] && { echo "$f"; grep -a -o 'GCC_[0-9.]*' "$f" | sort -u | tail -2; }; done
done

section "libraries Endless Sky needs (present? version?)"
for pat in 'libSDL2*' 'libEGL*' 'libGLESv2*' 'libGLESv1*' 'libOpenGL*' 'libGLdispatch*' 'libGL.so*' 'libgbm*' 'libdrm*' \
           'libwayland*' 'libopenal*' 'libpng*' 'libjpeg*' 'libmad*' 'libFLAC*' 'libminizip*' 'libz.so*' 'libuuid*' \
           'libavif*' 'libasound*' 'libpulse*' 'libudev*'; do
  for d in $LIBDIRS; do
    for f in $d/$pat; do [ -e "$f" ] && ls -la "$f"; done
  done
done

section "SDL2 version strings"
for d in $LIBDIRS; do
  for f in "$d"/libSDL2-2.0.so.0; do [ -e "$f" ] && echo "$f -> $(readlink -f "$f")"; done
done

section "input devices"
cat /proc/bus/input/devices 2>/dev/null | grep -E '^N:|^H:'
ls -la /dev/input 2>/dev/null

section "audio"
cat /proc/asound/cards 2>/dev/null
ls /dev/snd 2>/dev/null
pidof pulseaudio pipewire 2>/dev/null && echo "sound server running"

section "PortMaster install"
for d in /mnt/SDCARD/Emus/shared/PortMaster /mnt/SDCARD/Apps/PortMaster/PortMaster /mnt/SDCARD/Apps/PortMaster /opt/system/Tools/PortMaster /opt/tools/PortMaster \
         "$HOME/.local/share/PortMaster" /roms/ports/PortMaster /mnt/SDCARD/Roms/PORTS/PortMaster /mnt/SDCARD/Data/ports/PortMaster; do
  [ -d "$d" ] && { echo "found: $d"; ls "$d" | head -40; }
done
find / /mnt/SDCARD -maxdepth 6 -name control.txt -path '*PortMaster*' 2>/dev/null | head -5
find /mnt/SDCARD -maxdepth 4 -name 'gptokeyb2*' 2>/dev/null | head -5
find /mnt/SDCARD -maxdepth 3 -iname '*.sh' -path '*orts*' 2>/dev/null | head -10

if [ "$1" = "--pm" ]; then
  section "PortMaster environment (control.txt + get_controls)"
  CTRL=""
  for c in /mnt/SDCARD/Emus/shared/PortMaster/control.txt /mnt/SDCARD/Apps/PortMaster/PortMaster/control.txt \
           /opt/system/Tools/PortMaster/control.txt /opt/tools/PortMaster/control.txt \
           "$HOME/.local/share/PortMaster/control.txt" /roms/ports/PortMaster/control.txt; do
    [ -f "$c" ] && { CTRL="$c"; break; }
  done
  [ -n "$CTRL" ] || CTRL=$(find / /mnt/SDCARD -maxdepth 6 -name control.txt -path '*PortMaster*' 2>/dev/null | head -1)
  if [ -n "$CTRL" ]; then
    # control.txt is bash, and on some firmwares it swallows stdout: run it in bash and write to a file.
    OUT=/tmp/es-probe-pm.txt
    CONTROLFOLDER=$(dirname "$CTRL") OUT=$OUT bash -c '
      controlfolder=$CONTROLFOLDER
      source "$controlfolder/control.txt"
      [ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
      get_controls
      { for v in CFW_NAME CFW_VERSION DEVICE_NAME DEVICE_ARCH DEVICE_CPU DEVICE_RAM DISPLAY_WIDTH DISPLAY_HEIGHT \
                 ASPECT_X ASPECT_Y ANALOG_STICKS ESUDO GPTOKEYB GPTOKEYB2 directory controlfolder LD_LIBRARY_PATH \
                 SDL_GAMECONTROLLERCONFIG_FILE; do
          echo "$v=${!v}"
        done
        echo "sdl_controllerconfig=$sdl_controllerconfig"
        for f in "$controlfolder"/device_info_*.env; do [ -f "$f" ] && { echo "--- $f"; cat "$f"; }; done
      } > "$OUT" 2>&1' >/dev/null 2>&1
    cat "$OUT" 2>/dev/null || echo "no output from control.txt"
    rm -f "$OUT"
  else
    echo "control.txt not found"
  fi
fi

section "done"
