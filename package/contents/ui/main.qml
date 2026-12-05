import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.kicker 0.1 as Kicker
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root

    readonly property var cfg: Plasmoid.configuration

    // ---- Where the menu opens ----
    // Normal: Plasma's own popup next to the panel button.
    // Centred: the panel shows just the button, and the menu opens in our own window,
    // centred along the panel's screen edge (the same trick KDE's Application Dashboard uses).
    readonly property bool centered: cfg.centerMenu && centeredLoader.status !== Loader.Error
    property bool ready: false
    Component.onCompleted: ready = true

    // The representations never change between modes (swapping them at runtime left Plasma
    // showing a stale button in the popup). In centred mode, opening Plasma's popup is
    // redirected to the centred window instead (see onExpandedChanged).
    preferredRepresentation: compactRepresentation
    compactRepresentation: CompactRepresentation {}
    fullRepresentation: FullRepresentation {}

    // True while the menu is showing, in either mode
    readonly property bool menuShown: centered ? (centeredLoader.item !== null && centeredLoader.item.visible) : expanded
    signal menuOpened()
    onExpandedChanged: {
        // Centred mode: the Meta key (or anything else) asked Plasma to open its popup.
        // Close that straight away and toggle the centred window instead.
        if (root.expanded && centered) {
            root.expanded = false
            Qt.callLater(root.toggleMenu)
            return
        }
        if (root.expanded && !centered)
            menuOpened()
        if (!root.expanded && pendingAutoInstall && !centered) {
            pendingAutoInstall = false
            updater.install()
        }
    }

    function closeMenu() {
        const dash = centeredLoader.item
        if (dash && dash.visible)
            dash.close()
        root.expanded = false
    }
    function toggleMenu() {
        if (!centered) {
            root.expanded = !root.expanded
            return
        }
        const dlg = centeredLoader.item
        if (!dlg)
            return
        if (dlg.visible) {
            dlg.close()
            return
        }
        // A click that just closed it (focus moving away) shouldn't immediately reopen it
        if (Date.now() - dlg.lastHidden < 300)
            return
        dlg.toggle()
    }

    // The panel button, so the centred window knows which screen and edge to use
    property Item anchorItem: null

    Loader {
        id: centeredLoader
        // Built after startup, once the app lists below exist
        active: root.cfg.centerMenu && root.ready
        source: "CenteredWindow.qml"
    }

    // Bundled ring icon unless the user picked their own
    readonly property url defaultIcon: Qt.resolvedUrl("../icons/elevenmenu.png")
    readonly property bool usingDefaultIcon: cfg.icon.length === 0
    Plasmoid.icon: usingDefaultIcon ? defaultIcon : cfg.icon
    toolTipMainText: i18n("Start")
    toolTipSubText: ""

    // ---- Data models (same back-end the stock KDE launchers use) ----

    property Kicker.RootModel rootModel: Kicker.RootModel {
        autoPopulate: true
        appletInterface: root
        flat: true
        sorted: true
        showSeparators: false
        showTopLevelItems: false
        showAllApps: true
        showRecentApps: false
        showRecentDocs: false
        showPowerSession: false

        Component.onCompleted: {
            favoritesModel.initForClient("io.github.flesheatingbug.elevenmenu.favorites.instance-" + Plasmoid.id)
        }
        onRefreshed: root.updateAllApps()
        onCountChanged: root.updateAllApps()
    }

    property Kicker.RunnerModel runnerModel: Kicker.RunnerModel {
        appletInterface: root
        favoritesModel: root.rootModel.favoritesModel
        mergeResults: true
    }

    property Kicker.RecentUsageModel recentModel: Kicker.RecentUsageModel {
        shownItems: root.cfg.recommendedMode === 1 ? Kicker.RecentUsageModel.OnlyApps
                  : root.cfg.recommendedMode === 2 ? Kicker.RecentUsageModel.AppsAndDocs
                  : Kicker.RecentUsageModel.OnlyDocs
    }

    // The flat "All applications" list is one row of the root model.
    // Pick the biggest sub-model so this works across Plasma versions.
    property var allAppsModel: null
    property int allAppsRow: -1          // row of the flat "All applications" list; other rows are categories
    function updateAllApps() {
        let best = null
        let bestRow = -1
        let bestCount = -1
        for (let i = 0; i < rootModel.count; ++i) {
            const m = rootModel.modelForRow(i)
            if (m && m.count > bestCount) {
                best = m
                bestRow = i
                bestCount = m.count
            }
        }
        if (best && bestCount >= rootModel.count) {
            allAppsModel = best
            allAppsRow = bestRow
        } else {
            allAppsModel = rootModel
            allAppsRow = -1
        }
    }
    readonly property bool hasCategories: allAppsRow >= 0 && rootModel.count > 1

    // ---- Helpers ----

    P5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []
        onNewData: (sourceName, data) => disconnectSource(sourceName)
    }

    // Older versions offered commands that bypass KDE's session manager. Swap them for the
    // clean equivalents, so settings saved by those versions keep working safely.
    function safeCommand(cmd) {
        const now = "dbus-send --session --type=method_call --dest=org.kde.Shutdown /Shutdown org.kde.Shutdown."
        if (cmd.indexOf("loginctl terminate-session") >= 0)
            return now + "logout"
        if (cmd.trim() === "systemctl reboot")
            return now + "logoutAndReboot"
        if (cmd.trim() === "systemctl poweroff")
            return now + "logoutAndShutdown"
        return cmd
    }

    function run(cmd) {
        if (!cmd || cmd.trim().length === 0)
            return
        cmd = safeCommand(cmd)
        root.closeMenu()
        executable.connectSource(cmd)
    }

    function launch(model, index) {
        if (!model)
            return
        model.trigger(index, "", null)
        root.closeMenu()
    }

    function isPinned(favId) {
        return favId && rootModel.favoritesModel.isFavorite(favId)
    }
    function pin(favId) {
        if (favId && !isPinned(favId))
            rootModel.favoritesModel.addFavorite(favId, -1)
    }
    function unpin(favId) {
        if (favId)
            rootModel.favoritesModel.removeFavorite(favId)
    }

    // Pin a few sensible apps the first time the widget is added
    Timer {
        interval: 1500
        running: !root.cfg.defaultsAdded
        onTriggered: {
            const fm = root.rootModel.favoritesModel
            if (fm.count === 0) {
                ["preferred://browser",
                 "preferred://filemanager",
                 "applications:org.kde.konsole.desktop",
                 "applications:systemsettings.desktop",
                 "applications:org.kde.discover.desktop",
                 "applications:org.kde.kate.desktop"].forEach(id => fm.addFavorite(id, -1))
            }
            root.cfg.defaultsAdded = true
        }
    }

    // ---- Updates ----
    property alias updaterItem: updater
    property bool pendingAutoInstall: false

    Updater {
        id: updater
        metaUrl: root.cfg.updateMetaUrl
        packageUrl: root.cfg.updatePackageUrl
        onChecked: (ok) => {
            if (!ok)
                return
            root.cfg.lastUpdateCheck = String(Date.now())
            if (updateAvailable && root.cfg.autoInstallUpdates)
                root.installWhenIdle()
        }
    }

    // Don't restart Plasma while the menu is open
    function installWhenIdle() {
        if (root.menuShown)
            pendingAutoInstall = true
        else
            updater.install()
    }
    Timer {
        id: updateTimer
        interval: 30000                 // first look 30 s after login, then hourly
        repeat: true
        running: root.cfg.autoCheckUpdates
        onTriggered: {
            interval = 3600000
            const last = Number(root.cfg.lastUpdateCheck) || 0
            if (Date.now() - last >= root.cfg.updateCheckHours * 3600000)
                updater.check()
        }
    }

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: updater.updateAvailable ? i18n("Update to %1", updater.latestVersion) : i18n("Check for Updates")
            icon.name: updater.updateAvailable ? "download" : "view-refresh"
            onTriggered: updater.updateAvailable ? updater.install() : updater.check()
        },
        PlasmaCore.Action {
            text: i18n("Edit Applications…")
            icon.name: "kmenuedit"
            onTriggered: root.run("kmenuedit")
        }
    ]
}
