#!/bin/sh
# Samples free memory, the game's RSS / peak RSS and the CPU frequency every 2 s for 20 minutes.
# Output: /tmp/es-mem.log. Keep it running through an SSH session from the Mac (a detached process dies when the
# session closes):  ssh … 'cat > /tmp/es-mem.sh' < probe/memlog.sh;  ssh … 'sh /tmp/es-mem.sh' </dev/null  (in the
# background), launch the game from Ports, read /tmp/es-mem.log, then stop it and delete both files.
LOG=/tmp/es-mem.log
: > "$LOG"
i=0
while [ $i -lt 600 ]; do
  pid=$(pidof endlesssky.aarch64)
  avail=$(awk '/MemAvailable/ {print $2}' /proc/meminfo)
  freq=$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq)
  maxf=$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_max_freq)
  if [ -n "$pid" ]; then
    rss=$(awk '/VmRSS/ {print $2}' /proc/$pid/status)
    hwm=$(awk '/VmHWM/ {print $2}' /proc/$pid/status)
  else
    rss=-; hwm=-
  fi
  echo "$(date +%T) avail_kB=$avail game_pid=${pid:--} rss_kB=$rss hwm_kB=$hwm cpu_kHz=$freq max_kHz=$maxf" >> "$LOG"
  i=$((i + 1))
  sleep 2
done
