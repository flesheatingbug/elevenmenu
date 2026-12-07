import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.iconthemes as KIconThemes
import org.kde.kquickcontrols as KQuickControls

KCM.SimpleKCM {
    property alias cfg_icon: iconField.text
    property alias cfg_iconColor: ringColor.color
    property alias cfg_iconSize: ringSize.value
    property alias cfg_buttonText: buttonText.text
    property alias cfg_startInAllApps: startAll.checked
    property alias cfg_centerMenu: centerMenu.checked

    Kirigami.FormLayout {
        RowLayout {
            Kirigami.FormData.label: i18n("Panel icon:")
            Rectangle {
                // dark tile so the (white) ring is visible in the preview
                implicitWidth: Kirigami.Units.iconSizes.large
                implicitHeight: implicitWidth
                radius: 4
                color: iconField.text.length === 0 ? "#202028" : "transparent"
                RingIcon {
                    anchors.fill: parent
                    visible: iconField.text.length === 0
                    color: ringColor.color
                    diameter: Math.min(width, height) * ringSize.value / 100
                }
                Kirigami.Icon {
                    anchors.fill: parent
                    visible: iconField.text.length > 0
                    source: iconField.text
                }
            }
            QQC2.TextField {
                id: iconField
                Layout.preferredWidth: Kirigami.Units.gridUnit * 12
                placeholderText: i18n("Default (ring)")
            }
            QQC2.Button {
                text: i18n("Choose…")
                icon.name: "document-open"
                onClicked: iconDialog.open()
            }
            QQC2.Button {
                text: i18n("Default")
                icon.name: "edit-undo"
                enabled: iconField.text.length > 0
                onClicked: iconField.text = ""
            }
            KIconThemes.IconDialog {
                id: iconDialog
                onIconNameChanged: if (iconName) iconField.text = iconName
            }
        }
        QQC2.Label {
            text: i18n("Leave empty for the Eleven Menu ring, or try \"cachyos\", \"start-here-kde\" or an image path")
            opacity: 0.7
            font: Kirigami.Theme.smallFont
        }

        KQuickControls.ColorButton {
            id: ringColor
            Kirigami.FormData.label: i18n("Ring colour:")
            enabled: iconField.text.length === 0
        }
        RowLayout {
            Kirigami.FormData.label: i18n("Ring size:")
            enabled: iconField.text.length === 0
            QQC2.Slider { id: ringSize; from: 20; to: 100; stepSize: 1; Layout.preferredWidth: Kirigami.Units.gridUnit * 10 }
            QQC2.Label { text: i18n("%1% of panel", Math.round(ringSize.value)) }
        }

        QQC2.TextField {
            id: buttonText
            Kirigami.FormData.label: i18n("Panel label:")
            placeholderText: i18n("(none — icon only)")
        }

        QQC2.CheckBox {
            id: centerMenu
            Kirigami.FormData.label: i18n("Position:")
            text: i18n("Centre the menu on screen")
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
            wrapMode: Text.Wrap
            opacity: 0.7
            font: Kirigami.Theme.smallFont
            text: centerMenu.checked
                  ? i18n("Opens in the middle of the panel's edge, like Windows 11, wherever the button sits on the panel.")
                  : i18n("Opens next to the panel button (Plasma's normal popup).")
        }

        QQC2.CheckBox {
            id: startAll
            Kirigami.FormData.label: i18n("Behaviour:")
            text: i18n("Open straight to \"All apps\"")
        }

        Item { Kirigami.FormData.isSection: true }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.Wrap
            opacity: 0.8
            text: i18n("Right-click any app to pin it to Start or the task manager. Press and hold a pinned app, then drag, to reorder. Drag the corner grip to resize the menu.")
        }
    }
}
