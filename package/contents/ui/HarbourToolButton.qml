import QtQuick
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

// Square toolbar button like Harbour's (active one gets a tint and a small bar underneath)
Item {
    id: tb

    property string iconName: ""
    property string tooltip: ""
    property bool checked: false
    property color fgColor: Kirigami.Theme.textColor
    property real cornerRadius: 6
    // When set, the checked button is tinted with this colour instead of getting the underline
    property color checkedTint: "transparent"
    readonly property bool tinted: checkedTint.a > 0

    signal clicked()

    implicitWidth: Math.round(Kirigami.Units.gridUnit * 2.1)
    implicitHeight: implicitWidth
    opacity: enabled ? 1 : 0.35

    Rectangle {
        anchors.fill: parent
        radius: tb.cornerRadius
        color: tb.checked && tb.tinted ? Qt.rgba(tb.checkedTint.r, tb.checkedTint.g, tb.checkedTint.b, 0.22)
             : tb.checked ? Qt.rgba(tb.fgColor.r, tb.fgColor.g, tb.fgColor.b, 0.10)
             : mouse.containsMouse ? Qt.rgba(tb.fgColor.r, tb.fgColor.g, tb.fgColor.b, 0.07)
             : "transparent"
    }
    Rectangle {
        visible: tb.checked && !tb.tinted
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.bottom
        anchors.topMargin: 3
        width: Math.round(parent.width * 0.45)
        height: 2
        radius: 1
        color: Qt.rgba(tb.fgColor.r, tb.fgColor.g, tb.fgColor.b, 0.45)
    }
    Kirigami.Icon {
        anchors.centerIn: parent
        source: tb.iconName
        implicitWidth: Kirigami.Units.iconSizes.small
        implicitHeight: Kirigami.Units.iconSizes.small
        color: !tb.tinted ? "transparent" : tb.checked ? tb.checkedTint : tb.fgColor
        isMask: tb.tinted
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: tb.enabled
        cursorShape: Qt.PointingHandCursor
        onClicked: tb.clicked()
    }

    PlasmaComponents.ToolTip.text: tb.tooltip
    PlasmaComponents.ToolTip.visible: tb.tooltip.length > 0 && mouse.containsMouse
    PlasmaComponents.ToolTip.delay: 500
}
