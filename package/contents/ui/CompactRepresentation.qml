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

        Kirigami.Icon {
            Layout.fillHeight: true
            Layout.preferredWidth: height
            source: root.usingDefaultIcon ? root.defaultIcon : Plasmoid.configuration.icon
            // The bundled ring follows the panel's text colour (white on dark, dark on light)
            isMask: root.usingDefaultIcon
            color: Kirigami.Theme.textColor
            active: compact.containsMouse || root.expanded
        }
        PlasmaComponents.Label {
            id: label
            visible: compact.hasText
            text: Plasmoid.configuration.buttonText
            Layout.rightMargin: Kirigami.Units.smallSpacing
        }
    }
}
