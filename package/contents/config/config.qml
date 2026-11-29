import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: i18n("General")
        icon: "preferences-desktop-plasma"
        source: "ConfigGeneral.qml"
    }
    ConfigCategory {
        name: i18n("Layout")
        icon: "view-grid"
        source: "ConfigLayout.qml"
    }
    ConfigCategory {
        name: i18n("Appearance")
        icon: "preferences-desktop-color"
        source: "ConfigAppearance.qml"
    }
    ConfigCategory {
        name: i18n("Updates")
        icon: "update-none"
        source: "ConfigUpdates.qml"
    }
    ConfigCategory {
        name: i18n("Commands")
        icon: "system-run"
        source: "ConfigCommands.qml"
    }
}
