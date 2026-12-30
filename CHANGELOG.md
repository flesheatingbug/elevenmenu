# Changelog

## v1.10.2
- Fixed: the menu kept offering an update when you already had the latest version. With **Install updates automatically** on, it could also reinstall itself and restart Plasma at every check

## v1.10.1
- Fixed: on KDE Frameworks older than 6.32 the menu didn't load at all, with the error "Kirigami.Avatar is not a type" (#1). The menu now draws your picture or initials itself
- If you had this error, Check for Updates can't run either: download `elevenmenu.plasmoid` and install it by hand once

## v1.10.0
- New **Modern look** (Configure → Appearance → Look, or the **Modern** preset): a sidebar with your name, Home, Applications, Recent Files, Settings and Power; pinned apps in rounded tiles with **See all**; a **Recent** list with **Clear**; and the search box at the bottom with grid/list buttons
- New **Neon look** (or the **Neon Dark** preset): three columns. A sidebar with Home, All Applications, **Frequent Apps**, Recent Files, Settings, System, Lock Screen, Log Out and Power Off; pinned apps as cards and Recommended files in the middle; and a **places panel** with your Home, Desktop, Documents, Downloads, Music, Pictures and Videos folders, **Open Settings** and **System Information**. The footer has power, grid, list and compact list buttons
- Configure → Commands: choose what the Neon look's **System** and **System Information** entries open (System Monitor and Info Center by default)
- Configure → Layout: the Neon look's places panel can be turned off

## v1.9.0
- New: right-click an app for **Pin to Task Manager** (or **Unpin from Task Manager** if it's already there). Works with KDE's task managers and Harbour Tasks, and pins to the task manager in the same panel as the menu

## v1.8.3
- Fixed: "Sign out straight away" could freeze the computer. It, "Restart straight away" and "Shut down straight away" now go through KDE's session manager, which closes apps properly first
- Settings saved by older versions are switched to the safe commands automatically
- The menu closes before a power or session command runs

## v1.8.2
- Fixed: resizing the centred menu by its edges glitched and jumped. The centred window now stays a fixed size (the screen above the panel) and only the menu inside it resizes

## v1.8.1
- Fixed: after turning "Centre the menu on screen" off, the Meta key opened a popup with just a big start icon in it. Switching between centred and normal now works without restarting Plasma

## v1.8.0
- Centred menu rebuilt as a Wayland layer-shell window (like panels use):
  - No extra icon in the task manager
  - KWin centres it above the panel itself; click anywhere else to close
- Centred menu: drag its edges to resize (no grip needed), like Plasma's popup
- Centred menu: right-click the menu background for Configure, Edit Applications and Check for Updates
- If layer-shell isn't available, it falls back to the normal popup automatically

## v1.7.4
- Fixed: since 1.7.1 the menu was empty and apps/commands wouldn't launch, because the app lists, search, recent files and launcher code had been accidentally removed. All restored
- Fixed: the panel icon settings removed by the same mistake
- The centred menu window is now created after startup, avoiding errors at login

## v1.7.3
- Centred menu: no more blurred full-screen background, and the menu's contents should now show. It uses a plain see-through window instead of KDE's dashboard window
- The centred menu shrinks to fit if it's set bigger than the screen

## v1.7.2
- Fixed: the centred menu showed an empty full-screen layer. The menu is now sized and shown properly inside it

## v1.7.1
- Fixed: the centred menu opened in the top-left corner on Wayland. It now opens in a see-through full-screen layer (like KDE's Application Dashboard) with the menu drawn centred above the panel; click anywhere outside it to close
- In centred mode the menu draws its own background, outline and shadow

## v1.7.0
- The menu now opens **centred** along the panel's edge, like Windows 11, wherever the button sits on the panel (vertical panels centre it top-to-bottom)
- Turn it off in Configure → General → Position to go back to Plasma's normal popup next to the button

## v1.6.0
- New **Harbour look** (Configure → Appearance → Look), laid out like the Harbour file manager:
  - Sidebar with your name, **Apps** (Pinned, All apps, Recent), **Categories** and **System** (Files, Settings, Lock, Sleep, Sign out, Restart, Shut down)
  - Toolbar with a boxy search box, Icons/List view buttons, Settings and Power
  - Breadcrumb bar with Back and Up
  - Big icon grid (or list), with drag-to-reorder for pinned apps
  - Status bar with item count and an icon-size slider
- The **Harbour** preset now switches to this look as well as the colours
- New **Selection** colour (used for the selected sidebar entry)
- Fixed a slightly darker band at the top of the footer when using your own background

## v1.5.2
- About page now links to the GitHub page, and has a Report a Bug link to GitHub issues

## v1.5.1
- Fixed: the Appearance settings page wouldn't open in 1.5.0

## v1.5.0
- New **Harbour** preset (Configure → Appearance) to match the Harbour file manager: graphite background, darker footer like Harbour's sidebar, solid (no see-through), blue accent and a rounded search box with a thin border
- New **Search box** setting: Windows 11 pill or Harbour-style rounded box
- Presets now also set opacity, footer shade, corner rounding and search box shape, not just colours

## v1.4.1
- Fixed: choosing your own background colour had no effect unless "Draw my own background layer" was also ticked. Own colours now always paint the background
- Fixed: Menu corner radius was hidden inside Plasma's popup frame. The menu background (and footer) now reach the popup's edges, so the rounding shows
- Tile corner radius now also rounds the All apps / Back / Update buttons and the footer buttons
- Colour swatches and presets are always clickable; using one switches on your own colours

## v1.4.0
- Commands settings are now dropdowns instead of text boxes
  - File manager, Settings and User picture: pick any installed app
  - Sleep: sleep, hibernate, hybrid sleep, or sleep then hibernate
  - Sign out / Restart / Shut down: ask first (KDE dialog) or do it straight away; Restart can also go into UEFI/BIOS setup
  - "Custom command…" at the bottom of each list for anything else

## v1.3.2
- Panel icon is now a smaller, pure white ring by default
- New Ring colour and Ring size settings (Configure → General), with a live preview

## v1.3.1
- Fixed the default ring icon showing blank in the panel

## v1.3.0
- New default panel icon: the Eleven Menu ring
- Automatic updates: Configure → Updates can check GitHub every N hours and either show an Update button in the menu or install updates by themselves
- Check for Updates in the panel icon's right-click menu

## v1.2.0
- Touchscreen support: swipe to scroll with momentum, long-press instead of right-click, long-press and drag to reorder pinned apps
- Menus open next to the item you touched

## v1.1.0
- All apps can be shown by category (A–Z / Categories button, remembered)

## v1.0.2
- Search box no longer has a line under it

## v1.0.0
- First release: Pinned, All apps, Recommended, search, power menu, resizable, customisable
