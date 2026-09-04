#!/bin/bash
# Sets the desktop picture to one of theme/wallpapers/*.png (Dieter Rams /
# Braun-style, source of theme/palette.md's "Braun" palette). Change
# WALLPAPER below to pick a different one of the 8.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WALLPAPER="$REPO_DIR/theme/wallpapers/BRAUN-01.png"

osascript -e "tell application \"System Events\" to tell every desktop to set picture to \"$WALLPAPER\""
echo "Desktop picture set to $(basename "$WALLPAPER")"
