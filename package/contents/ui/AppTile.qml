import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

// Pinned-app tile: icon with a label underneath (Windows 11 "Pinned" grid)
Item {
    id: tile

    property alias iconSource: icon.source
    property alias text: label.text
    property bool showLabel: true
    property int iconSize: 40
    property color textColor: Kirigami.Theme.textColor
    property color hoverColor: Qt.rgba(1, 1, 1, 0.08)
    property real radius: 4
    property real fontScale: 1
    property bool highlighted: false
    property bool draggable: false
    property bool dragging: false
    property bool dragMovedOnce: false

    signal clicked()
    signal contextRequested(var item)
    signal dragMoved(real x, real y)
    signal dragEnded()

    Rectangle {
        anchors.fill: parent
        anchors.margins: 2
        radius: tile.radius
        color: (mouse.containsMouse || tile.highlighted || tile.dragging) ? tile.hoverColor : "transparent"
        border.width: tile.dragging ? 1 : 0
        border.color: Qt.rgba(tile.textColor.r, tile.textColor.g, tile.textColor.b, 0.3)
        Behavior on color { ColorAnimation { duration: 80 } }
    }

    ColumnLayout {
        anchors.centerIn: parent
        width: parent.width - Kirigami.Units.smallSpacing * 2
        spacing: Kirigami.Units.smallSpacing

        Kirigami.Icon {
            id: icon
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: tile.iconSize
            implicitHeight: tile.iconSize
            scale: mouse.pressed && !tile.dragging ? 0.9 : 1
            Behavior on scale { NumberAnimation { duration: 80 } }
        }
        PlasmaComponents.Label {
            id: label
            visible: tile.showLabel
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
            color: tile.textColor
            font.pointSize: Kirigami.Theme.smallFont.pointSize * tile.fontScale
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        pressAndHoldInterval: 350
        cursorShape: tile.dragging ? Qt.ClosedHandCursor : Qt.PointingHandCursor

        // While reordering, keep the list from scrolling instead
        preventStealing: tile.dragging

        onClicked: (m) => {
            if (m.button === Qt.RightButton)
                tile.contextRequested(tile)
            else if (!tile.dragging)
                tile.clicked()
        }
        onPressAndHold: (m) => {
            if (m.button !== Qt.LeftButton)
                return
            if (tile.draggable) {
                tile.dragMovedOnce = false
                tile.dragging = true
            } else {
                tile.contextRequested(tile)      // touch: long-press = right-click
            }
        }
        onPositionChanged: (m) => {
            if (tile.dragging) {
                tile.dragMovedOnce = true
                tile.dragMoved(m.x, m.y)
            }
        }
        onReleased: {
            if (tile.dragging) {
                tile.dragging = false
                tile.dragEnded()
                // Long-press then let go without moving = context menu (touch friendly)
                if (!tile.dragMovedOnce)
                    tile.contextRequested(tile)
            }
        }
    }

    PlasmaComponents.ToolTip.text: label.truncated ? label.text : ""
    PlasmaComponents.ToolTip.visible: mouse.containsMouse && label.truncated
    PlasmaComponents.ToolTip.delay: 600
}
