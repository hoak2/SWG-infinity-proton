#!/usr/bin/env bash
set -euo pipefail

readonly BUILD_NAME="SWG-Proton-1-test1"
readonly APP_ID="3680833707"
readonly INSTALLER_URL="https://updater.swginfinity.com/api/v2/launcher/download"

usage() {
  echo "Usage: $0 RUNNER.tar.xz WEBVIEW2.zip STEAM_SHORTCUT_HELPER.py" >&2
  exit 2
}

[ "$#" -eq 3 ] || usage
ARCHIVE="$(realpath "$1")"
WEBVIEW_ZIP="$(realpath "$2")"
SHORTCUT_HELPER="$(realpath "$3")"
test -f "$ARCHIVE"
test -f "$WEBVIEW_ZIP"
test -f "$SHORTCUT_HELPER"
command -v curl >/dev/null
command -v python3 >/dev/null

detect_steam() {
  local root
  for root in \
    "$HOME/.steam/root" \
    "$HOME/.local/share/Steam" \
    "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam"; do
    if [ -f "$(readlink -f "$root" 2>/dev/null || printf '%s' "$root")/config/config.vdf" ]; then
      STEAM_ROOT="$(readlink -f "$root")"
      if [[ "$root" == "$HOME/.var/app/"* ]]; then
        STEAM_COMMAND=(flatpak run com.valvesoftware.Steam)
      else
        STEAM_COMMAND=(steam)
      fi
      return 0
    fi
  done

  if command -v flatpak >/dev/null && flatpak info com.valvesoftware.Steam >/dev/null 2>&1; then
    root="$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam"
    if [ -f "$root/config/config.vdf" ]; then
      STEAM_ROOT="$root"
      STEAM_COMMAND=(flatpak run com.valvesoftware.Steam)
      return 0
    fi
  fi
  return 1
}

STEAM_COMMAND=()
detect_steam || {
  echo "Steam installation was not found." >&2
  echo "Install Steam through Fedora RPM Fusion or Flatpak, start it once, then rerun this installer." >&2
  exit 1
}

steam_is_running() {
  pgrep -x steam >/dev/null 2>&1 ||
    pgrep -x steamwebhelper >/dev/null 2>&1 ||
    pgrep -f '(^|[[:space:]])flatpak([[:space:]].*)?[[:space:]]com\.valvesoftware\.Steam([[:space:]]|$)' >/dev/null 2>&1
}

start_steam() {
  local log="$STATE_DIR/steam.log"
  mkdir -p "$STATE_DIR"
  nohup "${STEAM_COMMAND[@]}" -silent >"$log" 2>&1 &
  for _ in $(seq 1 30); do
    steam_is_running && return 0
    sleep 1
  done
  echo "Steam did not start. Startup log:" >&2
  cat "$log" >&2 || true
  return 1
}

STEAM_TOOLS="$STEAM_ROOT/compatibilitytools.d"
TOOL_DIR="$STEAM_TOOLS/$BUILD_NAME"
COMPAT_DIR="$STEAM_ROOT/steamapps/compatdata/$APP_ID"
WEBVIEW_DIR="$HOME/.local/share/swg-infinity/webview2-fixed"
STATE_DIR="$HOME/.local/share/swg-infinity"
CONFIG_VDF="$STEAM_ROOT/config/config.vdf"
timestamp="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$STATE_DIR/backups/$timestamp"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

test -f "$CONFIG_VDF" || { echo "Steam config not found: $CONFIG_VDF" >&2; exit 1; }

if steam_is_running; then
  echo "Stopping Steam before updating its shortcut database..."
  "${STEAM_COMMAND[@]}" -shutdown >/dev/null 2>&1 || true
  for _ in $(seq 1 30); do
    steam_is_running || break
    sleep 1
  done
  steam_is_running && {
    echo "Steam is still running. Exit Steam completely and rerun the installer." >&2
    exit 1
  }
fi

mkdir -p "$STEAM_TOOLS" "$STATE_DIR" "$BACKUP_DIR"
tar -C "$tmp" -xJf "$ARCHIVE"
test -f "$tmp/$BUILD_NAME/compatibilitytool.vdf"
test -x "$tmp/$BUILD_NAME/proton"
if [ -e "$TOOL_DIR" ]; then
  mv "$TOOL_DIR" "$TOOL_DIR.backup-$timestamp"
fi
mv "$tmp/$BUILD_NAME" "$TOOL_DIR"

mkdir -p "$WEBVIEW_DIR"
python3 -m zipfile -e "$WEBVIEW_ZIP" "$WEBVIEW_DIR"
test -f "$WEBVIEW_DIR/msedgewebview2.exe"

installer="$STATE_DIR/Infinity-Launcher-Setup.exe"
if [ -s "$installer" ]; then
  echo "Checking cached Infinity Launcher setup..."
  curl -fL -z "$installer" "$INSTALLER_URL" -o "$installer"
else
  curl -fL "$INSTALLER_URL" -o "$installer"
fi
test -s "$installer"

if [ -n "${STEAM_USER_ID:-}" ]; then
  USERDATA_DIR="$STEAM_ROOT/userdata/$STEAM_USER_ID"
  test -d "$USERDATA_DIR" || { echo "Unknown STEAM_USER_ID: $STEAM_USER_ID" >&2; exit 1; }
else
  USERDATA_DIR="$(find "$STEAM_ROOT/userdata" -mindepth 1 -maxdepth 1 -type d \
    -printf '%T@ %p\n' | sort -nr | head -1 | cut -d' ' -f2-)"
