# Lutris setup (experimental)

The separate `install-lutris.sh` script uses system Wine to install the official
Launcher and WebView2 Evergreen Runtime into a Wine prefix, then registers that
prefix in Lutris with GE-Proton10-34 for launching the game. This is based on a
community-reported setup and is experimental. Lutris, Wine runners, and
WebView2 updates can change these steps.

## Before running the installer

Install system Wine, Lutris, and **GE-Proton10-34** first. Use ProtonUp-Qt and
select Lutris as the runner installation target. The script checks Lutris's
standard runner directories and stops if that version is not found. For a
custom runner directory, set `LUTRIS_WINE_RUNNERS_DIR` to the directory
containing the `GE-Proton10-34` runner.

Run the installer from a terminal:

```bash
bash -c "$(curl -fsSL https://github.com/hoak2/SWG-infinity-proton/raw/refs/heads/main/install-lutris.sh)"
```

The script downloads and caches the Launcher setup and fixed WebView2 archive
under `${XDG_CACHE_HOME:-~/.cache}/swg-infinity/lutris-downloads/`. It installs
the Launcher under system Wine; complete the setup and keep the suggested
`C:\SWGInfinity` destination. It extracts WebView2 into the prefix and points
the Lutris entry at that bundled runtime. Finally, Lutris opens a short
registration installer. Select the same prefix directory shown in the
terminal (by default `~/Games/swg-infinity`).

The resulting Lutris entry uses GE-Proton10-34, disables Fsync and Mouse Warp
Override, and uses the same fixed WebView2 runtime and browser flags as the
Steam setup. The same prefix is installed with system Wine, avoiding the
GE-Proton/UMU setup failure reported with the Launcher installer. Lutris only
registers the existing prefix; GE-Proton may initialize or update it the first
time the game starts.

You can override the default prefix with `SWG_LUTRIS_PREFIX=/path/to/prefix`.
To use a non-standard system Wine executable, set `WINE_COMMAND` to its path.
The Launcher and WebView2 downloads are cached; remove the corresponding files
from the cache directory if you need to download fresh copies.

## Retry after an earlier failed install

If an earlier run created a failed Lutris entry, remove that entry in Lutris
before rerunning the updated script, and preserve its prefix files when
prompted. The script reuses the existing prefix and cached downloads. Do not
delete the prefix or shared GE-Proton runner unless you intend to remove that
installation.

## Known limitations

- The Launcher may crash during startup; the report says it sometimes takes
  two or three attempts before it starts reliably.
- System Wine must be installed separately from Lutris and GE-Proton.
- Runner behavior varies. GE-Proton10-34 is a reported working choice, not a
  guarantee that other versions or games will work.
- This guide does not configure the separate Steam installation, its custom
  Proton tool, or the Steam shortcut.
- The Launcher setup requires an internet connection during installation.
