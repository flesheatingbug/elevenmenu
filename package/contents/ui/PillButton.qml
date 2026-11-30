import QtQuick
import org.kde.plasma.plasmoid
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

// Small rounded button, e.g. "All apps ›" / "‹ Back"
Rectangle {
    id: btn

    property string text: ""
    property string iconName: ""
    property bool iconFirst: false
    property color textColor: Kirigami.Theme.textColor
    property real fontScale: 1
    property string tooltip: ""

    signal clicked()

    implicitHeight: Math.round(Kirigami.Units.gridUnit * 1.6)
    implicitWidth: content.implicitWidth + Kirigami.Units.largeSpacing * 2
    radius: Plasmoid.configuration.tileRadius
    color: mouse.pressed ? Qt.rgba(textColor.r, textColor.g, textColor.b, 0.04)
         : mouse.containsMouse ? Qt.rgba(textColor.r, textColor.g, textColor.b, 0.14)
         : Qt.rgba(textColor.r, textColor.g, textColor.b, 0.07)
    border.width: 1
    border.color: Qt.rgba(textColor.r, textColor.g, textColor.b, 0.08)

    RowLayout {
        id: content
        anchors.centerIn: parent
        spacing: Kirigami.Units.smallSpacing
        layoutDirection: btn.iconFirst ? Qt.LeftToRight : Qt.RightToLeft

        Kirigami.Icon {
            visible: btn.iconName.length > 0
            source: btn.iconName
            implicitWidth: Kirigami.Units.iconSizes.small
            implicitHeight: Kirigami.Units.iconSizes.small
            color: btn.textColor
            isMask: true
        }
        PlasmaComponents.Label {
            visible: btn.text.length > 0
            text: btn.text
            color: btn.textColor
            font.pointSize: Kirigami.Theme.smallFont.pointSize * btn.fontScale
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: btn.clicked()
    }

    PlasmaComponents.ToolTip.text: btn.tooltip
    PlasmaComponents.ToolTip.visible: btn.tooltip.length > 0 && mouse.containsMouse
    PlasmaComponents.ToolTip.delay: 500
}
