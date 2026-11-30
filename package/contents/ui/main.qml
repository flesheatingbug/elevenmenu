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
        // toggle() sizes the window to the screen and shows it full-screen
        dlg.toggle()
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
            // Full-screen, see-through window (the same window type KDE's Application Dashboard uses).
            // The menu is drawn centred inside it; clicking anywhere else closes it.
            Kicker.DashboardWindow {
                id: dash
                property real lastHidden: 0
                backgroundColor: "transparent"
                visualParent: root.anchorItem
                onKeyEscapePressed: root.closeMenu()

                mainItem: Item {
                    id: stage
                    // The window doesn't size its content for us
                    width: dash.width
                    height: dash.height

                    readonly property int loc: Plasmoid.location
                    readonly property bool sidePanel: loc === PlasmaCore.Types.LeftEdge || loc === PlasmaCore.Types.RightEdge
                    readonly property var panelWindow: root.anchorItem ? root.anchorItem.Window.window : null
                    readonly property real panelThickness: panelWindow ? (sidePanel ? panelWindow.width : panelWindow.height) : 48
                    readonly property real gap: Kirigami.Units.largeSpacing * 2

                    // Click outside the menu = close
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.AllButtons
                        onClicked: root.closeMenu()
                    }

                    FullRepresentation {
                        id: centeredMenu
                        framed: false
                        width: liveWidth
                        height: liveHeight
                        x: stage.loc === PlasmaCore.Types.LeftEdge ? stage.panelThickness + stage.gap
                         : stage.loc === PlasmaCore.Types.RightEdge ? stage.width - width - stage.panelThickness - stage.gap
                         : Math.round((stage.width - width) / 2)
                        y: stage.loc === PlasmaCore.Types.TopEdge ? stage.panelThickness + stage.gap
                         : stage.loc === PlasmaCore.Types.BottomEdge ? stage.height - height - stage.panelThickness - stage.gap
                         : Math.round((stage.height - height) / 2)

                        // Clicks on empty parts of the menu shouldn't fall through and close it
                        MouseArea {
                            anchors.fill: parent
                            z: -1
                            acceptedButtons: Qt.AllButtons
                        }
                    }
                }

                onVisibleChanged: {
                    if (visible) {
                        // The window keeps its content hidden unless told otherwise
                        stage.visible = true
                        stage.width = Qt.binding(() => dash.width)
                        stage.height = Qt.binding(() => dash.height)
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
                // Switching to another window closes the menu
                onActiveChanged: if (!active && visible) close()
            }
        }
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
