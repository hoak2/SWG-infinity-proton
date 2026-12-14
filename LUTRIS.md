# Lutris setup (experimental)

This is a community-reported way to run the SWG Infinity Launcher through
Lutris. It is separate from the Steam installer and is not automated or
officially supported by this project. Lutris, Wine runners, and WebView2
updates can change these steps.

## Create the Lutris entry

1. Install Lutris and add a new local game using the **Wine** runner.
2. Set a dedicated Wine prefix for this game. Use this same prefix for the
   launcher and WebView2 throughout the setup.
3. In Lutris runner options, select **GE-Proton10-34** if it is available.
   ProtonUp-Qt can install runners for Lutris. Other runner versions may work,
   but this version was the one reported to work; newer versions may cause
   problems with SWG itself.
4. Disable **Fsync** and set **Mouse Warp Override** to disabled in the
   runner options. Lutris or runner versions may label these options
   differently.
5. Set the game's executable to the official `Infinity-Launcher-Setup.exe`
   and run it. Complete the installation, then update the Lutris entry to
   launch the installed `infinity-launcher.exe` inside the same prefix.

## Install WebView2

The Fixed Version WebView2 runtime bundled for the Steam installer is not
used by this Lutris procedure. Instead, download the **Evergreen Bootstrapper**
from [Microsoft's WebView2 download page](https://developer.microsoft.com/en-us/microsoft-edge/webview2).
The standalone installer was reported not to work in this setup.

Run the bootstrapper inside the Lutris game's prefix. One reported method is:

1. Open **Winetricks** for the Lutris game and choose the default
   `WINEPREFIX` (the prefix assigned to this game).
2. Choose **Run an arbitrary executable (.exe/.msi/.msu)**.
3. Select the downloaded WebView2 Evergreen Bootstrapper and complete its
   installation.

Do not install WebView2 into a different prefix from the Launcher.

## Reduce rendering and cursor issues

In the Lutris game's system options, add this environment variable:

```text
WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS=--disable-gpu --disable-gpu-compositing --disable-features=Vulkan
```

Disabling hardware acceleration was reported to help with a misaligned mouse
cursor. These Chromium/WebView2 flags may not fix every cursor or rendering
issue.

## Known limitations

- The Launcher may crash during startup; the report says it sometimes takes
  two or three attempts before it starts reliably.
- Runner behavior varies. GE-Proton10-34 is a reported working choice, not a
  guarantee that other versions or games will work.
- This guide does not configure the separate Steam installation, its custom
  Proton tool, or the Steam shortcut.
