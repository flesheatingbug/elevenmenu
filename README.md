# Eleven Menu

🌐 **Website:** https://flesheatingbug.github.io/elevenmenu/

A Windows 11-style start menu for KDE Plasma 6 (CachyOS, Arch, etc.), with a layout and look you can customise and a size you can drag to change.

<p align="center"><img src="screenshots/demo.gif" alt="Eleven Menu demo" width="460"></p>

| Home | Search |
|:---:|:---:|
| ![Home](screenshots/home.png) | ![Search](screenshots/search.png) |
| **All apps (A–Z)** | **All apps (categories)** |
| ![All apps A–Z](screenshots/all-apps.png) | ![All apps by category](screenshots/categories.png) |

**Harbour look**: laid out and coloured like the [Harbour](https://github.com/flesheatingbug/harbour) file manager, with a sidebar, toolbar, breadcrumb, icon grid and status bar. Configure → Appearance → **Harbour** preset (or Look: Harbour).

<p align="center"><img src="screenshots/harbour-layout.png" alt="Harbour look" width="640"></p>

**Modern look**: sidebar, pinned apps in rounded tiles, recent files and the search box at the bottom. Configure → Appearance → **Modern** preset.

<p align="center"><img src="screenshots/modern.png" alt="Modern look" width="560"></p>

**Neon look**: three columns with a sidebar, pinned app cards, recommended files and a places panel for your folders. Configure → Appearance → **Neon Dark** preset.

<p align="center"><img src="screenshots/neon.png" alt="Neon look" width="760"></p>

<sub>Previews use example apps and files. Your menu shows your own apps and your Plasma theme colours.</sub>

## Download
**[⬇ elevenmenu.plasmoid](https://github.com/flesheatingbug/elevenmenu/raw/main/dist/elevenmenu.plasmoid)** (always the latest version)

## Install
    ./install.sh
Or: right-click the desktop > Add Widgets > Get New Widgets > Install Widget From Local File… and pick the downloaded `.plasmoid`.

Then swap it in: right-click your current launcher icon > **Show Alternatives** > **Eleven Menu**.
It registers as a launcher, so the Meta (Windows) key opens it.

## Use
- Click an app to open it. Right-click to **Pin to Start** / **Unpin**, or **Pin to Task Manager** (works with KDE's task managers and Harbour Tasks).
- Press and hold a pinned app, then drag, to reorder it (or use Move left/right in the right-click menu).
- **All apps ›** shows every app A–Z (click a letter heading to jump), or grouped **by category**. Use the A–Z / Categories button to switch.
- Start typing anywhere to search apps, settings, files and more (KRunner). Use the arrow keys and Enter.
- Drag the corner grip to resize. The size is saved.
- **Touchscreens:** swipe to scroll any list (with momentum), tap to open, and long-press instead of right-click.
  On a pinned app, long-press and let go for the menu, or long-press and drag to reorder.

## Customise (right-click the icon > Configure Eleven Menu…)
- **General:** centre the menu on screen or open it next to the button, panel icon (defaults to the Eleven Menu ring, which follows your panel's text colour), panel label text, open straight to All apps
- **Layout:** width/height, grip corner, search on/off and top/bottom, pinned columns/rows/icon size/labels,
  recommended on/off (files, apps or both) and how many, All apps A–Z or by category, footer buttons and power entries
- **Appearance:** follow the Plasma theme or use your own colours (Windows 11 dark/light, CachyOS, Harbour, Modern and Neon Dark presets),
  background opacity, footer shade, corner radius, text size
- **Updates:** check GitHub automatically (every N hours), and either show an **Update** button in the menu or install updates by themselves. There's also a **Check for Updates** button, and right-clicking the panel icon gives the same option.
- **Commands:** what the user, files, settings, system and power buttons run

## Uninstall
    kpackagetool6 -t Plasma/Applet -r io.github.flesheatingbug.elevenmenu

## Debug
    plasmoidviewer -a package          # needs plasma-sdk
    journalctl --user -f | grep -i elevenmenu
