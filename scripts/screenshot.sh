#!/usr/bin/env bash
# ============================================================
# SCREENSHOT UTILITY
# Usage:
#   screenshot.sh screen     — full screen
#   screenshot.sh output    — active monitor
#   screenshot.sh area      — selection area
#   screenshot.sh window    — active window
# ============================================================

DIR="$HOME/Pictures/Screenshots"
mkdir -p "$DIR"
FILE="$DIR/$(date +'%Y-%m-%d_%H-%M-%S').png"

case "${1:-screen}" in
    screen)
        grimblast save output "$FILE"
        ;;
    output)
        grimblast save output "$FILE"
        ;;
    area)
        grimblast save area "$FILE"
        ;;
    window)
        grimblast save window "$FILE"
        ;;
    copy-screen)
        grimblast copy screen
        exit 0
        ;;
    copy-area)
        grimblast copy area
        exit 0
        ;;
    *)
        echo "Usage: screenshot.sh {screen|output|area|window}"
        exit 1
        ;;
esac

# Notify
if [[ -f "$FILE" ]]; then
    dunstify -a "Screenshot" -i "$FILE" "Screenshot saved" "$FILE"
    echo "Saved: $FILE"
else
    dunstify -a "Screenshot" -u critical "Screenshot cancelled"
    echo "Screenshot cancelled"
fi
