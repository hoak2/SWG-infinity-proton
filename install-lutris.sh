#!/usr/bin/env bash
set -euo pipefail

readonly RUNNER_VERSION="GE-Proton10-34"
readonly LUTRIS_FLATPAK_ID="net.lutris.Lutris"
readonly CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/swg-infinity/lutris-downloads"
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
readonly WEBVIEW2="$CACHE_DIR/MicrosoftEdgeWebView2Setup.exe"
download_cached "Infinity-Launcher-Setup.exe" \
  "https://updater.swginfinity.com/api/v2/launcher/download"
download_cached "MicrosoftEdgeWebView2Setup.exe" \
  "https://go.microsoft.com/fwlink/p/?LinkId=2124703"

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

readonly WEBVIEW2_PREFIX_FILE="$PREFIX/drive_c/MicrosoftEdgeWebView2Setup.exe"
cp "$WEBVIEW2" "$WEBVIEW2_PREFIX_FILE"

readonly INSTALLER_FILE="$INSTALLER_DIR/swg-infinity-lutris-installer.yml"
if [ -L "$INSTALLER_FILE" ]; then
  echo "Refusing to overwrite symlink: $INSTALLER_FILE" >&2
  exit 1
fi

cat > "$INSTALLER_FILE" <<'LUTRIS_YAML'
name: "SWG Infinity"
game_slug: swg-infinity
version: "0.2.5"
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
  installer:
    - execute:
        file: /usr/bin/true
        disable_runtime: true
    - task:
        name: winetricks
        app: "--gui"
        prefix: "$GAMEDIR"
        arch: win64
        silent: false
        description: "In Winetricks, run the WebView2 Evergreen Bootstrapper."
LUTRIS_YAML

echo "Adding SWG Infinity to Lutris with $RUNNER_VERSION."
echo "When Lutris asks for the install directory, select this exact path: $PREFIX"
echo "In Winetricks, choose the default prefix, then 'Run an arbitrary executable' and select:"
echo "  C:\\MicrosoftEdgeWebView2Setup.exe"
"${LUTRIS_COMMAND[@]}" --install "$INSTALLER_FILE"
