import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Dropdown of ready-made choices (+ optionally installed apps), with "Custom command…" as a fallback.
ColumnLayout {
    id: chooser

    // The command string saved in settings
    property string value: ""
    // [{ label, command, icon }]
    property var presets: []
    // [{ label, command, icon }] — installed apps, shared from the page
    property var apps: []
    property bool includeApps: false

    readonly property string customLabel: i18n("Custom command…")
    property bool customMode: false

    spacing: Kirigami.Units.smallSpacing
    Layout.fillWidth: true

    readonly property var entries: {
        let list = presets.slice()
        if (includeApps)
            list = list.concat(apps)
        list.push({ label: customLabel, command: null, icon: "document-edit" })
        return list
    }

    function indexForValue() {
        if (customMode)
            return entries.length - 1
        for (let i = 0; i < entries.length - 1; ++i)
            if (entries[i].command === value)
                return i
        return entries.length - 1   // unknown command → show as custom
    }

    QQC2.ComboBox {
        id: combo
        Layout.fillWidth: true
        model: chooser.entries
        textRole: "label"
        currentIndex: chooser.indexForValue()

        onActivated: (i) => {
            const e = chooser.entries[i]
            if (e.command === null) {
                chooser.customMode = true
                customField.forceActiveFocus()
            } else {
                chooser.customMode = false
                chooser.value = e.command
            }
        }

        delegate: QQC2.ItemDelegate {
            required property var modelData
            required property int index
            width: combo.width
            highlighted: combo.highlightedIndex === index
            contentItem: RowLayout {
                spacing: Kirigami.Units.largeSpacing
                Kirigami.Icon {
                    source: modelData.icon || ""
                    visible: !!modelData.icon
                    implicitWidth: Kirigami.Units.iconSizes.small
                    implicitHeight: Kirigami.Units.iconSizes.small
                }
                QQC2.Label {
                    Layout.fillWidth: true
                    text: modelData.label
                    elide: Text.ElideRight
                }
            }
        }
    }

    QQC2.TextField {
        id: customField
        Layout.fillWidth: true
        visible: combo.currentIndex === chooser.entries.length - 1
        placeholderText: i18n("Type a command, e.g. kitty -e btop")
        text: chooser.value
        onTextEdited: chooser.value = text
    }

    QQC2.Label {
        Layout.fillWidth: true
        visible: !customField.visible && chooser.value.length > 0
        text: chooser.value
        elide: Text.ElideMiddle
        opacity: 0.6
        font: Kirigami.Theme.smallFont
    }
}
