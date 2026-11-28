#!/usr/bin/env bash
# Install or update the Eleven Menu Plasma widget for the current user.
set -e
cd "$(dirname "$0")"
ID="io.github.flesheatingbug.elevenmenu"
if kpackagetool6 -t Plasma/Applet -l 2>/dev/null | grep -qx "$ID"; then
    kpackagetool6 -t Plasma/Applet -u package
    echo "Updated. Restarting Plasma shell to load the new version..."
    systemctl --user restart plasma-plasmashell 2>/dev/null || (kquitapp6 plasmashell; kstart plasmashell &)
else
    kpackagetool6 -t Plasma/Applet -i package
    echo "Installed. Right-click your current launcher > Show Alternatives > Eleven Menu."
fi
