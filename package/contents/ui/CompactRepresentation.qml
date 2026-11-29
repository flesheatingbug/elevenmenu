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
    onPressed: wasExpanded = root.expanded
    onClicked: root.expanded = !wasExpanded

    RowLayout {
        anchors.fill: parent
        spacing: Kirigami.Units.smallSpacing

        Item {
            Layout.fillHeight: true
            Layout.preferredWidth: height

            // Default: the Eleven Menu ring, in the panel's text colour
            RingIcon {
                anchors.fill: parent
                anchors.margins: Math.round(parent.height * 0.08)
                visible: root.usingDefaultIcon
                color: Kirigami.Theme.textColor
                opacity: compact.containsMouse || root.expanded ? 1 : 0.92
            }
            // Or whatever icon the user picked
            Kirigami.Icon {
                anchors.fill: parent
                visible: !root.usingDefaultIcon
                source: Plasmoid.configuration.icon
                active: compact.containsMouse || root.expanded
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
