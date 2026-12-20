import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.plasma.private.kicker 0.1 as Kicker

KCM.SimpleKCM {
    id: page

    property alias cfg_userCommand: userCmd.value
    property alias cfg_filesCommand: filesCmd.value
    property alias cfg_settingsCommand: settingsCmd.value
    property alias cfg_systemCommand: systemCmd.value
    property alias cfg_infoCommand: infoCmd.value
    property alias cfg_lockCommand: lockCmd.value
    property alias cfg_sleepCommand: sleepCmd.value
    property alias cfg_logoutCommand: logoutCmd.value
    property alias cfg_restartCommand: restartCmd.value
    property alias cfg_shutdownCommand: shutdownCmd.value

    readonly property string kdePrompt: "dbus-send --session --type=method_call --dest=org.kde.LogoutPrompt /LogoutPrompt org.kde.LogoutPrompt."
    // KDE's session manager: closes apps properly, then signs out / restarts / shuts down without asking
    readonly property string kdeNow: "dbus-send --session --type=method_call --dest=org.kde.Shutdown /Shutdown org.kde.Shutdown."

    // ---- Installed apps, for the app pickers ----
    property var apps: []

    Kicker.AppsModel {
        id: appsModel
        autoPopulate: true
        flat: true
        sorted: true
        showSeparators: false
    }

    Instantiator {
        id: appReader
        model: appsModel
        delegate: QtObject {
            readonly property string name: model.display || ""
            readonly property string favId: model.favoriteId || ""
            readonly property var icon: model.decoration
        }
        onObjectAdded: rebuildTimer.restart()
        onObjectRemoved: rebuildTimer.restart()
    }
    Timer {
        id: rebuildTimer
        interval: 50
        onTriggered: {
            const list = []
            const seen = {}
            for (let i = 0; i < appReader.count; ++i) {
                const o = appReader.objectAt(i)
                if (!o || !o.favId.startsWith("applications:"))
                    continue
                const desktopId = o.favId.substring("applications:".length).replace(/\.desktop$/, "")
                if (seen[desktopId])
                    continue
                seen[desktopId] = true
                list.push({ label: o.name, command: "kstart --application " + desktopId, icon: o.icon })
            }
            list.sort((a, b) => a.label.localeCompare(b.label))
            page.apps = list
        }
    }

    Kirigami.FormLayout {
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 26
            wrapMode: Text.Wrap
            opacity: 0.8
            text: i18n("Choose what each footer button does. Pick \"Custom command…\" at the bottom of a list to type your own.")
        }

        CommandChooser {
            id: userCmd
            Kirigami.FormData.label: i18n("User picture:")
            includeApps: true
            apps: page.apps
            presets: [
                { label: i18n("Users settings (change picture, password)"), command: "systemsettings kcm_users", icon: "system-users" },
                { label: i18n("System Settings"), command: "systemsettings", icon: "preferences-system" },
                { label: i18n("Open home folder"), command: "xdg-open \"$HOME\"", icon: "user-home" }
            ]
        }
        CommandChooser {
            id: filesCmd
            Kirigami.FormData.label: i18n("File manager:")
            includeApps: true
            apps: page.apps
            presets: [
                { label: i18n("Default file manager"), command: "xdg-open \"$HOME\"", icon: "system-file-manager" }
            ]
        }
        CommandChooser {
            id: settingsCmd
            Kirigami.FormData.label: i18n("Settings:")
            includeApps: true
            apps: page.apps
            presets: [
                { label: i18n("System Settings"), command: "systemsettings", icon: "preferences-system" }
            ]
        }

        CommandChooser {
            id: systemCmd
            Kirigami.FormData.label: i18n("System (Neon look):")
            includeApps: true
            apps: page.apps
            presets: [
                { label: i18n("System Monitor"), command: "plasma-systemmonitor", icon: "utilities-system-monitor" },
                { label: i18n("Info Center"), command: "kinfocenter", icon: "hwinfo" }
            ]
        }
        CommandChooser {
            id: infoCmd
            Kirigami.FormData.label: i18n("System Information (Neon look):")
            includeApps: true
            apps: page.apps
            presets: [
                { label: i18n("Info Center"), command: "kinfocenter", icon: "hwinfo" },
                { label: i18n("About this System"), command: "systemsettings kcm_about-distro", icon: "help-about" }
            ]
        }

        Item { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Power") }

        CommandChooser {
            id: lockCmd
            Kirigami.FormData.label: i18n("Lock:")
            presets: [
                { label: i18n("Lock screen"), command: "loginctl lock-session", icon: "system-lock-screen" },
                { label: i18n("Lock screen (KDE screen saver)"), command: "dbus-send --session --type=method_call --dest=org.freedesktop.ScreenSaver /ScreenSaver org.freedesktop.ScreenSaver.Lock", icon: "system-lock-screen" }
            ]
        }
        CommandChooser {
            id: sleepCmd
            Kirigami.FormData.label: i18n("Sleep:")
            presets: [
                { label: i18n("Sleep (suspend to RAM)"), command: "systemctl suspend", icon: "system-suspend" },
                { label: i18n("Hibernate (suspend to disk)"), command: "systemctl hibernate", icon: "system-suspend-hibernate" },
                { label: i18n("Hybrid sleep"), command: "systemctl hybrid-sleep", icon: "system-suspend-hybrid" },
                { label: i18n("Sleep, then hibernate later"), command: "systemctl suspend-then-hibernate", icon: "system-suspend" }
            ]
        }
        CommandChooser {
            id: logoutCmd
            Kirigami.FormData.label: i18n("Sign out:")
            presets: [
                { label: i18n("Ask first (KDE confirmation)"), command: page.kdePrompt + "promptLogout", icon: "system-log-out" },
                { label: i18n("Sign out straight away"), command: page.kdeNow + "logout", icon: "system-log-out" }
            ]
        }
        CommandChooser {
            id: restartCmd
            Kirigami.FormData.label: i18n("Restart:")
            presets: [
                { label: i18n("Ask first (KDE confirmation)"), command: page.kdePrompt + "promptReboot", icon: "system-reboot" },
                { label: i18n("Restart straight away"), command: page.kdeNow + "logoutAndReboot", icon: "system-reboot" },
                { label: i18n("Restart into UEFI / BIOS setup"), command: "systemctl reboot --firmware-setup", icon: "preferences-system-startup" }
            ]
        }
        CommandChooser {
            id: shutdownCmd
            Kirigami.FormData.label: i18n("Shut down:")
            presets: [
                { label: i18n("Ask first (KDE confirmation)"), command: page.kdePrompt + "promptShutDown", icon: "system-shutdown" },
                { label: i18n("Shut down straight away"), command: page.kdeNow + "logoutAndShutdown", icon: "system-shutdown" }
            ]
        }
    }
}
