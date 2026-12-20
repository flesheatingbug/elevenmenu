import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

// Sidebar entry for the Modern and Neon looks: a line icon and a label,
// filled with the selection colour when it's the current page
Rectangle {
    id: ni

    property string label: ""
    property var iconSource: ""
    property bool selected: false
    property color fgColor: Kirigami.Theme.textColor
    property color labelColor: fgColor
    property color hoverColor: Qt.rgba(1, 1, 1, 0.06)
    property color selColor: Kirigami.Theme.highlightColor
    property real fontScale: 1
    property real cornerRadius: 8
    property real rowHeight: Kirigami.Units.gridUnit * 2.4
    property int iconSize: Kirigami.Units.iconSizes.smallMedium
    // Single-colour line icons that follow the text colour
    property bool maskIcon: true

    signal activated()

    // White text on dark selections, dark text on light ones
    readonly property color selTextColor: (0.299 * selColor.r + 0.587 * selColor.g + 0.114 * selColor.b) < 0.6 ? "#ffffff" : "#111111"
    readonly property color contentColor: selected ? selTextColor : labelColor

    Layout.fillWidth: true
    implicitHeight: Math.round(rowHeight)
    radius: cornerRadius
    color: selected ? selColor : (mouse.containsMouse ? hoverColor : "transparent")
    Behavior on color { ColorAnimation { duration: 80 } }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Kirigami.Units.largeSpacing * 2
        anchors.rightMargin: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.largeSpacing * 2

        Kirigami.Icon {
            source: ni.iconSource
            implicitWidth: ni.iconSize
            implicitHeight: ni.iconSize
            isMask: ni.maskIcon
            color: ni.selected ? ni.selTextColor : ni.fgColor
        }
        PlasmaComponents.Label {
            Layout.fillWidth: true
            text: ni.label
            elide: Text.ElideRight
            color: ni.contentColor
            font.pointSize: Kirigami.Theme.defaultFont.pointSize * ni.fontScale
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: ni.activated()
    }
}
