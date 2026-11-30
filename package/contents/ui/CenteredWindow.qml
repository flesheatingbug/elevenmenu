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
    // The window covers the whole screen except the panel and never changes size, so
    // resizing the menu (drawn inside it) can't make the window jump under the cursor.
    width: screen ? screen.width : 1920
    height: screen ? screen.height : 1080

    LayerShell.Window.scope: "elevenmenu"
    LayerShell.Window.layer: LayerShell.Window.LayerTop
    LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityOnDemand
    // 0 = keep clear of the panel's reserved space
    LayerShell.Window.exclusionZone: 0
    LayerShell.Window.anchors: LayerShell.Window.AnchorTop | LayerShell.Window.AnchorBottom
                             | LayerShell.Window.AnchorLeft | LayerShell.Window.AnchorRight

    function toggle() {
        const pw = root.anchorItem ? root.anchorItem.Window.window : null
        if (pw && pw.screen)
            screen = pw.screen
        wasActive = false
        show()
        requestActivate()
    }

    // Clicks anywhere outside the menu close it
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onClicked: root.closeMenu()
    }

    FullRepresentation {
        id: menu
        framed: false
        width: Math.min(liveWidth, win.width - win.pad * 2)
        height: Math.min(liveHeight, win.height - win.pad * 2)
        // Sit against the panel's edge, centred along it
        x: win.loc === PlasmaCore.Types.LeftEdge ? win.pad
         : win.loc === PlasmaCore.Types.RightEdge ? win.width - width - win.pad
         : Math.round((win.width - width) / 2)
        y: win.loc === PlasmaCore.Types.TopEdge ? win.pad
         : win.loc === PlasmaCore.Types.BottomEdge ? win.height - height - win.pad
         : Math.round((win.height - height) / 2)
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
