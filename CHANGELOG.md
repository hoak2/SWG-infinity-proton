# Changelog

All notable changes to this project are documented in this file.

## 0.2.4

- Use the same fixed WebView2 runtime and browser path as the working Steam
  setup for Lutris.
- Set Lutris environment options for WebView2 and XWayland consistently with
  the Steam launch configuration.

## 0.2.3

- Install the Lutris Launcher and WebView2 setup with system Wine, then
  register the same prefix with GE-Proton10-34 for gameplay.
- Cache the Lutris setup downloads and document the new prefix and runner
  requirements.

## 0.2.2

- Pass the expected `C:\SWGInfinity` destination to the Lutris launcher setup.
- Let Lutris create the prefix as part of the installer task instead of
  running a separate prefix task that emitted a spurious executable error.

## 0.2.1

- Fixed Lutris downloads to retain `.exe` filenames so Wine launches both
  installers as Windows executables.
- Explicitly disabled Fsync in the Lutris install tasks as well as the saved
  game runner configuration.

## 0.2.0

- Added a separate Lutris installer that creates its own prefix and entry.
- Configured the Lutris entry to use GE-Proton10-34, disable Fsync and Mouse
  Warp Override, and turn off WebView2 GPU acceleration.
- Added automatic installation of the official launcher and WebView2
  Evergreen Runtime through Lutris.

## 0.1.2

- Added an experimental Lutris guide based on a community-reported setup.

## 0.1.1

- Clarified that automatic fullscreen configuration applies to the SWG game,
  not the Infinity Launcher window.
- Documented a persistent KDE Plasma window rule for the Launcher.
- Reused verified Proton and WebView2 downloads between installer runs.
- Fixed strict Bash (`nounset`) handling in the asset cache.
- Switched installer script downloads away from a stale raw-content URL.
- Included cached installer assets in clean uninstall instructions.

## 0.1.0

- Added Fedora KDE Plasma and native Steam support.
- Added Flatpak Steam detection and installation support.
- Improved Steam process detection and shutdown behavior.
- Added automatic fullscreen configuration for the SWG game client.
- Updated installation and uninstall instructions for Fedora KDE Plasma and
  Steam Deck.
- Split fork-maintained installer scripts from upstream release assets.
- Added project version metadata to Proton build information.
