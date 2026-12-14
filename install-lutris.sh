#!/usr/bin/env bash
set -euo pipefail

readonly RUNNER_VERSION="GE-Proton10-34"
readonly LUTRIS_FLATPAK_ID="net.lutris.Lutris"
readonly CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/swg-infinity/lutris-downloads"
readonly WEBVIEW2_NAME="WebView2-Fixed-151.0.4129.107-x64.zip"
readonly WEBVIEW2_SHA256="7e6369c3341f941ccc062d2322f4f5afe43dbf5bb61a456765656afe65b14f1a"
readonly RELEASE_API="https://api.github.com/repos/Einharr/SWG-infinity-proton/releases/latest"
readonly WINE_COMMAND="${WINE_COMMAND:-wine}"
PREFIX="${SWG_LUTRIS_PREFIX:-$HOME/Games/swg-infinity}"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

if ! command -v "$WINE_COMMAND" >/dev/null 2>&1; then
  echo "System Wine was not found. Install Wine and rerun this script." >&2
  exit 1
fi
command -v curl >/dev/null 2>&1 || {
  echo "curl was not found. Install curl and rerun this script." >&2
  exit 1
}
command -v python3 >/dev/null 2>&1 || {
  echo "python3 was not found. Install Python 3 and rerun this script." >&2
  exit 1
}
command -v sha256sum >/dev/null 2>&1 || {
  echo "sha256sum was not found. Install coreutils and rerun this script." >&2
  exit 1
}

if command -v lutris >/dev/null 2>&1; then
  LUTRIS_COMMAND=(lutris)
  INSTALLER_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/swg-infinity"
elif command -v flatpak >/dev/null 2>&1 &&
     flatpak info "$LUTRIS_FLATPAK_ID" >/dev/null 2>&1; then
  LUTRIS_COMMAND=(flatpak run "$LUTRIS_FLATPAK_ID")
  INSTALLER_DIR="$HOME/.var/app/$LUTRIS_FLATPAK_ID/data/swg-infinity"
else
  echo "Lutris was not found. Install Lutris (native or Flatpak) and try again." >&2
  exit 1
fi

runner_roots=()
if [ -n "${LUTRIS_WINE_RUNNERS_DIR:-}" ]; then
  runner_roots+=("$LUTRIS_WINE_RUNNERS_DIR")
else
  runner_roots+=(
    "${XDG_DATA_HOME:-$HOME/.local/share}/lutris/runners/wine"
    "$HOME/.var/app/$LUTRIS_FLATPAK_ID/data/lutris/runners/wine"
  )
fi

runner_found=false
for runner_root in "${runner_roots[@]}"; do
  if [ -d "$runner_root" ] &&
     find "$runner_root" -mindepth 1 -maxdepth 1 -type d \
       -iname "$RUNNER_VERSION*" -print -quit | grep -q .; then
    runner_found=true
    break
  fi
done

if [ "$runner_found" != true ]; then
  cat >&2 <<EOF
Lutris runner $RUNNER_VERSION was not found.
Install it with ProtonUp-Qt and select Lutris as the installation target.
If it is installed in a custom directory, set LUTRIS_WINE_RUNNERS_DIR to the
directory containing the $RUNNER_VERSION runner and rerun this script.
EOF
  exit 1
fi

if [ -L "$PREFIX" ]; then
  echo "Refusing to use a symlink as the Wine prefix: $PREFIX" >&2
  exit 1
fi
mkdir -p "$PREFIX"
PREFIX="$(cd "$PREFIX" && pwd -P)"
mkdir -p "$CACHE_DIR" "$INSTALLER_DIR"

download_cached() {
  local name="$1" url="$2" cached="$CACHE_DIR/$1" tmp="$TMP_DIR/$1"
  if [ -L "$cached" ]; then
    echo "Refusing to use a symlink as a cached download: $cached" >&2
    return 1
  fi
  if [ ! -s "$cached" ]; then
    curl --fail --location --silent --show-error "$url" --output "$tmp"
    mv "$tmp" "$cached"
  fi
  python3 - "$cached" <<'PY'
import pathlib, sys
if pathlib.Path(sys.argv[1]).read_bytes()[:2] != b"MZ":
    raise SystemExit(f"Downloaded installer is not a Windows executable: {sys.argv[1]}")
PY
}

readonly LAUNCHER="$CACHE_DIR/Infinity-Launcher-Setup.exe"
readonly WEBVIEW2_ZIP="$CACHE_DIR/$WEBVIEW2_NAME"
download_cached "Infinity-Launcher-Setup.exe" \
  "https://updater.swginfinity.com/api/v2/launcher/download"

if [ -L "$WEBVIEW2_ZIP" ]; then
  echo "Refusing to use a symlink as a cached download: $WEBVIEW2_ZIP" >&2
  exit 1
fi
if [ -f "$WEBVIEW2_ZIP" ] &&
   printf '%s  %s\n' "$WEBVIEW2_SHA256" "$WEBVIEW2_ZIP" |
     sha256sum -c - >/dev/null 2>&1; then
  echo "Using cached WebView2 archive: $WEBVIEW2_ZIP"
