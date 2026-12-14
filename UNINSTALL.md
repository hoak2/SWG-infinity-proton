# Uninstall and clean reinstall

This procedure removes SWG Infinity completely so the installer can be tested
from a clean state.

> [!WARNING]
> This deletes the Proton prefix, installed launcher, downloaded game files,
> local settings, WebView2 runtime, and the custom Proton build. Server-side
> characters are not stored in these directories, but the game will need to be
> downloaded again.

## Remove everything

1. Open Steam on Fedora KDE Plasma or switch a Steam Deck to Desktop Mode.
2. Find **SWG Infinity** in the library.
3. Select **Manage > Remove non-Steam game from your library**.
4. Completely close Steam with **Steam > Exit**.
5. Open Konsole and run:

```bash
rm -rf -- \
  "$HOME/.steam/root/steamapps/compatdata/3680833707" \
  "$HOME/.steam/root/compatibilitytools.d/SWG-Proton-1-test1" \
  "$HOME/.local/share/Steam/steamapps/compatdata/3680833707" \
  "$HOME/.local/share/Steam/compatibilitytools.d/SWG-Proton-1-test1" \
  "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/compatdata/3680833707" \
  "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam/compatibilitytools.d/SWG-Proton-1-test1" \
  "$HOME/.local/share/swg-infinity" \
  "$HOME/.cache/swg-infinity"
```

The paths are deliberately limited to the fixed SWG Infinity shortcut ID,
this repository's compatibility tool, local data, and cached installer assets.

If you created a KDE Plasma fullscreen rule for the Infinity Launcher, remove
it separately in **System Settings > Window Management > Window Rules**. The
rule is stored in your desktop settings, outside the game's install files.

## Install again

Run the current installer:

```bash
bash -c "$(curl -fsSL https://github.com/hoak2/SWG-infinity-proton/raw/refs/heads/main/install.sh)"
```

Complete the official launcher setup using its default `C:\SWGInfinity`
location, close the setup window, return to Konsole, and press Enter. Then
start **SWG Infinity** from the Steam library. Use Gaming Mode on Steam Deck;
on Fedora KDE Plasma, start it from the desktop Steam library.

On Fedora KDE Plasma, the installer uses the native desktop Steam launch
behavior. The Steam Deck-only `ENABLE_GAMESCOPE_WSI=0` workaround is not
applied on desktop systems.

## Remove the separate Lutris installation

The Lutris installer creates a separate Lutris game entry and Wine prefix; the
Steam cleanup commands above do not remove them. In Lutris, remove the
**SWG Infinity** entry and its game files, or remove the install directory you
selected when running `install-lutris.sh`. Do not remove a shared
GE-Proton runner if other Lutris games use it.

## Disable only the custom Proton build

The repository also includes `uninstall-deck.sh`. It only moves the custom
Proton build out of Steam's active compatibility-tools directory. It preserves
the Steam shortcut, Proton prefix, launcher, WebView2 runtime, and game files,
so it is not a clean uninstall.
