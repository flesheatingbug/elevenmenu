import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import org.kde.coreaddons as KCoreAddons

// Harbour layout: a Places-style sidebar, a toolbar with search, a breadcrumb bar,
// an icon grid (or list) and a status bar with an item count and icon-size slider.
// Uses `root` (main.qml), `full` and `powerMenu` (FullRepresentation.qml) from the creating context.
Item {
    id: hv

    readonly property var cfg: Plasmoid.configuration

    // Colours handed down from the menu
    property color fgColor: Kirigami.Theme.textColor
    property color subtleColor: Qt.rgba(fgColor.r, fgColor.g, fgColor.b, 0.65)
    property color hoverColor: Qt.rgba(fgColor.r, fgColor.g, fgColor.b, 0.07)
    property color accent: Kirigami.Theme.highlightColor
    property color selColor: "#64748b"
    property real fontScale: 1

    property alias searchInput: hSearch
    readonly property string searchText: hSearch.text
    readonly property bool searching: hSearch.text.length > 0

    // "pinned" | "all" | "recent" | "cat:<category name>"
    property string section: "pinned"
    property var history: []

    readonly property int catRow: section.indexOf("cat:") === 0 ? catRowByName(section.substring(4)) : -1
    function catRowByName(name) {
        const m = root.rootModel
        for (let i = 0; i < m.count; ++i) {
            if (i !== root.allAppsRow && m.data(m.index(i, 0), Qt.DisplayRole) === name)
                return i
        }
        return -1
    }

    readonly property var currentModel: searching ? full.searchModel
        : section === "pinned" ? root.rootModel.favoritesModel
        : section === "all" ? root.allAppsModel
        : section === "recent" ? root.recentModel
        : (catRow >= 0 ? root.rootModel.modelForRow(catRow) : root.allAppsModel)

    readonly property string sectionTitle: section === "pinned" ? i18n("Pinned")
        : section === "all" ? i18n("All apps")
        : section === "recent" ? (cfg.recommendedMode === 1 ? i18n("Recent apps") : i18n("Recent files"))
        : section.substring(4)

    readonly property bool listMode: cfg.harbourViewMode === 1
    readonly property bool pinnedView: section === "pinned" && !searching
    readonly property bool showSubtitles: section === "recent" || searching
    readonly property int itemCount: currentModel ? currentModel.count : 0

    function go(sec) {
        hSearch.text = ""
        if (sec === section)
            return
        const h = history.slice()
        h.push(section)
        history = h
        section = sec
        cfg.harbourSection = sec
        grid.positionViewAtBeginning()
        list.positionViewAtBeginning()
    }
    function back() {
        if (hSearch.text.length > 0) {
            hSearch.text = ""
            return
        }
        if (history.length === 0)
            return
        const h = history.slice()
        section = h.pop()
        history = h
        cfg.harbourSection = section
    }
    function reset() {
        history = []
        section = cfg.harbourSection.length > 0 ? cfg.harbourSection : "pinned"
        hSearch.text = ""
        grid.currentIndex = 0
        list.currentIndex = 0
        grid.positionViewAtBeginning()
        list.positionViewAtBeginning()
    }
    function launchCurrent() {
        if (itemCount === 0)
            return
        const i = listMode ? list.currentIndex : grid.currentIndex
        root.launch(currentModel, Math.max(0, i))
    }

    KCoreAddons.KUser { id: kuser }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // ===================== Sidebar =====================
        Item {
            id: sidebar
            Layout.fillHeight: true
            Layout.preferredWidth: Math.round(Math.max(Kirigami.Units.gridUnit * 11,
                                                      Math.min(hv.width * 0.3, Kirigami.Units.gridUnit * 15)))

            // Darker sidebar shade, reaching the popup's left/top/bottom edges.
            // Clipped on the right so only the outer corners are rounded.
            Item {
                x: -full.edgeL
                y: -full.edgeT
                width: parent.width + full.edgeL
                height: parent.height + full.edgeT + full.edgeB
                clip: true
                Rectangle {
                    width: parent.width + radius
                    height: parent.height
                    radius: full.drawLayer ? hv.cfg.cornerRadius : 0
                    color: Qt.rgba(0, 0, 0, hv.cfg.footerShade / 100)
                    antialiasing: true
                }
            }
            Rectangle {
                anchors.right: parent.right
                y: -full.edgeT
                width: 1
                height: parent.height + full.edgeT + full.edgeB
                color: Qt.rgba(hv.fgColor.r, hv.fgColor.g, hv.fgColor.b, 0.06)
            }

            Flickable {
                id: sideFlick
                anchors.fill: parent
                anchors.topMargin: Kirigami.Units.largeSpacing
                anchors.bottomMargin: Kirigami.Units.largeSpacing
                contentHeight: sideCol.implicitHeight
                clip: true
                flickableDirection: Flickable.VerticalFlick
                boundsBehavior: Flickable.DragOverBounds
                QQC2.ScrollBar.vertical: PlasmaComponents.ScrollBar {}

                ColumnLayout {
                    id: sideCol
                    width: sideFlick.width
                    spacing: 2

                    // Header: user (Harbour shows its own name here)
                    Item {
                        visible: hv.cfg.showUser
                        Layout.fillWidth: true
                        Layout.bottomMargin: Kirigami.Units.largeSpacing
                        implicitHeight: Math.round(Kirigami.Units.gridUnit * 2.6)

                        Rectangle {
                            anchors.fill: parent
                            anchors.leftMargin: Kirigami.Units.largeSpacing
                            anchors.rightMargin: Kirigami.Units.largeSpacing
                            radius: hv.cfg.tileRadius
                            color: userMouse.containsMouse ? hv.hoverColor : "transparent"
                        }
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: Kirigami.Units.largeSpacing * 2
                            anchors.rightMargin: Kirigami.Units.largeSpacing * 2
                            spacing: Kirigami.Units.largeSpacing
                            Kirigami.Avatar {
                                Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                                Layout.preferredHeight: Kirigami.Units.iconSizes.medium
                                source: kuser.faceIconUrl
                                name: kuser.fullName || kuser.loginName
                            }
                            PlasmaComponents.Label {
                                Layout.fillWidth: true
                                text: kuser.fullName || kuser.loginName
                                elide: Text.ElideRight
                                color: hv.fgColor
                                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.25 * hv.fontScale
                            }
                        }
                        MouseArea {
                            id: userMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.run(hv.cfg.userCommand)
                        }
                    }

                    // ---- Apps ----
                    HarbourSectionLabel { text: i18n("Apps"); labelColor: hv.subtleColor; fontScale: hv.fontScale }
                    HarbourSideItem {
                        visible: hv.cfg.showPinned
                        label: i18n("Pinned"); iconSource: "window-pin"
                        selected: hv.section === "pinned" && !hv.searching
                        fgColor: hv.fgColor; hoverColor: hv.hoverColor; selColor: hv.selColor
                        fontScale: hv.fontScale; cornerRadius: hv.cfg.tileRadius
                        onActivated: hv.go("pinned")
                    }
                    HarbourSideItem {
                        label: i18n("All apps"); iconSource: "view-list-icons"
                        selected: hv.section === "all" && !hv.searching
                        fgColor: hv.fgColor; hoverColor: hv.hoverColor; selColor: hv.selColor
                        fontScale: hv.fontScale; cornerRadius: hv.cfg.tileRadius
                        onActivated: hv.go("all")
                    }
                    HarbourSideItem {
                        visible: hv.cfg.showRecommended
                        label: hv.cfg.recommendedMode === 1 ? i18n("Recent apps") : i18n("Recent files")
                        iconSource: "document-open-recent"
                        selected: hv.section === "recent" && !hv.searching
                        fgColor: hv.fgColor; hoverColor: hv.hoverColor; selColor: hv.selColor
                        fontScale: hv.fontScale; cornerRadius: hv.cfg.tileRadius
                        onActivated: hv.go("recent")
                    }

                    // ---- Categories ----
                    HarbourSectionLabel {
                        visible: root.hasCategories
                        text: i18n("Categories"); labelColor: hv.subtleColor; fontScale: hv.fontScale
                    }
                    Repeater {
                        model: root.hasCategories ? root.rootModel : null
                        delegate: HarbourSideItem {
                            readonly property var catModel: root.rootModel.modelForRow(index)
                            readonly property string catName: model.display || ""
                            visible: index !== root.allAppsRow && catModel !== null && catModel.count > 0
                            label: catName
                            iconSource: model.decoration
                            selected: hv.section === "cat:" + catName && !hv.searching
                            fgColor: hv.fgColor; hoverColor: hv.hoverColor; selColor: hv.selColor
                            fontScale: hv.fontScale; cornerRadius: hv.cfg.tileRadius
                            onActivated: hv.go("cat:" + catName)
                        }
                    }

                    // ---- System ----
                    HarbourSectionLabel {
                        visible: hv.cfg.showFooter
                        text: i18n("System"); labelColor: hv.subtleColor; fontScale: hv.fontScale
                    }
                    HarbourSideItem {
                        visible: hv.cfg.showFooter && hv.cfg.showFilesButton
                        label: i18n("Files"); iconSource: "system-file-manager"
                        fgColor: hv.fgColor; hoverColor: hv.hoverColor; selColor: hv.selColor
                        fontScale: hv.fontScale; cornerRadius: hv.cfg.tileRadius
                        onActivated: root.run(hv.cfg.filesCommand)
                    }
                    HarbourSideItem {
                        visible: hv.cfg.showFooter && hv.cfg.showSettingsButton
                        label: i18n("Settings"); iconSource: "configure"
                        fgColor: hv.fgColor; hoverColor: hv.hoverColor; selColor: hv.selColor
                        fontScale: hv.fontScale; cornerRadius: hv.cfg.tileRadius
                        onActivated: root.run(hv.cfg.settingsCommand)
                    }
                    HarbourSideItem {
                        visible: hv.cfg.showFooter && hv.cfg.showLock
                        label: i18n("Lock"); iconSource: "system-lock-screen"
                        fgColor: hv.fgColor; hoverColor: hv.hoverColor; selColor: hv.selColor
                        fontScale: hv.fontScale; cornerRadius: hv.cfg.tileRadius
                        onActivated: root.run(hv.cfg.lockCommand)
                    }
                    HarbourSideItem {
                        visible: hv.cfg.showFooter && hv.cfg.showSleep
                        label: i18n("Sleep"); iconSource: "system-suspend"
                        fgColor: hv.fgColor; hoverColor: hv.hoverColor; selColor: hv.selColor
                        fontScale: hv.fontScale; cornerRadius: hv.cfg.tileRadius
                        onActivated: root.run(hv.cfg.sleepCommand)
                    }
                    HarbourSideItem {
                        visible: hv.cfg.showFooter && hv.cfg.showLogout
                        label: i18n("Sign out"); iconSource: "system-log-out"
                        fgColor: hv.fgColor; hoverColor: hv.hoverColor; selColor: hv.selColor
                        fontScale: hv.fontScale; cornerRadius: hv.cfg.tileRadius
                        onActivated: root.run(hv.cfg.logoutCommand)
                    }
                    HarbourSideItem {
                        visible: hv.cfg.showFooter && hv.cfg.showRestart
                        label: i18n("Restart"); iconSource: "system-reboot"
                        fgColor: hv.fgColor; hoverColor: hv.hoverColor; selColor: hv.selColor
                        fontScale: hv.fontScale; cornerRadius: hv.cfg.tileRadius
                        onActivated: root.run(hv.cfg.restartCommand)
                    }
                    HarbourSideItem {
                        visible: hv.cfg.showFooter && hv.cfg.showShutdown
                        label: i18n("Shut down"); iconSource: "system-shutdown"
                        fgColor: hv.fgColor; hoverColor: hv.hoverColor; selColor: hv.selColor
                        fontScale: hv.fontScale; cornerRadius: hv.cfg.tileRadius
                        onActivated: root.run(hv.cfg.shutdownCommand)
                    }
                }
            }
        }

        // ===================== Main area =====================
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            // ---- Toolbar: search + view buttons ----
            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.largeSpacing * 2
                Layout.rightMargin: Kirigami.Units.largeSpacing * 2.5
                Layout.topMargin: Kirigami.Units.largeSpacing * 1.5
                spacing: Kirigami.Units.smallSpacing

                Rectangle {
                    id: hSearchBox
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.round(Kirigami.Units.gridUnit * 2.1)
                    radius: Math.min(hv.cfg.tileRadius + 2, height / 2)
                    color: Qt.rgba(hv.fgColor.r, hv.fgColor.g, hv.fgColor.b, hSearch.activeFocus ? 0.09 : 0.06)
                    border.width: 1
                    border.color: hSearch.activeFocus ? Qt.rgba(hv.accent.r, hv.accent.g, hv.accent.b, 0.7)
                                                      : Qt.rgba(hv.fgColor.r, hv.fgColor.g, hv.fgColor.b, 0.09)

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Kirigami.Units.largeSpacing * 1.5
                        anchors.rightMargin: Kirigami.Units.largeSpacing
                        spacing: Kirigami.Units.largeSpacing

                        Kirigami.Icon {
                            source: "search"
                            implicitWidth: Kirigami.Units.iconSizes.small
                            implicitHeight: Kirigami.Units.iconSizes.small
                            color: hv.subtleColor
                            isMask: true
                        }
                        TextInput {
                            id: hSearch
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            verticalAlignment: TextInput.AlignVCenter
                            clip: true
                            selectByMouse: true
                            color: hv.fgColor
                            selectionColor: hv.accent
                            selectedTextColor: Kirigami.Theme.highlightedTextColor
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize * hv.fontScale

                            PlasmaComponents.Label {
                                anchors.fill: parent
                                verticalAlignment: Text.AlignVCenter
                                visible: hSearch.text.length === 0
                                text: hv.cfg.searchPlaceholder.length > 0 ? hv.cfg.searchPlaceholder
                                      : i18n("Search apps, settings and files…")
                                color: Qt.rgba(hv.fgColor.r, hv.fgColor.g, hv.fgColor.b, 0.45)
                                elide: Text.ElideRight
                                font: hSearch.font
                            }

                            onTextChanged: {
                                root.runnerModel.query = text
                                grid.currentIndex = 0
                                list.currentIndex = 0
                            }
                            Keys.onReturnPressed: hv.launchCurrent()
                            Keys.onEnterPressed: hv.launchCurrent()
                            Keys.onDownPressed: hv.listMode ? list.incrementCurrentIndex() : grid.moveCurrentIndexDown()
                            Keys.onUpPressed: hv.listMode ? list.decrementCurrentIndex() : grid.moveCurrentIndexUp()
                            Keys.onEscapePressed: {
                                if (text.length > 0)
                                    text = ""
                                else
                                    root.expanded = false
                            }
                        }
                        Kirigami.Icon {
                            visible: hSearch.text.length > 0
                            source: "edit-clear"
                            implicitWidth: Kirigami.Units.iconSizes.small
                            implicitHeight: Kirigami.Units.iconSizes.small
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: hSearch.text = ""
                            }
                        }
                    }
                }

                Item { implicitWidth: Kirigami.Units.largeSpacing }

                HarbourToolButton {
                    iconName: "view-list-icons"
                    tooltip: i18n("Icons")
                    checked: !hv.listMode
                    fgColor: hv.fgColor; cornerRadius: hv.cfg.tileRadius
                    onClicked: hv.cfg.harbourViewMode = 0
                }
                HarbourToolButton {
                    iconName: "view-list-details"
                    tooltip: i18n("List")
                    checked: hv.listMode
                    fgColor: hv.fgColor; cornerRadius: hv.cfg.tileRadius
                    onClicked: hv.cfg.harbourViewMode = 1
                }
                HarbourToolButton {
                    iconName: "configure"
                    tooltip: i18n("Configure Eleven Menu…")
                    fgColor: hv.fgColor; cornerRadius: hv.cfg.tileRadius
                    onClicked: {
                        root.expanded = false
                        const a = Plasmoid.internalAction("configure")
                        if (a)
                            a.trigger()
                    }
                }
                HarbourToolButton {
                    id: hPower
                    visible: hv.cfg.showLock || hv.cfg.showSleep || hv.cfg.showLogout || hv.cfg.showRestart || hv.cfg.showShutdown
                    iconName: "system-shutdown"
                    tooltip: i18n("Power")
                    fgColor: hv.fgColor; cornerRadius: hv.cfg.tileRadius
                    onClicked: powerMenu.popup(hPower, 0, hPower.height)
                }
            }

            // ---- Breadcrumb bar: back / up / path ----
            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.largeSpacing * 1.5
                Layout.rightMargin: Kirigami.Units.largeSpacing * 2.5
                Layout.topMargin: Kirigami.Units.largeSpacing * 1.5
                spacing: Kirigami.Units.smallSpacing

                HarbourToolButton {
                    iconName: "go-previous"
                    tooltip: i18n("Back")
                    enabled: hv.history.length > 0 || hv.searching
                    fgColor: hv.fgColor; cornerRadius: hv.cfg.tileRadius
                    onClicked: hv.back()
                }
                HarbourToolButton {
                    iconName: "go-up"
                    tooltip: i18n("All apps")
                    enabled: hv.section !== "all" || hv.searching
                    fgColor: hv.fgColor; cornerRadius: hv.cfg.tileRadius
                    onClicked: hv.go("all")
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.leftMargin: Kirigami.Units.smallSpacing
                    Layout.preferredHeight: Math.round(Kirigami.Units.gridUnit * 2.1)
                    radius: Math.min(hv.cfg.tileRadius + 2, height / 2)
                    color: Qt.rgba(hv.fgColor.r, hv.fgColor.g, hv.fgColor.b, 0.04)
                    border.width: 1
                    border.color: Qt.rgba(hv.fgColor.r, hv.fgColor.g, hv.fgColor.b, 0.08)

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Kirigami.Units.largeSpacing * 1.5
                        anchors.rightMargin: Kirigami.Units.largeSpacing
                        spacing: Kirigami.Units.largeSpacing

                        Kirigami.Icon {
                            source: hv.searching ? "search" : "view-list-icons"
                            implicitWidth: Kirigami.Units.iconSizes.small
                            implicitHeight: Kirigami.Units.iconSizes.small
                        }
                        PlasmaComponents.Label {
                            text: i18n("Apps")
                            color: hv.fgColor
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize * hv.fontScale
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: hv.go("all")
                            }
                        }
                        PlasmaComponents.Label {
                            text: "›"
                            color: hv.subtleColor
                            visible: crumb.visible
                        }
                        PlasmaComponents.Label {
                            id: crumb
                            Layout.fillWidth: true
                            visible: hv.searching || hv.section !== "all"
                            text: hv.searching ? i18n("Search for “%1”", hSearch.text) : hv.sectionTitle
                            elide: Text.ElideRight
                            color: hv.fgColor
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize * hv.fontScale
                        }
                        Item { Layout.fillWidth: !crumb.visible }
                    }
                }
            }

            // ---- Content: icon grid or list ----
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.topMargin: Kirigami.Units.largeSpacing
                Layout.leftMargin: Kirigami.Units.largeSpacing
                Layout.rightMargin: Kirigami.Units.largeSpacing * 1.5

                GridView {
                    id: grid
                    anchors.fill: parent
                    visible: !hv.listMode
                    clip: true
                    model: hv.listMode ? null : hv.currentModel
                    currentIndex: 0
                    highlightMoveDuration: 0
                    keyNavigationEnabled: true
                    flickableDirection: Flickable.VerticalFlick
                    boundsBehavior: Flickable.DragOverBounds
                    pressDelay: 60
                    maximumFlickVelocity: full.flickVelocity
                    flickDeceleration: full.flickDecel
                    QQC2.ScrollBar.vertical: PlasmaComponents.ScrollBar {}

                    readonly property int iconSize: hv.cfg.harbourIconSize
                    readonly property int columns: Math.max(1, Math.floor(width / (iconSize * 2 + Kirigami.Units.gridUnit * 2)))
                    cellWidth: Math.floor(width / columns)
                    cellHeight: iconSize + Math.round(Kirigami.Units.gridUnit * 3.4 * hv.fontScale)

                    delegate: AppTile {
                        width: grid.cellWidth
                        height: grid.cellHeight
                        iconSource: model.decoration
                        text: model.display
                        iconSize: grid.iconSize
                        textColor: hv.fgColor
                        hoverColor: hv.hoverColor
                        radius: hv.cfg.tileRadius
                        fontScale: hv.fontScale
                        highlighted: hv.searching && GridView.isCurrentItem
                        draggable: hv.pinnedView
                        onClicked: root.launch(grid.model, index)
                        onContextRequested: (item) => full.openContext(model.favoriteId, hv.pinnedView ? index : -1, item)
                        onDragMoved: (x, y) => {
                            const p = mapToItem(grid.contentItem, x, y)
                            const to = grid.indexAt(p.x, p.y)
                            if (to >= 0 && to !== index)
                                grid.model.moveRow(index, to)
                        }
                    }
                }

                ListView {
                    id: list
                    anchors.fill: parent
                    visible: hv.listMode
                    clip: true
                    model: hv.listMode ? hv.currentModel : null
                    currentIndex: 0
                    highlightMoveDuration: 0
                    flickableDirection: Flickable.VerticalFlick
                    boundsBehavior: Flickable.DragOverBounds
                    pressDelay: 60
                    maximumFlickVelocity: full.flickVelocity
                    flickDeceleration: full.flickDecel
                    QQC2.ScrollBar.vertical: PlasmaComponents.ScrollBar {}

                    delegate: AppRow {
                        width: list.width - Kirigami.Units.largeSpacing
                        height: Math.max(hv.cfg.listIconSize, Kirigami.Units.gridUnit * (hv.showSubtitles ? 2 : 1))
                                + Kirigami.Units.largeSpacing * 1.5
                        iconSource: model.decoration
                        title: model.display
                        subtitle: hv.showSubtitles ? (model.description || "") : ""
                        iconSize: hv.cfg.listIconSize
                        textColor: hv.fgColor
                        hoverColor: hv.hoverColor
                        radius: hv.cfg.tileRadius
                        fontScale: hv.fontScale
                        highlighted: hv.searching && ListView.isCurrentItem
                        onClicked: root.launch(list.model, index)
                        onContextRequested: (item) => full.openContext(model.favoriteId, hv.pinnedView ? index : -1, item)
                    }
                }

                PlasmaComponents.Label {
                    anchors.centerIn: parent
                    width: parent.width * 0.8
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    visible: hv.itemCount === 0
                    color: hv.subtleColor
                    text: hv.searching ? i18n("No results")
                        : hv.section === "pinned" ? i18n("Right-click any app to pin it here")
                        : hv.section === "recent" ? i18n("Nothing here yet")
                        : i18n("No apps")
                }
            }

            // ---- Status bar ----
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.round(Kirigami.Units.gridUnit * 2.4)

                Rectangle {
                    anchors.top: parent.top
                    width: parent.width + full.edgeR
                    height: 1
                    color: Qt.rgba(hv.fgColor.r, hv.fgColor.g, hv.fgColor.b, 0.06)
                }
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Kirigami.Units.largeSpacing * 2
                    anchors.rightMargin: Kirigami.Units.largeSpacing * 2
                    spacing: Kirigami.Units.largeSpacing

                    PlasmaComponents.Label {
                        text: i18np("%1 item", "%1 items", hv.itemCount)
                        color: hv.fgColor
                        font.pointSize: Kirigami.Theme.smallFont.pointSize * hv.fontScale
                    }
                    Item { Layout.fillWidth: true }
                    PlasmaComponents.Label {
                        visible: !hv.listMode
                        text: "–"
                        color: hv.subtleColor
                    }
                    PlasmaComponents.Slider {
                        visible: !hv.listMode
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 7
                        from: 24
                        to: 96
                        stepSize: 4
                        value: hv.cfg.harbourIconSize
                        onMoved: hv.cfg.harbourIconSize = value
                    }
                    HarbourToolButton {
                        iconName: hv.listMode ? "view-list-icons" : "view-list-details"
                        tooltip: hv.listMode ? i18n("Show as icons") : i18n("Show as list")
                        fgColor: hv.fgColor; cornerRadius: hv.cfg.tileRadius
                        implicitWidth: Math.round(Kirigami.Units.gridUnit * 1.7)
                        onClicked: hv.cfg.harbourViewMode = hv.listMode ? 0 : 1
                    }
                }
            }
        }
    }
}
