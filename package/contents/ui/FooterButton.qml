import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

// Square icon button for the footer (settings / files / power)
Rectangle {
    id: btn

    property string iconName: ""
    property string tooltip: ""
    property color textColor: Kirigami.Theme.textColor

    signal clicked()

    implicitWidth: Math.round(Kirigami.Units.gridUnit * 2.2)
    implicitHeight: implicitWidth
    radius: Plasmoid.configuration.tileRadius
    color: mouse.containsMouse ? Qt.rgba(textColor.r, textColor.g, textColor.b, 0.1) : "transparent"

    Kirigami.Icon {
        anchors.centerIn: parent
        source: btn.iconName
        implicitWidth: Kirigami.Units.iconSizes.smallMedium
        implicitHeight: Kirigami.Units.iconSizes.smallMedium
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
