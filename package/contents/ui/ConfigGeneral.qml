import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.iconthemes as KIconThemes

KCM.SimpleKCM {
    property alias cfg_icon: iconField.text
    property alias cfg_buttonText: buttonText.text
    property alias cfg_startInAllApps: startAll.checked

    Kirigami.FormLayout {
        RowLayout {
            Kirigami.FormData.label: i18n("Panel icon:")
            Kirigami.Icon {
                source: iconField.text
                implicitWidth: Kirigami.Units.iconSizes.medium
                implicitHeight: implicitWidth
            }
            QQC2.TextField {
                id: iconField
                Layout.preferredWidth: Kirigami.Units.gridUnit * 12
                placeholderText: "start-here-kde"
            }
            QQC2.Button {
                text: i18n("Choose…")
                icon.name: "document-open"
                onClicked: iconDialog.open()
            }
            KIconThemes.IconDialog {
                id: iconDialog
                onIconNameChanged: if (iconName) iconField.text = iconName
            }
        }
        QQC2.Label {
            text: i18n("Tip: try \"cachyos\", \"start-here-kde\" or an image path")
            opacity: 0.7
            font: Kirigami.Theme.smallFont
        }

        QQC2.TextField {
            id: buttonText
            Kirigami.FormData.label: i18n("Panel label:")
            placeholderText: i18n("(none — icon only)")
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
            text: i18n("Right-click any app to pin or unpin it. Press and hold a pinned app, then drag, to reorder. Drag the corner grip to resize the menu.")
        }
    }
}
