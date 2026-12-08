#!/bin/sh
# Run the aarch64 game binary headless (Xvfb + Mesa llvmpipe, image endlesssky-preview:jammy from docker/preview),
# drive it with a virtual game controller only (tools/vpad.py, through the Colima VM's /dev/uinput) and take
# screenshots. Development only (PLAN.md Phase 5): PortMaster's screenshots must be captured on a real device.
#
# Owner's rule (2026-12-08): no mouse and no keyboard in tests. The game must be fully playable with the pad.
#
#   tools/preview.sh [-s WxH] [-z ZOOM] [-c CONFDIR] NAME [STEP ...]
#
# STEPs:
#   pad:BUTTON[:SECONDS]       press a button: a b x y lb rb back start ls rs f1 f2 up down left right (D-Pad)
#   stick:AXIS:VALUE[:SECONDS] push a stick or trigger: lx ly rx ry (-1..1, ly/ry -1 = up), lt rt (0..1)
#   down:BUTTON / up:BUTTON    hold a button down / let it go (e.g. L1 + stick for the radial menu)
#   wait:SECONDS
#   shot:NAME                  saves $WORK/preview/shots/NAME.png
#   usr1                       sends SIGUSR1: the game saves its next frame as CONFDIR/screenshot-N.bmp
#
# The game starts with a fresh config unless -c names a config directory under $WORK (kept between runs, so a
# saved pilot can be reused). -z sets the UI zoom (default: the game's).
set -eu
WORK=${WORK:-$HOME/dev/endlesssky-port}
TOOLS=$(cd "$(dirname "$0")" && pwd)
SIZE=1024x768
ZOOM=
CONF=
while getopts s:z:c: opt; do
	case $opt in
		s) SIZE=$OPTARG ;;
		z) ZOOM=$OPTARG ;;
		c) CONF=$OPTARG ;;
		*) exit 2 ;;
	esac
done
shift $((OPTIND - 1))
[ $# -ge 1 ] || { sed -n '2,19p' "$0"; exit 2; }
NAME=$1; shift

mkdir -p "$WORK/preview/shots"
if [ -z "$CONF" ]; then
	CONF="$WORK/preview/conf-$NAME"
	rm -rf "$CONF"
fi
mkdir -p "$CONF"
# Only the zoom is forced (with -z); everything else keeps its saved value or the default.
if [ -n "$ZOOM" ] && [ -f "$CONF/preferences.txt" ]; then
	sed -i.bak '/^zoom /d' "$CONF/preferences.txt" && rm -f "$CONF/preferences.txt.bak"
fi
[ -z "$ZOOM" ] || echo "zoom $ZOOM" >> "$CONF/preferences.txt"

W=${SIZE%x*}
H=${SIZE#*x}
STEPS=$*
# Containers only see $HOME through Colima; the repo may live elsewhere, so copy the pad emulator.
cp "$TOOLS/vpad.py" "$WORK/preview/vpad.py"
docker run --rm --privileged -v /dev/input:/dev/input --device /dev/uinput -v "$WORK":"$WORK" \
	-e WORK="$WORK" -e W="$W" -e H="$H" -e CONF="$CONF" -e STEPS="$STEPS" -e NAME="$NAME" \
	endlesssky-preview:jammy sh -c '
	GAME="$WORK/out/endlesssky/endlesssky"
	FIFO=/tmp/vpad.fifo
	mkfifo "$FIFO"
	python3 "$WORK/preview/vpad.py" "$FIFO" > "$WORK/preview/$NAME.vpad.log" 2>&1 &
	sleep 1
	Xvfb :1 -screen 0 "${W}x${H}x24" >/dev/null 2>&1 &
	export DISPLAY=:1 SDL_VIDEO_X11_FORCE_EGL=1 LIBGL_ALWAYS_SOFTWARE=1 SDL_JOYSTICK_DISABLE_UDEV=1 SDL_JOYSTICK_ALLOW_BACKGROUND_EVENTS=1
	sleep 1
	"$GAME/endlesssky.aarch64" --resources "$GAME/gamedata" --config "$CONF" > "$WORK/preview/$NAME.log" 2>&1 &
	PID=$!
	# Wait for the window, then make it fill the virtual screen.
	for i in $(seq 1 120); do WIN=$(xdotool search --name "Endless Sky" 2>/dev/null | head -1); [ -n "$WIN" ] && break; sleep 1; done
	[ -n "$WIN" ] || { echo "no window"; tail -20 "$WORK/preview/$NAME.log"; exit 1; }
	xdotool windowmove "$WIN" 0 0 windowsize "$WIN" "$W" "$H" 2>/dev/null || true
	sleep 2
	exec 3>"$FIFO"
	for step in $STEPS; do
		case $step in
			pad:*) rest=${step#pad:}; b=${rest%%:*}; t=0.1; [ "$rest" != "$b" ] && t=${rest#*:}
				echo "press $b $t" >&3; sleep 0.6 ;;
			stick:*) rest=${step#stick:}; a=${rest%%:*}; rest=${rest#*:}; v=${rest%%:*}; t=0.3
				[ "$rest" != "$v" ] && t=${rest#*:}
				echo "axis $a $v $t" >&3; sleep 0.6 ;;
			down:*|up:*) echo "${step%%:*} ${step#*:}" >&3; sleep 0.6 ;;
			wait:*) sleep "${step#wait:}" ;;
			usr1) kill -USR1 $PID; sleep 1 ;;
			shot:*) sleep 0.4; import -window root "$WORK/preview/shots/${step#shot:}.png"; echo "shot ${step#shot:}" ;;
			*) echo "unknown step $step (mouse and keyboard steps are not allowed)"; exit 2 ;;
		esac
	done
	echo quit >&3
	kill $PID 2>/dev/null; wait $PID 2>/dev/null || true
'
