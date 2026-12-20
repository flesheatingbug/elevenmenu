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
    // 0 = plain (hover highlight), 1 = rounded chip behind the icon (Modern look),
    // 2 = the whole tile is a card with an accent outline on hover (Neon look)
    property int tileStyle: 0
    property color accentColor: Kirigami.Theme.highlightColor
    readonly property bool hot: mouse.containsMouse || tile.highlighted || tile.dragging

    signal clicked()
    signal contextRequested(var item)
    signal dragMoved(real x, real y)
    signal dragEnded()

    Rectangle {
        anchors.fill: parent
        anchors.margins: tile.tileStyle === 2 ? Kirigami.Units.smallSpacing * 1.5 : 2
        radius: tile.radius
        visible: tile.tileStyle !== 1 || tile.dragging
        color: tile.tileStyle === 2
               ? (tile.hot ? Qt.rgba(tile.accentColor.r, tile.accentColor.g, tile.accentColor.b, 0.12)
                           : Qt.rgba(tile.textColor.r, tile.textColor.g, tile.textColor.b, 0.045))
               : (tile.hot ? tile.hoverColor : "transparent")
        border.width: tile.tileStyle === 2 ? (tile.hot ? 2 : 1) : (tile.dragging ? 1 : 0)
        border.color: tile.tileStyle === 2
                      ? (tile.hot ? tile.accentColor : Qt.rgba(tile.textColor.r, tile.textColor.g, tile.textColor.b, 0.06))
                      : Qt.rgba(tile.textColor.r, tile.textColor.g, tile.textColor.b, 0.3)
        Behavior on color { ColorAnimation { duration: 80 } }
    }

    ColumnLayout {
        anchors.centerIn: parent
        width: parent.width - Kirigami.Units.smallSpacing * 2
        spacing: Kirigami.Units.smallSpacing

        Item {
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: tile.tileStyle === 1 ? Math.round(tile.iconSize * 1.6) : tile.iconSize
            implicitHeight: implicitWidth

            // Modern look: rounded square behind the icon
            Rectangle {
                anchors.fill: parent
                visible: tile.tileStyle === 1
                radius: Math.max(tile.radius, Math.round(width * 0.18))
                color: Qt.rgba(tile.textColor.r, tile.textColor.g, tile.textColor.b, tile.hot ? 0.12 : 0.06)
                border.width: 1
                border.color: tile.hot ? Qt.rgba(tile.accentColor.r, tile.accentColor.g, tile.accentColor.b, 0.6)
                                       : Qt.rgba(tile.textColor.r, tile.textColor.g, tile.textColor.b, 0.05)
                Behavior on color { ColorAnimation { duration: 80 } }
            }
            Kirigami.Icon {
                id: icon
                anchors.centerIn: parent
                implicitWidth: tile.iconSize
                implicitHeight: tile.iconSize
                scale: mouse.pressed && !tile.dragging ? 0.9 : 1
                Behavior on scale { NumberAnimation { duration: 80 } }
            }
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
