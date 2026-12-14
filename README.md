# SWG Infinity Proton

Fedora KDE Plasma and Steam Deck installer plus custom Proton build for SWG
Infinity, with a separate Lutris installer. The Steam installer installs the
official launcher, WebView2 runtime, Proton runner, and a ready-to-use Steam
shortcut.

**Current project version:** `0.2.6`

See [CHANGELOG.md](CHANGELOG.md) for release changes.

## Install on Fedora 45 with KDE Plasma

Steam must be installed and opened once before running the installer. The
Fedora package is normally provided by RPM Fusion:

```bash
sudo dnf install steam
```

Flatpak Steam is also supported:

```bash
flatpak install flathub com.valvesoftware.Steam
```

Open Konsole and run:

```bash
bash -c "$(curl -fsSL https://github.com/hoak2/SWG-infinity-proton/raw/refs/heads/main/install.sh)"
```

Complete the official setup at its default location, close it, then return to
Konsole and press Enter. Start **SWG Infinity** from the Steam library.
The installer sets the SWG game's `client.cfg` to fullscreen while preserving
its current resolution settings. This does not make the Infinity Launcher
window itself fullscreen.

The installer detects native Steam under `~/.local/share/Steam` and Flatpak
Steam under `~/.var/app/com.valvesoftware.Steam/.local/share/Steam`.
Verified Proton and WebView2 assets are cached under
`~/.cache/swg-infinity`; the launcher setup is reused while it is unchanged.

## Fullscreen launcher window on KDE Plasma

The Infinity Launcher window itself must be put into fullscreen by KDE. To
make the setting persistent:

1. Open the Infinity Launcher and press `Alt+F3`.
2. Select **More Actions > Configure Special Application Settings** (the menu
   may say **Configure Special Window Settings**).
3. Use **Detect Window Properties** and click the Launcher window.
4. Add the **Fullscreen** property, set it to **Force: Yes**, then apply the
   rule and restart the Launcher.

This KWin rule is separate from the in-game `client.cfg` setting. On Steam
Deck it applies only in Desktop Mode; Gaming Mode uses Gamescope instead of
KWin to manage the app window.

> [!NOTE]
> On the Steam Deck, start the finished shortcut in Gaming Mode. On Fedora
> KDE Plasma, start it directly from the Steam desktop library.

For a clean reinstall, see [UNINSTALL.md](UNINSTALL.md).

## Lutris (experimental)

Install system Wine and install **GE-Proton10-34** for Lutris with ProtonUp-Qt,
then run the separate Lutris installer:

```bash
bash -c "$(curl -fsSL https://github.com/hoak2/SWG-infinity-proton/raw/refs/heads/main/install-lutris.sh)"
```

It installs the Launcher with system Wine, then uses Winetricks to install
WebView2 Evergreen into the GE-Proton10-34 Lutris prefix after creating the
Lutris entry. For details and known limitations, see [LUTRIS.md](LUTRIS.md).
This does not change the Steam installation.

## How it works

`install.sh` downloads and verifies the prebuilt Proton and WebView2 release
assets from Einharr's upstream releases and fetches the installer scripts from
this fork. `install-deck.sh` detects native or Flatpak Steam, installs the
runner and WebView2, runs the official launcher setup in a dedicated prefix,
and creates the Steam shortcut.

The shortcut uses `SWG-Proton-1-test1` and these Launch Options (the installer
substitutes the actual home directory):

```text
WAYLAND_DISPLAY= WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS="--disable-gpu --disable-gpu-compositing --disable-features=Vulkan" WEBVIEW2_BROWSER_EXECUTABLE_FOLDER="Z:\home\your-user\.local\share\swg-infinity\webview2-fixed" WINEDLLOVERRIDES="mscoree,mshtml=" %command%
```

## Build

Requires Linux or WSL2, Docker/Podman, Git, `tar`, and `xz`.

```bash
bash ./build.sh
```

The runner, checksum, and build metadata are written to `dist/`.

## Files

- `build.sh`, `patches/` — reproducible Proton build.
- `install.sh`, `install-deck.sh` — download assets and perform Fedora/Steam Deck installation.
- `install-lutris.sh`, `LUTRIS.md` — separate experimental Lutris installer and guide.
- `steam-shortcut.py` — Steam shortcut configuration.
- `UNINSTALL.md` — complete removal and clean reinstall.
- GitHub Releases — prebuilt Proton and WebView2 assets.

## License

Repository code is MIT-licensed. Bundled components retain their upstream
licenses; see [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).
