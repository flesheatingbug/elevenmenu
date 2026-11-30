import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

// Sidebar entry in the Harbour layout (like Harbour's Places list)
Rectangle {
    id: si

    property string label: ""
    property var iconSource: ""
    property bool selected: false
    property color fgColor: Kirigami.Theme.textColor
    property color hoverColor: Qt.rgba(1, 1, 1, 0.06)
    property color selColor: "#64748b"
    property real fontScale: 1
    property real cornerRadius: 6

    signal activated()

    // White text on dark selections, dark text on light ones
    readonly property color selTextColor: (0.299 * selColor.r + 0.587 * selColor.g + 0.114 * selColor.b) < 0.6 ? "#ffffff" : "#111111"

    Layout.fillWidth: true
    Layout.leftMargin: Kirigami.Units.largeSpacing
    Layout.rightMargin: Kirigami.Units.largeSpacing
    implicitHeight: Math.round(Kirigami.Units.gridUnit * 2.1)
    radius: cornerRadius
    color: selected ? selColor : (mouse.containsMouse ? hoverColor : "transparent")

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Kirigami.Units.largeSpacing * 1.5
        anchors.rightMargin: Kirigami.Units.smallSpacing
        spacing: Kirigami.Units.largeSpacing * 1.5

        Kirigami.Icon {
            source: si.iconSource
            implicitWidth: Kirigami.Units.iconSizes.small
            implicitHeight: Kirigami.Units.iconSizes.small
        }
        PlasmaComponents.Label {
            Layout.fillWidth: true
            text: si.label
            elide: Text.ElideRight
            color: si.selected ? si.selTextColor : si.fgColor
            font.pointSize: Kirigami.Theme.defaultFont.pointSize * si.fontScale
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: si.activated()
    }
}
