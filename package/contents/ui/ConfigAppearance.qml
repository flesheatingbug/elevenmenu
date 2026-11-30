import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQuickControls

KCM.SimpleKCM {
    property alias cfg_useCustomColors: useCustom.checked
    property alias cfg_backgroundColor: bgColor.color
    property alias cfg_textColor: textColor.color
    property alias cfg_accentColor: accentColor.color
    property alias cfg_customBackground: customBg.checked
    property alias cfg_backgroundOpacity: bgOpacity.value
    property alias cfg_cornerRadius: cornerRadius.value
    property alias cfg_tileRadius: tileRadius.value
    property alias cfg_footerShade: footerShade.value
    property alias cfg_fontScale: fontScale.value

    Kirigami.FormLayout {
        Item { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Colours") }
        QQC2.CheckBox {
            id: useCustom
            text: i18n("Use my own colours (otherwise follow the Plasma theme)")
        }
        KQuickControls.ColorButton {
            id: bgColor
            showAlphaChannel: false
            // Picking a colour switches own colours on
            onAccepted: useCustom.checked = true
            Kirigami.FormData.label: i18n("Background:")
        }
        KQuickControls.ColorButton {
            id: textColor
            showAlphaChannel: false
            // Picking a colour switches own colours on
            onAccepted: useCustom.checked = true
            Kirigami.FormData.label: i18n("Text:")
        }
        KQuickControls.ColorButton {
            id: accentColor
            showAlphaChannel: false
            // Picking a colour switches own colours on
            onAccepted: useCustom.checked = true
            Kirigami.FormData.label: i18n("Accent:")
        }
        RowLayout {
            Kirigami.FormData.label: i18n("Presets:")
            QQC2.Button {
                text: i18n("Windows 11 dark")
                onClicked: { useCustom.checked = true; bgColor.color = "#202020"; textColor.color = "#ffffff"; accentColor.color = "#4cc2ff"; customBg.checked = true }
            }
            QQC2.Button {
                text: i18n("Windows 11 light")
                onClicked: { useCustom.checked = true; bgColor.color = "#f3f3f3"; textColor.color = "#1b1b1b"; accentColor.color = "#005fb8"; customBg.checked = true }
            }
            QQC2.Button {
                text: i18n("CachyOS")
                onClicked: { useCustom.checked = true; bgColor.color = "#1a1f24"; textColor.color = "#e6f4f1"; accentColor.color = "#00ccaa"; customBg.checked = true }
            }
        }

        Item { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Background") }
        QQC2.CheckBox {
            id: customBg
            text: useCustom.checked ? i18n("Draw my own background layer (always on with your own colours)")
                                    : i18n("Draw my own background layer")
            enabled: !useCustom.checked
        }
        RowLayout {
            Kirigami.FormData.label: i18n("Opacity:")
            enabled: customBg.checked || useCustom.checked
            QQC2.Slider { id: bgOpacity; from: 0; to: 100; stepSize: 1; Layout.preferredWidth: Kirigami.Units.gridUnit * 10 }
            QQC2.Label { text: Math.round(bgOpacity.value) + "%" }
        }
        RowLayout {
            Kirigami.FormData.label: i18n("Footer shade:")
            QQC2.Slider { id: footerShade; from: 0; to: 50; stepSize: 1; Layout.preferredWidth: Kirigami.Units.gridUnit * 10 }
            QQC2.Label { text: Math.round(footerShade.value) + "%" }
        }

        Item { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Shape and text") }
        QQC2.SpinBox {
            id: cornerRadius
            Kirigami.FormData.label: i18n("Menu corner radius:")
            from: 0; to: 40
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
            wrapMode: Text.Wrap
            opacity: 0.7
            font: Kirigami.Theme.smallFont
            text: i18n("Rounds the menu's own background. Plasma's popup frame and shadow keep your theme's corners, so very small or very large values may show a little of it at the corners.")
        }
        QQC2.SpinBox {
            id: tileRadius
            Kirigami.FormData.label: i18n("Tile corner radius:")
            from: 0; to: 24
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
            wrapMode: Text.Wrap
            opacity: 0.7
            font: Kirigami.Theme.smallFont
            text: i18n("Rounds buttons, the search results and app highlights.")
        }
        QQC2.SpinBox {
            id: fontScale
            Kirigami.FormData.label: i18n("Text size (%):")
            from: 60; to: 200; stepSize: 5
        }
    }
}
