import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

// Accent-coloured text link with a chevron ("See all ›", "More ›")
Item {
    id: ll

    property string text: ""
    property color linkColor: Kirigami.Theme.linkColor
    property real fontScale: 1

    signal clicked()

    implicitWidth: row.implicitWidth + Kirigami.Units.smallSpacing * 2
    implicitHeight: Math.round(Kirigami.Units.gridUnit * 1.6)

    Rectangle {
        anchors.fill: parent
        radius: 4
        color: mouse.containsMouse ? Qt.rgba(ll.linkColor.r, ll.linkColor.g, ll.linkColor.b, 0.12) : "transparent"
    }
    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: Kirigami.Units.smallSpacing
        PlasmaComponents.Label {
            text: ll.text
            color: ll.linkColor
            font.pointSize: Kirigami.Theme.defaultFont.pointSize * ll.fontScale
        }
        Kirigami.Icon {
            source: "go-next"
            implicitWidth: Kirigami.Units.iconSizes.small
            implicitHeight: Kirigami.Units.iconSizes.small
            isMask: true
            color: ll.linkColor
        }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: ll.clicked()
    }
}
