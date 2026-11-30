import QtQuick
import QtQuick.Window
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.layershell 1.0 as LayerShell

// Centred menu window. A Wayland layer-shell surface (like panels and the lock screen):
// no taskbar entry, and the compositor itself centres it along the panel's edge,
// above the panel. Uses `root` from main.qml.
Window {
    id: win

    property real lastHidden: 0
    property bool wasActive: false

    readonly property int loc: Plasmoid.location
    // Transparent margin round the menu: room for its shadow, and the gap to the panel
    readonly property int pad: Kirigami.Units.gridUnit

    title: i18n("Eleven Menu")
    flags: Qt.FramelessWindowHint
    color: "transparent"
    visible: false
    width: menu.width + pad * 2
    height: menu.height + pad * 2

    LayerShell.Window.scope: "elevenmenu"
    LayerShell.Window.layer: LayerShell.Window.LayerTop
    LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityOnDemand
    LayerShell.Window.exclusionZone: 0
    LayerShell.Window.anchors: loc === PlasmaCore.Types.BottomEdge ? LayerShell.Window.AnchorBottom
                             : loc === PlasmaCore.Types.TopEdge ? LayerShell.Window.AnchorTop
                             : loc === PlasmaCore.Types.LeftEdge ? LayerShell.Window.AnchorLeft
                             : loc === PlasmaCore.Types.RightEdge ? LayerShell.Window.AnchorRight
                             : 0

    function toggle() {
        const pw = root.anchorItem ? root.anchorItem.Window.window : null
        if (pw && pw.screen)
            screen = pw.screen
        wasActive = false
        show()
        requestActivate()
    }

    // Clicks in the transparent margin close it
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onClicked: root.closeMenu()
    }

    FullRepresentation {
        id: menu
        framed: false
        x: win.pad
        y: win.pad
        width: liveWidth
        height: liveHeight
        // Which sides stay put while the user drags an edge to resize
        hFixed: win.loc === PlasmaCore.Types.LeftEdge ? "left" : win.loc === PlasmaCore.Types.RightEdge ? "right" : "center"
        vFixed: win.loc === PlasmaCore.Types.BottomEdge ? "bottom" : win.loc === PlasmaCore.Types.TopEdge ? "top" : "center"
    }

    onVisibleChanged: {
        if (visible) {
            root.menuOpened()
        } else {
            lastHidden = Date.now()
            if (root.pendingAutoInstall) {
                root.pendingAutoInstall = false
                updater.install()
            }
        }
    }
    // Clicking anywhere else moves focus away, which closes the menu
    onActiveChanged: {
        if (active)
            wasActive = true
        else if (visible && wasActive)
            close()
    }
}
