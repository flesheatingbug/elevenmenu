import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

// Small grey section heading in the Harbour sidebar ("Apps", "Categories", "System")
PlasmaComponents.Label {
    property color labelColor: Kirigami.Theme.disabledTextColor
    property real fontScale: 1

    Layout.fillWidth: true
    Layout.leftMargin: Kirigami.Units.largeSpacing * 2.5
    Layout.topMargin: Kirigami.Units.largeSpacing * 1.5
    Layout.bottomMargin: Kirigami.Units.smallSpacing
    color: labelColor
    elide: Text.ElideRight
    font.pointSize: Kirigami.Theme.smallFont.pointSize * fontScale
}
