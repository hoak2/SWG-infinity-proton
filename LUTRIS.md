# Lutris setup (experimental)

The separate `install-lutris.sh` script creates a Lutris install entry and
dedicated Wine prefix, then asks Lutris to install the official Launcher and
WebView2 Evergreen Runtime. This is based on a community-reported setup and
is experimental. Lutris, Wine runners, and WebView2 updates can change these
steps.

## Before running the installer

Install Lutris and **GE-Proton10-34** first. Use ProtonUp-Qt and select Lutris
as the runner installation target. The script checks Lutris's standard runner
directories and stops if that version is not found. For a custom runner
directory, set `LUTRIS_WINE_RUNNERS_DIR` to the directory containing the
`GE-Proton10-34` runner.

Run the installer from a terminal:

```bash
bash -c "$(curl -fsSL https://github.com/hoak2/SWG-infinity-proton/raw/refs/heads/main/install-lutris.sh)"
```

Lutris opens an installer. Choose an install directory when prompted; it will
also be the Wine prefix. Complete the official Launcher setup when its window
opens. Lutris then runs the WebView2 Evergreen Bootstrapper in that same
prefix. The Steam-specific Fixed Version WebView2 archive is not used.

The resulting Lutris entry is configured to use GE-Proton10-34, disable
Fsync, disable Mouse Warp Override, and pass WebView2 flags that turn off GPU
acceleration. These are the options from the community report.

The installer saves the downloads with `.exe` filenames so Lutris runs them
through Proton as Windows installers. It also disables Fsync in both the
installer environment and the saved game configuration.
The launcher setup receives the same `C:\SWGInfinity` installation path as
the Steam setup.

The installer YAML is kept under `${XDG_CACHE_HOME:-~/.cache}/swg-infinity/`
for native Lutris, or Lutris's Flatpak data directory when using Flatpak.
Lutris downloads the Launcher installer and the WebView2 bootstrapper directly
from their respective providers.

## Retry after an earlier failed install

If an earlier run created the Lutris entry but reported that the executable
was missing, remove that failed **SWG Infinity** entry in Lutris and delete
only the install directory you selected for its prefix (for example
`~/Games/swg-infinity`). Then run the updated installer command above again.
Do not delete the shared GE-Proton runner.

## Known limitations

- The Launcher may crash during startup; the report says it sometimes takes
  two or three attempts before it starts reliably.
- Runner behavior varies. GE-Proton10-34 is a reported working choice, not a
  guarantee that other versions or games will work.
- This guide does not configure the separate Steam installation, its custom
  Proton tool, or the Steam shortcut.
- The Evergreen Bootstrapper requires an internet connection during setup.