else
  release_json="$(curl --fail --location --silent --show-error "$RELEASE_API")"
  webview_asset_url() {
    python3 - "$1" "$release_json" <<'PY'
import json, sys
name, raw = sys.argv[1], sys.argv[2]
for asset in json.loads(raw).get("assets", []):
    if asset.get("name") == name and asset.get("state") == "uploaded":
        print(asset["browser_download_url"])
        raise SystemExit
raise SystemExit(f"release asset not found: {name}")
PY
  }
  tmp_webview="$TMP_DIR/$WEBVIEW2_NAME"
  if asset_url="$(webview_asset_url "$WEBVIEW2_NAME" 2>/dev/null)"; then
    curl --fail --location --silent --show-error "$asset_url" --output "$tmp_webview"
  else
    : > "$tmp_webview"
    for ((part=0; part<6; part++)); do
      part_name="webview.part.$(printf '%02d' "$part")"
      curl --fail --location --silent --show-error \
        "$(webview_asset_url "$part_name")" >> "$tmp_webview"
    done
  fi
  printf '%s  %s\n' "$WEBVIEW2_SHA256" "$tmp_webview" | sha256sum -c -
  mv "$tmp_webview" "$WEBVIEW2_ZIP"
fi

readonly WEBVIEW2_DIR="$PREFIX/webview2-fixed"
mkdir -p "$WEBVIEW2_DIR"
if [ ! -f "$WEBVIEW2_DIR/msedgewebview2.exe" ]; then
  echo "Extracting the bundled WebView2 runtime into the Wine prefix."
  python3 -m zipfile -e "$WEBVIEW2_ZIP" "$WEBVIEW2_DIR"
fi
if [ ! -f "$WEBVIEW2_DIR/msedgewebview2.exe" ]; then
  echo "The WebView2 archive did not contain msedgewebview2.exe." >&2
  exit 1
fi

if [ ! -f "$PREFIX/system.reg" ]; then
  echo "Initializing the Wine prefix with system Wine: $PREFIX"
  WINEPREFIX="$PREFIX" WINEARCH=win64 "$WINE_COMMAND" wineboot -u
fi

readonly LAUNCHER_EXE="$PREFIX/drive_c/SWGInfinity/infinity-launcher.exe"
if [ ! -f "$LAUNCHER_EXE" ]; then
  echo "Starting the SWG Infinity Launcher setup with system Wine."
  echo "Complete the setup window, keeping the installation folder C:\\SWGInfinity."
  WINEPREFIX="$PREFIX" WINEARCH=win64 WINEFSYNC=0 \
    "$WINE_COMMAND" "$LAUNCHER" '/D=C:\SWGInfinity'
else
  echo "Using the existing SWG Infinity Launcher installation."
fi

if [ ! -f "$LAUNCHER_EXE" ]; then
  echo "The launcher was not installed at the expected path: $LAUNCHER_EXE" >&2
  echo "Complete the Launcher setup before rerunning this script." >&2
  exit 1
fi

readonly INSTALLER_FILE="$INSTALLER_DIR/swg-infinity-lutris-installer.yml"
readonly WEBVIEW2_WINE_PATH="Z:$(printf '%s' "$WEBVIEW2_DIR" | sed 's|/|\\|g')"
if [ -L "$INSTALLER_FILE" ]; then
  echo "Refusing to overwrite symlink: $INSTALLER_FILE" >&2
  exit 1
fi

cat > "$INSTALLER_FILE" <<'LUTRIS_YAML'
name: "SWG Infinity"
game_slug: swg-infinity
version: "0.2.4"
slug: swg-infinity-lutris
runner: wine
script:
  game:
    arch: win64
    prefix: "$GAMEDIR"
    exe: "$GAMEDIR/drive_c/SWGInfinity/infinity-launcher.exe"
    working_dir: "$GAMEDIR/drive_c/SWGInfinity"
  wine:
    version: "GE-Proton10-34"
    fsync: false
    MouseWarpOverride: "disable"
  system:
    env:
      WINEFSYNC: "0"
      PROTON_NO_FSYNC: "1"
      WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS: "--disable-gpu --disable-gpu-compositing --disable-features=Vulkan"
      WEBVIEW2_BROWSER_EXECUTABLE_FOLDER: __WEBVIEW2_FOLDER__
      WAYLAND_DISPLAY: ""
      WINEDLLOVERRIDES: "mscoree,mshtml="
  installer:
    - execute:
        file: /usr/bin/true
        disable_runtime: true
LUTRIS_YAML

python3 - "$INSTALLER_FILE" "$WEBVIEW2_WINE_PATH" <<'PY'
import json, pathlib, sys
installer = pathlib.Path(sys.argv[1])
contents = installer.read_text()
contents = contents.replace("__WEBVIEW2_FOLDER__", json.dumps(sys.argv[2]))
installer.write_text(contents)
PY

echo "Adding SWG Infinity to Lutris with $RUNNER_VERSION."
echo "When Lutris asks for the install directory, select this exact path: $PREFIX"
"${LUTRIS_COMMAND[@]}" --install "$INSTALLER_FILE"
