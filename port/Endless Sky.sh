#!/bin/bash

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source $controlfolder/control.txt
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR="/$directory/ports/endlesssky"
BINARY="endlesssky.${DEVICE_ARCH}"

cd "$GAMEDIR"
> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

# First start: the game data ships as .tar.gz parts (PortMaster's file-count and file-size limits), extracted one
# by one so that the message shows the progress.
ARCHIVE_PARTS=(gamedata.[0-9][0-9].tar.gz)
if [ -f "${ARCHIVE_PARTS[0]}" ]; then
  for i in "${!ARCHIVE_PARTS[@]}"; do
    pm_message "Extracting game data: $((i * 100 / ${#ARCHIVE_PARTS[@]})) %" --title "First start, please wait"
    if ! (set -o pipefail; gunzip -c "${ARCHIVE_PARTS[$i]}" | tar -xf -); then
      pm_show_error "Could not extract the game data. Check that there is enough free space (about 400 MB), then launch again." --title "Extraction failed"
      exit 1
    fi
  done
  $ESUDO rm -f "${ARCHIVE_PARTS[@]}"
elif [ ! -f "gamedata/credits.txt" ]; then
  pm_show_error "No game data found and gamedata.00.tar.gz is missing. Reinstall the port." --title "Game data missing"
  exit 1
fi

mkdir -p "$GAMEDIR/conf"
export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
$ESUDO chmod +x "$GAMEDIR/$BINARY"

$GPTOKEYB2 "endlesssky" -c "./endlesssky.ini" &
pm_platform_helper "$GAMEDIR/$BINARY"
./$BINARY --resources "$GAMEDIR/gamedata" --config "$GAMEDIR/conf"

pm_finish
