import QtQuick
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
    readonly property bool centered: cfg.centerMenu

    Component { id: buttonComponent; CompactRepresentation {} }
    Component { id: menuComponent; FullRepresentation {} }

    preferredRepresentation: centered ? fullRepresentation : compactRepresentation
    compactRepresentation: centered ? null : buttonComponent
    fullRepresentation: centered ? buttonComponent : menuComponent
    switchWidth: centered || !fullRepresentationItem ? 0 : fullRepresentationItem.Layout.minimumWidth
    switchHeight: centered || !fullRepresentationItem ? 0 : fullRepresentationItem.Layout.minimumHeight

    // True while the menu is showing, in either mode
    readonly property bool menuShown: centered ? (centeredLoader.item !== null && centeredLoader.item.visible) : expanded
    signal menuOpened()
    onExpandedChanged: {
        if (expanded && !centered)
            menuOpened()
        if (!expanded && pendingAutoInstall && !centered) {
            pendingAutoInstall = false
            updater.install()
        }
    }

    function closeMenu() {
        if (centeredLoader.item)
            centeredLoader.item.visible = false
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
        // A click on the panel button first takes focus from the menu, which hides it;
        // don't immediately reopen it in that case.
        if (!dlg.visible && Date.now() - dlg.lastHidden < 300)
            return
        dlg.visible = !dlg.visible
    }

    // Meta key / global shortcut
    Connections {
        target: Plasmoid
        function onActivated() {
            if (root.centered)
                root.toggleMenu()
        }
    }

    // The panel button, so the centred window knows which screen and edge to use
    property Item anchorItem: null

    Loader {
        id: centeredLoader
        active: root.centered
        sourceComponent: Component {
            PlasmaCore.Dialog {
                id: dlg
                property real lastHidden: 0
                visible: false
                flags: Qt.WindowStaysOnTopHint
                hideOnWindowDeactivate: true
                location: Plasmoid.location === PlasmaCore.Types.TopEdge || Plasmoid.location === PlasmaCore.Types.BottomEdge
                          || Plasmoid.location === PlasmaCore.Types.LeftEdge || Plasmoid.location === PlasmaCore.Types.RightEdge
                          ? Plasmoid.location : PlasmaCore.Types.Floating

                mainItem: FullRepresentation {
                    id: centeredMenu
                    width: liveWidth
                    height: liveHeight
                }

                function place() {
                    const a = root.anchorItem
                    if (!a)
                        return
                    const scr = a.Screen
                    const p = popupPosition(a, Qt.size(width, height), Qt.AlignCenter)
                    let nx = p.x
                    let ny = p.y
                    const loc = Plasmoid.location
                    if (loc === PlasmaCore.Types.LeftEdge || loc === PlasmaCore.Types.RightEdge) {
                        ny = scr.virtualY + Math.round((scr.height - height) / 2)
                    } else {
                        nx = scr.virtualX + Math.round((scr.width - width) / 2)
                    }
                    x = nx
                    y = ny
                }

                onWidthChanged: if (visible) place()
                onHeightChanged: if (visible) place()
                onVisibleChanged: {
                    if (visible) {
                        place()
                        requestActivate()
                        root.menuOpened()
                    } else {
                        lastHidden = Date.now()
                        if (root.pendingAutoInstall) {
                            root.pendingAutoInstall = false
                            updater.install()
                        }
                    }
                }
            }
        }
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

    function run(cmd) {
        if (!cmd || cmd.trim().length === 0)
            return
        executable.connectSource(cmd)
        root.closeMenu()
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