fi
test -n "$USERDATA_DIR"
SHORTCUTS_VDF="$USERDATA_DIR/config/shortcuts.vdf"

wine_webview="Z:$(printf '%s' "$WEBVIEW_DIR" | sed 's|/|\\|g')"
# Fedora/KDE Plasma normally starts Steam under XWayland. Keep WAYLAND_DISPLAY
# empty as a stable Proton/WebView2 fallback; the Deck-only Gamescope variable
# is intentionally not used on desktops.
launch_options="WAYLAND_DISPLAY= WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS=\"--disable-gpu --disable-gpu-compositing --disable-features=Vulkan\" WEBVIEW2_BROWSER_EXECUTABLE_FOLDER=\"$wine_webview\" WINEDLLOVERRIDES=\"mscoree,mshtml=\" %command%"
installer_options="WAYLAND_DISPLAY= %command% /D=C:\\SWGInfinity"

python3 "$SHORTCUT_HELPER" \
  "$SHORTCUTS_VDF" \
  "$CONFIG_VDF" \
  "$BACKUP_DIR" \
  "$APP_ID" \
  "$BUILD_NAME" \
  "$installer" \
  "$STATE_DIR" \
  "$installer_options"

echo "Starting the Infinity Launcher setup through Steam and $BUILD_NAME..."
start_steam || exit 1
sleep 3
"${STEAM_COMMAND[@]}" "steam://rungameid/$APP_ID" >/dev/null 2>&1 || true
echo
echo "Finish the Infinity Launcher setup window and close it."
read -r -p "Then return here and press Enter to finalize the Steam shortcut... "

"${STEAM_COMMAND[@]}" -shutdown >/dev/null 2>&1 || true
for _ in $(seq 1 30); do
  steam_is_running || break
  sleep 1
done
steam_is_running && {
  echo "Steam is still running. Exit Steam completely and rerun the installer." >&2
  exit 1
}

launcher="$COMPAT_DIR/pfx/drive_c/SWGInfinity/infinity-launcher.exe"
if [ ! -f "$launcher" ]; then
  launcher="$(find "$COMPAT_DIR/pfx/drive_c" -type f -iname 'infinity-launcher.exe' -print -quit 2>/dev/null || true)"
fi
if [ -z "$launcher" ] || [ ! -f "$launcher" ]; then
  echo "infinity-launcher.exe was not found in the Steam prefix." >&2
  echo "Run the SWG Infinity shortcut again, complete setup, then rerun this installer." >&2
  exit 1
fi

launcher_dir="$(dirname "$launcher")"
client_dir="$launcher_dir"
client_exe="$(find "$launcher_dir" -type f \( -iname 'swgclient_r.exe' -o -iname 'swgclient.exe' \) -print -quit)"
if [ -n "$client_exe" ]; then
  client_dir="$(dirname "$client_exe")"
fi
client_config="$client_dir/client.cfg"
if [ -f "$client_config" ]; then
  cp -a "$client_config" "$BACKUP_DIR/client.cfg"
fi
python3 - "$client_config" <<'PY'
from pathlib import Path
import re
import sys

path = Path(sys.argv[1])
if path.exists():
    with path.open(encoding="utf-8", errors="surrogateescape", newline="") as config:
        text = config.read()
else:
    text = ""
lines = text.splitlines(keepends=True)
newline = "\r\n" if "\r\n" in text else "\n"
section_start = None
section_end = None

for index, line in enumerate(lines):
    match = re.match(r"\s*\[([^]]+)\]", line)
    if match:
        if section_start is not None:
            section_end = index
            break
        if match.group(1).casefold() == "sharedfoundation":
            section_start = index

if section_start is None:
    if lines and not lines[-1].endswith(("\n", "\r")):
        lines[-1] += newline
    lines.extend(["[SharedFoundation]" + newline, "\twindowed=false" + newline])
else:
    if section_end is None:
        section_end = len(lines)
    setting = re.compile(r"(?<![\w])windowed\s*=\s*(?:true|false|[01])", re.IGNORECASE)
    found = False
    for index in range(section_start + 1, section_end):
        if re.match(r"\s*\[", lines[index]):
            break
        if setting.search(lines[index]):
            lines[index] = setting.sub("windowed=false", lines[index])
            found = True
    if not found:
        if section_end and not lines[section_end - 1].endswith(("\n", "\r")):
            lines[section_end - 1] += newline
        lines.insert(section_end, "\twindowed=false" + newline)

path.write_text("".join(lines), encoding="utf-8", errors="surrogateescape", newline="")
PY
echo "Configured SWG game client for fullscreen: $client_config"

python3 "$SHORTCUT_HELPER" \
  "$SHORTCUTS_VDF" \
  "$CONFIG_VDF" \
  "$BACKUP_DIR" \
  "$APP_ID" \
  "$BUILD_NAME" \
  "$launcher" \
  "$launcher_dir" \
  "$launch_options"

start_steam || exit 1

cat <<EOF
Installed runner: $TOOL_DIR
Installed WebView2: $WEBVIEW_DIR
Installed launcher: $launcher
Steam shortcut: SWG Infinity (appid $APP_ID)
Steam backups: $BACKUP_DIR

The SWG Infinity shortcut now targets the installed launcher and is mapped to
$BUILD_NAME. Open it and let Infinity Launcher download the game data.
EOF
