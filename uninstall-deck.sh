#!/usr/bin/env bash
set -euo pipefail

readonly BUILD_NAME="SWG-Proton-1-test1"
if [ -d "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam/compatibilitytools.d/$BUILD_NAME" ]; then
  STEAM_TOOL="$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam/compatibilitytools.d/$BUILD_NAME"
elif [ -d "$HOME/.steam/root/compatibilitytools.d/$BUILD_NAME" ]; then
  STEAM_TOOL="$HOME/.steam/root/compatibilitytools.d/$BUILD_NAME"
elif [ -d "$HOME/.local/share/Steam/compatibilitytools.d/$BUILD_NAME" ]; then
  STEAM_TOOL="$HOME/.local/share/Steam/compatibilitytools.d/$BUILD_NAME"
else
  echo "Custom Proton build was not found in a Steam compatibility-tools directory."
  exit 0
fi
timestamp="$(date +%Y%m%d-%H%M%S)"

# Keep the runner recoverable instead of deleting it.
if [ -d "$STEAM_TOOL" ]; then
  mv "$STEAM_TOOL" "$STEAM_TOOL.uninstalled-$timestamp"
fi

echo "SWG-Proton was disabled without deleting its files."
echo "The Steam shortcut, prefix, launcher, WebView2, and game data were preserved."
echo "Steam configuration backups are under ~/.local/share/swg-infinity/backups/."
