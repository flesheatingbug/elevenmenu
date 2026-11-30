import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

MouseArea {
    id: compact

    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property bool hasText: Plasmoid.configuration.buttonText.length > 0 && !vertical
    property bool wasExpanded: false

    Layout.minimumWidth: vertical ? -1 : height + (hasText ? label.implicitWidth + Kirigami.Units.smallSpacing * 2 : 0)
    Layout.minimumHeight: vertical ? width : -1
    Layout.preferredWidth: Layout.minimumWidth
    Layout.preferredHeight: Layout.minimumHeight

    hoverEnabled: true
    Component.onCompleted: root.anchorItem = compact
    onPressed: wasExpanded = root.expanded
    onClicked: {
        if (root.centered)
            root.toggleMenu()
        else
            root.expanded = !wasExpanded
    }

    RowLayout {
        anchors.fill: parent
        spacing: Kirigami.Units.smallSpacing

        Item {
            Layout.fillHeight: true
            Layout.preferredWidth: height

            // Default: the Eleven Menu ring, in the panel's text colour
            RingIcon {
                anchors.fill: parent
                visible: root.usingDefaultIcon
                color: Plasmoid.configuration.iconColor
                diameter: Math.min(width, height) * Plasmoid.configuration.iconSize / 100
            }
            // Or whatever icon the user picked
            Kirigami.Icon {
                anchors.fill: parent
                visible: !root.usingDefaultIcon
                source: Plasmoid.configuration.icon
                active: compact.containsMouse || root.menuShown
            }
        }
        PlasmaComponents.Label {
            id: label
            visible: compact.hasText
            text: Plasmoid.configuration.buttonText
            Layout.rightMargin: Kirigami.Units.smallSpacing
        }
    }
}
