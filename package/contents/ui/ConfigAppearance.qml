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
    property alias cfg_searchStyle: searchStyle.currentIndex
    property alias cfg_layoutStyle: layoutStyle.currentIndex
    property alias cfg_selectionColor: selColor.color

    // One-click looks: colours plus shape
    function applyPreset(bg, fg, acc, opacity, shade, corner, tile, search, look, sel) {
        layoutStyle.currentIndex = look
        selColor.color = sel
        useCustom.checked = true
        customBg.checked = true
        bgColor.color = bg
        textColor.color = fg
        accentColor.color = acc
        bgOpacity.value = opacity
        footerShade.value = shade
        cornerRadius.value = corner
        tileRadius.value = tile
        searchStyle.currentIndex = search
    }

    Kirigami.FormLayout {
        QQC2.ComboBox {
            id: layoutStyle
            Kirigami.FormData.label: i18n("Look:")
            model: [i18n("Windows 11 (pinned grid, recommended, footer)"),
                    i18n("Harbour (sidebar, toolbar, icon grid)"),
                    i18n("Modern (sidebar, pinned tiles, recent, search at the bottom)"),
                    i18n("Neon (sidebar, pinned cards, recommended, places panel)")]
        }
        QQC2.Label {
            visible: layoutStyle.currentIndex === 1
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
            wrapMode: Text.Wrap
            opacity: 0.7
            font: Kirigami.Theme.smallFont
            text: i18n("Tip: the Harbour look works best wider, around 900 × 650 (Layout page, or drag the corner grip).")
        }
        QQC2.Label {
            visible: layoutStyle.currentIndex >= 2
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
            wrapMode: Text.Wrap
            opacity: 0.7
            font: Kirigami.Theme.smallFont
            text: layoutStyle.currentIndex === 2
                  ? i18n("The Modern look is at least 40 grid units wide (about 720 pixels). Around 870 × 660 looks best.")
                  : i18n("The Neon look is at least 56 grid units wide (about 1000 pixels), or 44 without the places panel (Layout page). Around 1270 × 730 looks best.")
        }

        Item { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Colours") }
        QQC2.CheckBox {
            id: useCustom
            text: i18n("Use my own colours (otherwise follow the Plasma theme)")
        }
        KQuickControls.ColorButton {
            id: bgColor
            showAlphaChannel: false
            Kirigami.FormData.label: i18n("Background:")
        }
        KQuickControls.ColorButton {
            id: textColor
            showAlphaChannel: false
            Kirigami.FormData.label: i18n("Text:")
        }
        KQuickControls.ColorButton {
            id: accentColor
            showAlphaChannel: false
            Kirigami.FormData.label: i18n("Accent:")
        }
        KQuickControls.ColorButton {
            id: selColor
            Kirigami.FormData.label: i18n("Selection:")
            showAlphaChannel: false
        }

        // Picking a colour switches own colours on (ignored if this Plasma's ColorButton lacks the signal)
        Connections { target: bgColor; ignoreUnknownSignals: true; function onAccepted() { useCustom.checked = true } }
        Connections { target: textColor; ignoreUnknownSignals: true; function onAccepted() { useCustom.checked = true } }
        Connections { target: accentColor; ignoreUnknownSignals: true; function onAccepted() { useCustom.checked = true } }
        Connections { target: selColor; ignoreUnknownSignals: true; function onAccepted() { useCustom.checked = true } }

        RowLayout {
            Kirigami.FormData.label: i18n("Presets:")
            QQC2.Button {
                text: i18n("Windows 11 dark")
                onClicked: applyPreset("#202020", "#ffffff", "#4cc2ff", 92, 10, 8, 4, 0, 0, "#3d3d3d")
            }
            QQC2.Button {
                text: i18n("Windows 11 light")
                onClicked: applyPreset("#f3f3f3", "#1b1b1b", "#005fb8", 92, 4, 8, 4, 0, 0, "#cfd8e6")
            }
            QQC2.Button {
                text: i18n("CachyOS")
                onClicked: applyPreset("#1a1f24", "#e6f4f1", "#00ccaa", 92, 10, 8, 4, 0, 0, "#1f6f62")
            }
            QQC2.Button {
                text: i18n("Harbour")
                icon.name: "system-file-manager"
                // The whole Harbour look: its layout plus graphite colours, slate selection, boxy search
                onClicked: applyPreset("#2a2b2e", "#e8e8e9", "#5399fa", 100, 17, 10, 6, 1, 1, "#64748b")
            }
        }
        RowLayout {
            QQC2.Button {
                text: i18n("Modern")
                icon.name: "view-list-icons"
                // Modern look: deep slate with a bright blue accent
                onClicked: applyPreset("#1b1e24", "#eef1f5", "#3b8cff", 97, 14, 12, 10, 1, 2, "#1a73f0")
            }
            QQC2.Button {
                text: i18n("Neon Dark")
                icon.name: "view-list-icons"
                // Neon look: near-black navy, blue accent, rounded cards
                onClicked: applyPreset("#171a21", "#e9edf3", "#3d8bff", 96, 16, 14, 10, 1, 3, "#2a72f0")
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
        QQC2.ComboBox {
            id: searchStyle
            Kirigami.FormData.label: i18n("Search box:")
            model: [i18n("Pill (Windows 11)"), i18n("Rounded box with border (Harbour)")]
        }
        QQC2.SpinBox {
            id: fontScale
            Kirigami.FormData.label: i18n("Text size (%):")
            from: 60; to: 200; stepSize: 5
        }
    }
}
