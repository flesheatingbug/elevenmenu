import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

// Rounded search field used by the Modern and Neon looks
Rectangle {
    id: sb

    property color fgColor: Kirigami.Theme.textColor
    property color accent: Kirigami.Theme.highlightColor
    property string placeholder: ""
    property real fontScale: 1
    property real cornerRadius: 8
    property alias input: field
    property alias text: field.text

    signal accepted()
    signal upPressed()
    signal downPressed()
    signal escapePressed()

    implicitHeight: Math.round(Kirigami.Units.gridUnit * 2.3)
    radius: Math.min(cornerRadius, height / 2)
    color: Qt.rgba(fgColor.r, fgColor.g, fgColor.b, field.activeFocus ? 0.09 : 0.06)
    border.width: 1
    border.color: field.activeFocus ? Qt.rgba(accent.r, accent.g, accent.b, 0.7)
                                    : Qt.rgba(fgColor.r, fgColor.g, fgColor.b, 0.08)

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Kirigami.Units.largeSpacing * 2
        anchors.rightMargin: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.largeSpacing * 1.5

        Kirigami.Icon {
            source: "search"
            implicitWidth: Kirigami.Units.iconSizes.smallMedium
            implicitHeight: Kirigami.Units.iconSizes.smallMedium
            color: Qt.rgba(sb.fgColor.r, sb.fgColor.g, sb.fgColor.b, 0.8)
            isMask: true
        }
        TextInput {
            id: field
            Layout.fillWidth: true
            Layout.fillHeight: true
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            selectByMouse: true
            color: sb.fgColor
            selectionColor: sb.accent
            selectedTextColor: Kirigami.Theme.highlightedTextColor
            font.pointSize: Kirigami.Theme.defaultFont.pointSize * sb.fontScale

            PlasmaComponents.Label {
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                visible: field.text.length === 0
                text: sb.placeholder
                color: Qt.rgba(sb.fgColor.r, sb.fgColor.g, sb.fgColor.b, 0.5)
                elide: Text.ElideRight
                font: field.font
            }

            Keys.onReturnPressed: sb.accepted()
            Keys.onEnterPressed: sb.accepted()
            Keys.onUpPressed: sb.upPressed()
            Keys.onDownPressed: sb.downPressed()
            Keys.onEscapePressed: sb.escapePressed()
        }
        Kirigami.Icon {
            visible: field.text.length > 0
            source: "edit-clear"
            implicitWidth: Kirigami.Units.iconSizes.small
            implicitHeight: Kirigami.Units.iconSizes.small
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: field.text = ""
            }
        }
    }
}
