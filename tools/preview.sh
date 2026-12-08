#!/bin/sh
# Run the aarch64 game binary headless (Xvfb + Mesa llvmpipe, image endlesssky-preview:jammy from docker/preview) and
# take screenshots after a scripted sequence of key presses. Development only (PLAN.md Phase 5): PortMaster's
# screenshots must be captured on a real device.
#
#   tools/preview.sh [-s WxH] [-z ZOOM] [-c CONFDIR] NAME [STEP ...]
#
# A STEP is either `key:<xdotool key>` (e.g. key:p, key:Escape), `click:X,Y` (window pixels), `wheel:N` (scroll N notches
# down, negative: up), `wait:SECONDS` or
# `shot:NAME` (saves $WORK/preview/shots/NAME.png). The game starts with a fresh config unless -c names a config
# directory under $WORK (kept between runs, so a saved pilot can be reused). -z sets the UI zoom (default: the game's).
set -eu
WORK=${WORK:-$HOME/dev/endlesssky-port}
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
[ $# -ge 1 ] || { sed -n '2,10p' "$0"; exit 2; }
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
docker run --rm -v "$WORK":"$WORK" -e WORK="$WORK" -e W="$W" -e H="$H" -e CONF="$CONF" -e STEPS="$STEPS" \
	-e NAME="$NAME" -e ES_ONSCREEN_KEYBOARD="${ES_ONSCREEN_KEYBOARD:-}" endlesssky-preview:jammy sh -c '
	GAME="$WORK/out/endlesssky/endlesssky"
	Xvfb :1 -screen 0 "${W}x${H}x24" >/dev/null 2>&1 &
	export DISPLAY=:1 SDL_VIDEO_X11_FORCE_EGL=1 LIBGL_ALWAYS_SOFTWARE=1
	sleep 1
	"$GAME/endlesssky.aarch64" --resources "$GAME/gamedata" --config "$CONF" > "$WORK/preview/$NAME.log" 2>&1 &
	PID=$!
	# Wait for the window, then make it fill the virtual screen.
	for i in $(seq 1 120); do WIN=$(xdotool search --name "Endless Sky" 2>/dev/null | head -1); [ -n "$WIN" ] && break; sleep 1; done
	[ -n "$WIN" ] || { echo "no window"; tail -20 "$WORK/preview/$NAME.log"; exit 1; }
	xdotool windowmove "$WIN" 0 0 windowsize "$WIN" "$W" "$H" 2>/dev/null || true
	sleep 2
	for step in $STEPS; do
		case $step in
			key:*) xdotool key --window "$WIN" "${step#key:}"; sleep 1 ;;
			click:*) xy=${step#click:}; xdotool mousemove --window "$WIN" "${xy%,*}" "${xy#*,}" click 1; sleep 1 ;;
			wheel:*) n=${step#wheel:}; b=5; [ "$n" -lt 0 ] && { b=4; n=$((-n)); }
				xdotool mousemove --window "$WIN" $((W / 2)) $((H / 2)) click --repeat "$n" --delay 50 "$b"; sleep 1 ;;
			wait:*) sleep "${step#wait:}" ;;
			shot:*) import -window root "$WORK/preview/shots/${step#shot:}.png"; echo "shot ${step#shot:}" ;;
		esac
	done
	kill $PID 2>/dev/null; wait $PID 2>/dev/null || true
'
