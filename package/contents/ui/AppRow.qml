import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

// Row item: icon + title + optional subtitle (Recommended, All apps, search results)
Item {
    id: row

    property alias iconSource: icon.source
    property string title: ""
    property string subtitle: ""
    property int iconSize: 28
    property color textColor: Kirigami.Theme.textColor
    property color subtleColor: Qt.rgba(textColor.r, textColor.g, textColor.b, 0.65)
    property color hoverColor: Qt.rgba(1, 1, 1, 0.08)
    property real radius: 4
    property real fontScale: 1
    property bool highlighted: false
    // Show the subtitle on the right of the row instead of under the title
    property bool subtitleRight: false

    signal clicked()
    signal contextRequested(var item)

    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: row.radius
        color: (mouse.containsMouse || row.highlighted) ? row.hoverColor : "transparent"
        Behavior on color { ColorAnimation { duration: 80 } }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Kirigami.Units.largeSpacing
        anchors.rightMargin: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.largeSpacing

        Kirigami.Icon {
            id: icon
            implicitWidth: row.iconSize
            implicitHeight: row.iconSize
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: row.title
                elide: Text.ElideRight
                color: row.textColor
                font.pointSize: Kirigami.Theme.defaultFont.pointSize * row.fontScale
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                visible: row.subtitle.length > 0 && !row.subtitleRight
                text: row.subtitle
                elide: Text.ElideMiddle
                color: row.subtleColor
                font.pointSize: Kirigami.Theme.smallFont.pointSize * row.fontScale
            }
        }
        PlasmaComponents.Label {
            visible: row.subtitleRight && row.subtitle.length > 0
            Layout.maximumWidth: row.width * 0.45
            text: row.subtitle
            elide: Text.ElideMiddle
            horizontalAlignment: Text.AlignRight
            color: row.subtleColor
            font.pointSize: Kirigami.Theme.smallFont.pointSize * row.fontScale
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        pressAndHoldInterval: 450
        onClicked: (m) => m.button === Qt.RightButton ? row.contextRequested(row) : row.clicked()
        onPressAndHold: (m) => { if (m.button === Qt.LeftButton) row.contextRequested(row) }
    }
}
