#!/usr/bin/env bash
set -euo pipefail

readonly RUNNER_VERSION="GE-Proton10-34"
readonly LUTRIS_FLATPAK_ID="net.lutris.Lutris"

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

mkdir -p "$INSTALLER_DIR"
readonly INSTALLER_FILE="$INSTALLER_DIR/swg-infinity-lutris-installer.yml"
if [ -L "$INSTALLER_FILE" ]; then
  echo "Refusing to overwrite symlink: $INSTALLER_FILE" >&2
  exit 1
fi

cat > "$INSTALLER_FILE" <<'LUTRIS_YAML'
name: "SWG Infinity"
game_slug: swg-infinity
version: "community-setup"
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
  files:
    - launcher:
        url: https://updater.swginfinity.com/api/v2/launcher/download
        filename: Infinity-Launcher-Setup.exe
    - webview2:
        url: https://go.microsoft.com/fwlink/p/?LinkId=2124703
        filename: MicrosoftEdgeWebView2Setup.exe
  installer:
    - task:
        name: create_prefix
        prefix: "$GAMEDIR"
        arch: win64
    - task:
        name: wineexec
        executable: launcher
        prefix: "$GAMEDIR"
        arch: win64
        description: "Complete the SWG Infinity Launcher setup."
    - task:
        name: wineexec
        executable: webview2
        prefix: "$GAMEDIR"
        arch: win64
        description: "Install the Microsoft WebView2 Evergreen Runtime."
LUTRIS_YAML

echo "Starting the Lutris installer."
echo "Choose an install directory when Lutris prompts; that directory is also the Wine prefix."
"${LUTRIS_COMMAND[@]}" --install "$INSTALLER_FILE"
