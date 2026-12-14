# Changelog

All notable changes to this project are documented in this file.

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
