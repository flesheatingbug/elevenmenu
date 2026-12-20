import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import org.kde.coreaddons as KCoreAddons

Item {
    id: full

    readonly property var cfg: Plasmoid.configuration

    // ---------- Size (resizable) ----------
    // The Modern and Neon looks need more room, so they never go below their own minimum
    property int liveWidth: Math.max(cfg.menuWidth, minW)
    property int liveHeight: Math.max(cfg.menuHeight, minH)
    readonly property int minW: Kirigami.Units.gridUnit * (cfg.layoutStyle === 2 ? 40 : cfg.layoutStyle === 3 ? (cfg.showPlacesPanel ? 56 : 44) : 18)
    readonly property int minH: Kirigami.Units.gridUnit * (cfg.layoutStyle === 2 ? 30 : cfg.layoutStyle === 3 ? 34 : 20)

    Layout.preferredWidth: liveWidth
    Layout.preferredHeight: liveHeight
    Layout.minimumWidth: harbourLayout ? Kirigami.Units.gridUnit * 26 : minW
    Layout.minimumHeight: minH

    // ---------- Look ----------
    readonly property color bgColor: cfg.useCustomColors ? cfg.backgroundColor : Kirigami.Theme.backgroundColor
    readonly property color fgColor: cfg.useCustomColors ? cfg.textColor : Kirigami.Theme.textColor
    readonly property color accent: cfg.useCustomColors ? cfg.accentColor : Kirigami.Theme.highlightColor
    readonly property color selColor: cfg.useCustomColors ? cfg.selectionColor : Kirigami.Theme.highlightColor
    // 0 = Windows 11 layout, 1 = Harbour layout, 2 = Modern, 3 = Neon
    readonly property bool harbourLayout: cfg.layoutStyle === 1
    // The look drawn by its own view (everything but Windows 11), or null
    readonly property var altView: cfg.layoutStyle === 1 ? harbourView
                                 : cfg.layoutStyle === 2 ? modernView
                                 : cfg.layoutStyle === 3 ? neonView : null
    readonly property color hoverColor: Qt.rgba(fgColor.r, fgColor.g, fgColor.b, 0.08)
    readonly property color subtleColor: Qt.rgba(fgColor.r, fgColor.g, fgColor.b, 0.65)
    readonly property color footerColor: Qt.rgba(0, 0, 0, cfg.footerShade / 100)
    readonly property real fontScale: cfg.fontScale / 100
    readonly property int pad: Math.round(Kirigami.Units.gridUnit * 1.6)

    // ---------- State ----------
    property string view: cfg.startInAllApps ? "all" : "home"   // "home" | "all"
    readonly property bool searching: (altView ? altView.searchText : searchField.text).length > 0
    readonly property bool categoriesView: cfg.allAppsView === 1 && root.hasCategories
    property var openCats: ({})
    function isCatOpen(name) {
        return openCats[name] !== undefined ? openCats[name] : cfg.categoriesExpanded
    }
    function toggleCat(name) {
        const o = Object.assign({}, openCats)
        o[name] = !isCatOpen(name)
        openCats = o
    }
    readonly property var searchModel: root.runnerModel.count > 0 ? root.runnerModel.modelForRow(0) : null

    focus: true

    function resetState() {
        view = cfg.startInAllApps ? "all" : "home"
        searchField.text = ""
        letterPicker.visible = false
        openCats = ({})
        catList.positionViewAtBeginning()
        pinnedGrid.positionViewAtBeginning()
        allList.positionViewAtBeginning()
        harbourView.reset()
        modernView.reset()
        neonView.reset()
        if (altView)
            altView.searchInput.forceActiveFocus()
        else if (cfg.showSearch)
            searchField.forceActiveFocus()
        else
            full.forceActiveFocus()
    }

    Connections {
        target: root
        function onMenuOpened() {
            full.resetState()
            Qt.callLater(full.updateEdges)
        }
    }
    Component.onCompleted: {
        resetState()
        Qt.callLater(updateEdges)
    }

    // Start typing anywhere -> goes to search
    Keys.onPressed: (event) => {
        if (!cfg.showSearch && !altView)
            return
        if (event.text.length > 0 && event.text.trim().length > 0 && !(event.modifiers & Qt.ControlModifier)) {
            const input = altView ? altView.searchInput : searchField
            input.forceActiveFocus()
            input.text += event.text
            event.accepted = true
        }
    }
    Keys.onEscapePressed: root.closeMenu()

    KCoreAddons.KUser { id: kuser }

    // ---------- Background ----------
    // Own colours always paint the background; the checkbox also allows it with theme colours.
    property bool framed: true
    // Centred window only: which side stays fixed while an edge is dragged ("center", "left"/"right", "top"/"bottom")
    property string hFixed: "center"
    property string vFixed: "bottom"
    readonly property bool drawLayer: !framed || cfg.customBackground || cfg.useCustomColors

    // How far Plasma's popup frame extends past this item, so our layer can cover it edge to edge
    property real edgeL: 0
    property real edgeT: 0
    property real edgeR: 0
    property real edgeB: 0
    function updateEdges() {
        if (!framed) {
            edgeL = edgeT = edgeR = edgeB = 0
            return
        }
        const w = full.Window.window
        if (!w)
            return
        const p = full.mapToItem(null, 0, 0)
        const clamp = v => Math.max(0, Math.min(v, Kirigami.Units.gridUnit * 3))
        edgeL = clamp(p.x)
        edgeT = clamp(p.y)
        edgeR = clamp(w.width - p.x - full.width)
        edgeB = clamp(w.height - p.y - full.height)
    }
    onWidthChanged: Qt.callLater(updateEdges)
    onHeightChanged: Qt.callLater(updateEdges)
    Connections {
        target: full.Window.window
        function onWidthChanged() { Qt.callLater(full.updateEdges) }
        function onHeightChanged() { Qt.callLater(full.updateEdges) }
    }

    // Soft shadow + outline when there's no Plasma frame (centred mode)
    Repeater {
        model: full.framed ? 0 : 6
        delegate: Rectangle {
            readonly property real spread: (index + 1) * 3
            x: -spread
            y: -spread + 4
            width: full.width + spread * 2
            height: full.height + spread * 2
            radius: cfg.cornerRadius + spread
            color: "transparent"
            border.width: 3
            border.color: Qt.rgba(0, 0, 0, 0.10 - index * 0.015)
        }
    }

    Rectangle {
        id: bgLayer
        border.width: full.framed ? 0 : 1
        border.color: Qt.rgba(full.fgColor.r, full.fgColor.g, full.fgColor.b, 0.10)
        visible: full.drawLayer
        x: -full.edgeL
        y: -full.edgeT
        width: full.width + full.edgeL + full.edgeR
        height: full.height + full.edgeT + full.edgeB
        color: Qt.rgba(full.bgColor.r, full.bgColor.g, full.bgColor.b, cfg.backgroundOpacity / 100)
        radius: cfg.cornerRadius
        antialiasing: true
    }

    // ---------- Context menu (shared) ----------
    PlasmaComponents.Menu {
        id: ctxMenu
        property string favId: ""
        property int pinnedIndex: -1

        PlasmaComponents.MenuItem {
            text: root.isPinned(ctxMenu.favId) ? i18n("Unpin from Start") : i18n("Pin to Start")
            icon.name: root.isPinned(ctxMenu.favId) ? "window-unpin" : "window-pin"
            enabled: ctxMenu.favId.length > 0
            onTriggered: root.isPinned(ctxMenu.favId) ? root.unpin(ctxMenu.favId) : root.pin(ctxMenu.favId)
        }
        PlasmaComponents.MenuItem {
            readonly property bool onTaskbar: root.taskManagerState === "pinned"
            visible: ctxMenu.favId.length > 0 && root.taskManagerState !== "none"
            height: visible ? implicitHeight : 0
            text: onTaskbar ? i18n("Unpin from Task Manager") : i18n("Pin to Task Manager")
            icon.name: onTaskbar ? "window-unpin" : "pin"
            onTriggered: onTaskbar ? root.unpinFromTaskManager(ctxMenu.favId) : root.pinToTaskManager(ctxMenu.favId)
        }
        PlasmaComponents.MenuItem {
            visible: ctxMenu.pinnedIndex > 0
            height: visible ? implicitHeight : 0
            text: i18n("Move to front")
            icon.name: "go-first"
            onTriggered: root.rootModel.favoritesModel.moveRow(ctxMenu.pinnedIndex, 0)
        }
        PlasmaComponents.MenuItem {
            visible: ctxMenu.pinnedIndex > 0
            height: visible ? implicitHeight : 0
            text: i18n("Move left")
            icon.name: "go-previous"
            onTriggered: root.rootModel.favoritesModel.moveRow(ctxMenu.pinnedIndex, ctxMenu.pinnedIndex - 1)
        }
        PlasmaComponents.MenuItem {
            visible: ctxMenu.pinnedIndex >= 0 && ctxMenu.pinnedIndex < root.rootModel.favoritesModel.count - 1
            height: visible ? implicitHeight : 0
            text: i18n("Move right")
            icon.name: "go-next"
            onTriggered: root.rootModel.favoritesModel.moveRow(ctxMenu.pinnedIndex, ctxMenu.pinnedIndex + 1)
        }
        PlasmaComponents.MenuSeparator {}
        PlasmaComponents.MenuItem {
            text: i18n("Edit Applications…")
            icon.name: "kmenuedit"
            onTriggered: root.run("kmenuedit")
        }
    }

    // Open next to the item, so it lands in the right place on touch too
    function openContext(favId, pinnedIndex, item) {
        ctxMenu.favId = favId || ""
        ctxMenu.pinnedIndex = pinnedIndex
        root.queryTaskManager(ctxMenu.favId)
        if (item)
            ctxMenu.popup(item, item.width / 2, item.height / 2)
        else
            ctxMenu.popup()
    }

    // Touch scrolling feel shared by all lists
    readonly property real flickVelocity: Kirigami.Units.gridUnit * 250
    readonly property real flickDecel: Kirigami.Units.gridUnit * 90

    // ---------- Widget options (right-click the menu background in centred mode) ----------
    PlasmaComponents.Menu {
        id: optionsMenu
        PlasmaComponents.MenuItem {
            text: i18n("Configure Eleven Menu…")
            icon.name: "configure"
            onTriggered: {
                root.closeMenu()
                const a = Plasmoid.internalAction("configure")
                if (a)
                    a.trigger()
            }
        }
        PlasmaComponents.MenuItem {
            text: i18n("Edit Applications…")
            icon.name: "kmenuedit"
            onTriggered: root.run("kmenuedit")
        }
        PlasmaComponents.MenuItem {
            text: root.updaterItem.updateAvailable ? i18n("Update to %1", root.updaterItem.latestVersion) : i18n("Check for Updates")
            icon.name: root.updaterItem.updateAvailable ? "download" : "view-refresh"
            onTriggered: root.updaterItem.updateAvailable ? root.updaterItem.install() : root.updaterItem.check()
        }
    }

    // ---------- Power menu ----------
    PlasmaComponents.Menu {
        id: powerMenu
        PlasmaComponents.MenuItem {
            visible: cfg.showLock; height: visible ? implicitHeight : 0
            text: i18n("Lock"); icon.name: "system-lock-screen"
            onTriggered: root.run(cfg.lockCommand)
        }
        PlasmaComponents.MenuItem {
            visible: cfg.showSleep; height: visible ? implicitHeight : 0
            text: i18n("Sleep"); icon.name: "system-suspend"
            onTriggered: root.run(cfg.sleepCommand)
        }
        PlasmaComponents.MenuItem {
            visible: cfg.showLogout; height: visible ? implicitHeight : 0
            text: i18n("Sign out"); icon.name: "system-log-out"
            onTriggered: root.run(cfg.logoutCommand)
        }
        PlasmaComponents.MenuItem {
            visible: cfg.showRestart; height: visible ? implicitHeight : 0
            text: i18n("Restart"); icon.name: "system-reboot"
            onTriggered: root.run(cfg.restartCommand)
        }
        PlasmaComponents.MenuItem {
            visible: cfg.showShutdown; height: visible ? implicitHeight : 0
            text: i18n("Shut down"); icon.name: "system-shutdown"
            onTriggered: root.run(cfg.shutdownCommand)
        }
    }

    MouseArea {
        anchors.fill: parent
        visible: !full.framed
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (m) => {
            if (m.button === Qt.RightButton)
                optionsMenu.popup()
        }
    }

    // ================= Windows 11 layout =================
    ColumnLayout {
        anchors.fill: parent
        spacing: 0
        visible: !full.altView

        // ===== Main content =====
        GridLayout {
            columns: 1
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: full.pad
            Layout.bottomMargin: Math.round(full.pad * 0.75)
            rowSpacing: Kirigami.Units.largeSpacing

            // Search (top or bottom, via layout order trick)
            Rectangle {
                id: searchBox
                visible: cfg.showSearch
                Layout.fillWidth: true
                Layout.preferredHeight: Math.round(Kirigami.Units.gridUnit * 2.1)
                Layout.bottomMargin: cfg.searchAtBottom ? 0 : Kirigami.Units.smallSpacing
                Layout.topMargin: cfg.searchAtBottom ? Kirigami.Units.smallSpacing : 0
                // When at the bottom, push it after the views
                Layout.row: cfg.searchAtBottom ? 1 : 0
                Layout.column: 0
                // 0 = pill (Windows 11), 1 = rounded box with a thin border (Harbour)
                readonly property bool boxStyle: cfg.searchStyle === 1
                radius: boxStyle ? Math.min(cfg.tileRadius + 2, height / 2) : height / 2
                color: Qt.rgba(full.fgColor.r, full.fgColor.g, full.fgColor.b, searchField.activeFocus ? 0.10 : 0.06)
                border.width: boxStyle ? 1 : 0
                border.color: searchField.activeFocus
                              ? Qt.rgba(full.accent.r, full.accent.g, full.accent.b, 0.7)
                              : Qt.rgba(full.fgColor.r, full.fgColor.g, full.fgColor.b, 0.09)
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Kirigami.Units.largeSpacing * 1.5
                    anchors.rightMargin: Kirigami.Units.largeSpacing
                    spacing: Kirigami.Units.largeSpacing

                    Kirigami.Icon {
                        source: "search"
                        implicitWidth: Kirigami.Units.iconSizes.small
                        implicitHeight: Kirigami.Units.iconSizes.small
                        color: full.subtleColor
                        isMask: true
                    }
                    // Plain input: no theme frame, so no stray lines
                    TextInput {
                        id: searchField
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        verticalAlignment: TextInput.AlignVCenter
                        clip: true
                        selectByMouse: true
                        color: full.fgColor
                        selectionColor: full.accent
                        selectedTextColor: Kirigami.Theme.highlightedTextColor
                        font.pointSize: Kirigami.Theme.defaultFont.pointSize * full.fontScale

                        PlasmaComponents.Label {
                            anchors.fill: parent
                            verticalAlignment: Text.AlignVCenter
                            visible: searchField.text.length === 0
                            text: cfg.searchPlaceholder.length > 0 ? cfg.searchPlaceholder
                                  : i18n("Search for apps, settings and documents")
                            color: full.subtleColor
                            elide: Text.ElideRight
                            font: searchField.font
                        }

                        onTextChanged: {
                            root.runnerModel.query = text
                            resultsList.currentIndex = 0
                        }
                        Keys.onDownPressed: resultsList.incrementCurrentIndex()
                        Keys.onUpPressed: resultsList.decrementCurrentIndex()
                        Keys.onReturnPressed: full.launchCurrentResult()
                        Keys.onEnterPressed: full.launchCurrentResult()
                        Keys.onEscapePressed: {
                            if (text.length > 0)
                                text = ""
                            else if (full.view === "all")
                                full.view = "home"
                            else
                                root.closeMenu()
                        }
                    }
                    Kirigami.Icon {
                        visible: searchField.text.length > 0
                        source: "edit-clear"
                        implicitWidth: Kirigami.Units.iconSizes.small
                        implicitHeight: Kirigami.Units.iconSizes.small
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: searchField.text = ""
                        }
                    }
                }
            }

            // Views
            Item {
                Layout.row: cfg.searchAtBottom ? 0 : 1
                Layout.column: 0
                Layout.fillWidth: true
                Layout.fillHeight: true

                // ================= HOME =================
                ColumnLayout {
                    id: homeView
                    anchors.fill: parent
                    visible: !full.searching && full.view === "home"
                    spacing: Kirigami.Units.largeSpacing

                    RowLayout {
                        visible: cfg.showPinned
                        Layout.fillWidth: true
                        Layout.leftMargin: Kirigami.Units.largeSpacing * 2
                        PlasmaComponents.Label {
                            text: i18n("Pinned")
                            font.bold: true
                            color: full.fgColor
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize * full.fontScale
                        }
                        Item { Layout.fillWidth: true }
                        PillButton {
                            text: i18n("All apps")
                            iconName: "go-next"
                            textColor: full.fgColor
                            fontScale: full.fontScale
                            onClicked: full.view = "all"
                        }
                    }

                    GridView {
                        id: pinnedGrid
                        visible: cfg.showPinned
                        Layout.fillWidth: true
                        Layout.fillHeight: !cfg.showRecommended
                        Layout.preferredHeight: cfg.showRecommended ? cellHeight * cfg.pinnedRows : -1
                        clip: true
                        flickableDirection: Flickable.VerticalFlick
                        boundsBehavior: Flickable.DragOverBounds
                        pressDelay: 60
                        maximumFlickVelocity: full.flickVelocity
                        flickDeceleration: full.flickDecel
                        cellWidth: Math.floor(width / Math.max(1, cfg.pinnedColumns))
                        cellHeight: cfg.pinnedIconSize + (cfg.showPinnedLabels ? Kirigami.Units.gridUnit * 2.6 * full.fontScale : Kirigami.Units.gridUnit)
                        model: root.rootModel.favoritesModel
                        snapMode: GridView.SnapToRow
                        QQC2.ScrollBar.vertical: PlasmaComponents.ScrollBar {}

                        delegate: AppTile {
                            width: pinnedGrid.cellWidth
                            height: pinnedGrid.cellHeight
                            iconSource: model.decoration
                            text: model.display
                            showLabel: cfg.showPinnedLabels
                            iconSize: cfg.pinnedIconSize
                            textColor: full.fgColor
                            hoverColor: full.hoverColor
                            radius: cfg.tileRadius
                            fontScale: full.fontScale
                            draggable: true
                            onClicked: root.launch(pinnedGrid.model, index)
                            onContextRequested: (item) => full.openContext(model.favoriteId, index, item)
                            onDragMoved: (x, y) => {
                                const p = mapToItem(pinnedGrid.contentItem, x, y)
                                const to = pinnedGrid.indexAt(p.x, p.y)
                                if (to >= 0 && to !== index)
                                    pinnedGrid.model.moveRow(index, to)
                            }
                        }

                        PlasmaComponents.Label {
                            anchors.centerIn: parent
                            visible: pinnedGrid.count === 0
                            text: i18n("Right-click any app in All apps to pin it here")
                            color: full.subtleColor
                        }
                    }

                    RowLayout {
                        visible: cfg.showRecommended
                        Layout.fillWidth: true
                        Layout.topMargin: Kirigami.Units.largeSpacing
                        Layout.leftMargin: Kirigami.Units.largeSpacing * 2
                        PlasmaComponents.Label {
                            text: i18n("Recommended")
                            font.bold: true
                            color: full.fgColor
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize * full.fontScale
                        }
                        Item { Layout.fillWidth: true }
                        Item { implicitHeight: Math.round(Kirigami.Units.gridUnit * 1.6) }
                    }

                    GridView {
                        id: recentGrid
                        visible: cfg.showRecommended
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.maximumHeight: cellHeight * Math.ceil(cfg.recommendedCount / 2)
                        interactive: false
                        clip: true
                        cellWidth: Math.floor(width / 2)
                        cellHeight: Math.max(cfg.listIconSize, Kirigami.Units.gridUnit * 2) + Kirigami.Units.largeSpacing * 2
                        model: root.recentModel

                        delegate: AppRow {
                            width: recentGrid.cellWidth
                            height: recentGrid.cellHeight
                            visible: index < cfg.recommendedCount
                            iconSource: model.decoration
                            title: model.display
                            subtitle: model.description || ""
                            iconSize: cfg.listIconSize
                            textColor: full.fgColor
                            hoverColor: full.hoverColor
                            radius: cfg.tileRadius
                            fontScale: full.fontScale
                            onClicked: root.launch(recentGrid.model, index)
                            onContextRequested: (item) => full.openContext(model.favoriteId, -1, item)
                        }

                        PlasmaComponents.Label {
                            anchors.centerIn: parent
                            width: parent.width * 0.8
                            horizontalAlignment: Text.AlignHCenter
                            wrapMode: Text.Wrap
                            visible: recentGrid.count === 0
                            text: cfg.recommendedMode === 1 ? i18n("Apps you use will show up here")
                                                            : i18n("Your recent files will show up here")
                            color: full.subtleColor
                        }
                    }

                    Item { Layout.fillHeight: true; visible: cfg.showRecommended && !cfg.showPinned }
                }

                // ================= ALL APPS =================
                ColumnLayout {
                    id: allView
                    anchors.fill: parent
                    visible: !full.searching && full.view === "all"
                    spacing: Kirigami.Units.largeSpacing

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.leftMargin: Kirigami.Units.largeSpacing * 2
                        PlasmaComponents.Label {
                            text: i18n("All apps")
                            font.bold: true
                            color: full.fgColor
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize * full.fontScale
                        }
                        Item { Layout.fillWidth: true }
                        PillButton {
                            visible: root.hasCategories
                            text: full.categoriesView ? i18n("A–Z") : i18n("Categories")
                            iconName: full.categoriesView ? "view-sort-ascending-name" : "view-list-tree"
                            iconFirst: true
                            tooltip: full.categoriesView ? i18n("Show apps alphabetically") : i18n("Group apps by category")
                            textColor: full.fgColor
                            fontScale: full.fontScale
                            onClicked: {
                                letterPicker.visible = false
                                cfg.allAppsView = full.categoriesView ? 0 : 1
                            }
                        }
                        PillButton {
                            text: i18n("Back")
                            iconName: "go-previous"
                            iconFirst: true
                            textColor: full.fgColor
                            fontScale: full.fontScale
                            onClicked: full.view = "home"
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        ListView {
                            id: allList
                            anchors.fill: parent
                            visible: !full.categoriesView
                            clip: true
                            flickableDirection: Flickable.VerticalFlick
                            boundsBehavior: Flickable.DragOverBounds
                            pressDelay: 60
                            maximumFlickVelocity: full.flickVelocity
                            flickDeceleration: full.flickDecel
                            model: root.allAppsModel
                            QQC2.ScrollBar.vertical: PlasmaComponents.ScrollBar {}

                            section.property: "display"
                            section.criteria: ViewSection.FirstCharacter
                            section.delegate: Item {
                                required property string section
                                width: allList.width
                                height: Kirigami.Units.gridUnit * 2
                                Rectangle {
                                    anchors.left: parent.left
                                    anchors.leftMargin: Kirigami.Units.largeSpacing
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: Kirigami.Units.gridUnit * 1.6
                                    height: width
                                    radius: cfg.tileRadius
                                    color: secMouse.containsMouse ? full.hoverColor : "transparent"
                                    PlasmaComponents.Label {
                                        anchors.centerIn: parent
                                        text: section.toUpperCase()
                                        color: full.fgColor
                                        font.bold: true
                                    }
                                    MouseArea {
                                        id: secMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: letterPicker.open()
                                    }
                                }
                            }

                            delegate: AppRow {
                                width: allList.width - Kirigami.Units.largeSpacing
                                height: Math.max(cfg.listIconSize, Kirigami.Units.gridUnit) + Kirigami.Units.largeSpacing * 1.5
                                iconSource: model.decoration
                                title: model.display
                                iconSize: cfg.listIconSize
                                textColor: full.fgColor
                                hoverColor: full.hoverColor
                                radius: cfg.tileRadius
                                fontScale: full.fontScale
                                onClicked: root.launch(allList.model, index)
                                onContextRequested: (item) => full.openContext(model.favoriteId, -1, item)
                            }
                        }

                        // Categories: collapsible groups
                        ListView {
                            id: catList
                            anchors.fill: parent
                            visible: full.categoriesView
                            clip: true
                            flickableDirection: Flickable.VerticalFlick
                            boundsBehavior: Flickable.DragOverBounds
                            pressDelay: 60
                            maximumFlickVelocity: full.flickVelocity
                            flickDeceleration: full.flickDecel
                            model: root.hasCategories ? root.rootModel : null
                            spacing: 2
                            QQC2.ScrollBar.vertical: PlasmaComponents.ScrollBar {}

                            delegate: Column {
                                id: catDel
                                readonly property bool isAll: index === root.allAppsRow
                                readonly property string catName: model.display || ""
                                readonly property bool open: !isAll && full.isCatOpen(catName)
                                readonly property var catModel: isAll ? null : root.rootModel.modelForRow(index)
                                width: catList.width - Kirigami.Units.largeSpacing
                                visible: !isAll && catModel !== null && catModel.count > 0
                                height: visible ? implicitHeight : 0

                                AppRow {
                                    width: parent.width
                                    height: Math.max(cfg.listIconSize, Kirigami.Units.gridUnit * 2) + Kirigami.Units.largeSpacing * 1.5
                                    iconSource: model.decoration
                                    title: catDel.catName
                                    subtitle: catDel.catModel ? i18np("%1 app", "%1 apps", catDel.catModel.count) : ""
                                    iconSize: cfg.listIconSize
                                    textColor: full.fgColor
                                    hoverColor: full.hoverColor
                                    radius: cfg.tileRadius
                                    fontScale: full.fontScale
                                    highlighted: catDel.open
                                    onClicked: full.toggleCat(catDel.catName)

                                    Kirigami.Icon {
                                        anchors.right: parent.right
                                        anchors.rightMargin: Kirigami.Units.largeSpacing
                                        anchors.verticalCenter: parent.verticalCenter
                                        source: catDel.open ? "go-up" : "go-down"
                                        implicitWidth: Kirigami.Units.iconSizes.small
                                        implicitHeight: Kirigami.Units.iconSizes.small
                                        color: full.subtleColor
                                        isMask: true
                                    }
                                }

                                Repeater {
                                    model: catDel.open ? catDel.catModel : null
                                    delegate: AppRow {
                                        x: Kirigami.Units.gridUnit * 1.5
                                        width: catDel.width - x
                                        height: Math.max(cfg.listIconSize, Kirigami.Units.gridUnit) + Kirigami.Units.largeSpacing * 1.5
                                        iconSource: model.decoration
                                        title: model.display
                                        iconSize: cfg.listIconSize
                                        textColor: full.fgColor
                                        hoverColor: full.hoverColor
                                        radius: cfg.tileRadius
                                        fontScale: full.fontScale
                                        onClicked: root.launch(catDel.catModel, index)
                                        onContextRequested: (item) => full.openContext(model.favoriteId, -1, item)
                                    }
                                }
                            }
                        }

                        // Alphabet jump grid (click a letter heading)
                        Rectangle {
                            id: letterPicker
                            anchors.fill: parent
                            visible: false
                            color: Qt.rgba(full.bgColor.r, full.bgColor.g, full.bgColor.b, 0.97)
                            radius: cfg.tileRadius
                            property var letters: []

                            function open() {
                                const m = root.allAppsModel
                                const found = []
                                if (m) {
                                    for (let i = 0; i < m.count; ++i) {
                                        const t = m.data(m.index(i, 0), Qt.DisplayRole) || ""
                                        const c = t.charAt(0).toUpperCase()
                                        if (c && found.indexOf(c) < 0)
                                            found.push(c)
                                    }
                                }
                                letters = found
                                visible = true
                            }
                            function jump(letter) {
                                const m = root.allAppsModel
                                for (let i = 0; m && i < m.count; ++i) {
                                    const t = m.data(m.index(i, 0), Qt.DisplayRole) || ""
                                    if (t.charAt(0).toUpperCase() === letter) {
                                        allList.positionViewAtIndex(i, ListView.Beginning)
                                        break
                                    }
                                }
                                visible = false
                            }

                            MouseArea { anchors.fill: parent; onClicked: letterPicker.visible = false }

                            Grid {
                                anchors.centerIn: parent
                                columns: 7
                                spacing: Kirigami.Units.smallSpacing
                                Repeater {
                                    model: letterPicker.letters
                                    delegate: Rectangle {
                                        width: Kirigami.Units.gridUnit * 2.4
                                        height: width
                                        radius: cfg.tileRadius
                                        color: lm.containsMouse ? full.hoverColor : "transparent"
                                        PlasmaComponents.Label {
                                            anchors.centerIn: parent
                                            text: modelData
                                            color: full.fgColor
                                            font.bold: true
                                            font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.2 * full.fontScale
                                        }
                                        MouseArea {
                                            id: lm
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: letterPicker.jump(modelData)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // ================= SEARCH RESULTS =================
                ColumnLayout {
                    anchors.fill: parent
                    visible: full.searching
                    spacing: Kirigami.Units.largeSpacing

                    PlasmaComponents.Label {
                        Layout.leftMargin: Kirigami.Units.largeSpacing * 2
                        text: i18n("Best matches")
                        font.bold: true
                        color: full.fgColor
                        font.pointSize: Kirigami.Theme.defaultFont.pointSize * full.fontScale
                    }

                    ListView {
                        id: resultsList
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        flickableDirection: Flickable.VerticalFlick
                        boundsBehavior: Flickable.DragOverBounds
                        pressDelay: 60
                        maximumFlickVelocity: full.flickVelocity
                        flickDeceleration: full.flickDecel
                        model: full.searchModel
                        currentIndex: 0
                        highlightMoveDuration: 0
                        QQC2.ScrollBar.vertical: PlasmaComponents.ScrollBar {}

                        delegate: AppRow {
                            width: resultsList.width - Kirigami.Units.largeSpacing
                            height: Math.max(cfg.listIconSize, Kirigami.Units.gridUnit * 2) + Kirigami.Units.largeSpacing * 1.5
                            iconSource: model.decoration
                            title: model.display
                            subtitle: model.description || ""
                            iconSize: cfg.listIconSize
                            textColor: full.fgColor
                            hoverColor: full.hoverColor
                            radius: cfg.tileRadius
                            fontScale: full.fontScale
                            highlighted: ListView.isCurrentItem
                            onClicked: root.launch(resultsList.model, index)
                            onContextRequested: (item) => full.openContext(model.favoriteId, -1, item)
                        }

                        PlasmaComponents.Label {
                            anchors.centerIn: parent
                            visible: resultsList.count === 0
                            text: i18n("No results")
                            color: full.subtleColor
                        }
                    }
                }
            }
        }

        // ===== Footer: user + shortcuts + power =====
        Item {
            visible: cfg.showFooter
            Layout.fillWidth: true
            Layout.preferredHeight: Math.round(Kirigami.Units.gridUnit * 3.4)

            Item {
                anchors.fill: parent
                anchors.leftMargin: full.drawLayer ? -full.edgeL : 0
                anchors.rightMargin: full.drawLayer ? -full.edgeR : 0
                anchors.bottomMargin: full.drawLayer ? -full.edgeB : 0
                clip: true
                // Taller than its clip so only the bottom corners are rounded
                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: parent.height + radius
                    color: full.footerColor
                    radius: full.drawLayer ? cfg.cornerRadius : 0
                    antialiasing: true
                }
            }
            Rectangle {
                anchors.top: parent.top
                x: full.drawLayer ? -full.edgeL : 0
                width: parent.width + (full.drawLayer ? full.edgeL + full.edgeR : 0)
                height: 1
                color: Qt.rgba(full.fgColor.r, full.fgColor.g, full.fgColor.b, 0.08)
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: full.pad * 1.5
                anchors.rightMargin: full.pad * 1.5
                spacing: Kirigami.Units.smallSpacing

                Rectangle {
                    visible: cfg.showUser
                    Layout.preferredHeight: Math.round(Kirigami.Units.gridUnit * 2.4)
                    Layout.preferredWidth: userRow.implicitWidth + Kirigami.Units.largeSpacing * 2
                    Layout.maximumWidth: full.width * 0.6
                    radius: cfg.tileRadius
                    color: userMouse.containsMouse ? full.hoverColor : "transparent"

                    RowLayout {
                        id: userRow
                        anchors.fill: parent
                        anchors.leftMargin: Kirigami.Units.largeSpacing
                        anchors.rightMargin: Kirigami.Units.largeSpacing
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
                            color: full.fgColor
                            elide: Text.ElideRight
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize * full.fontScale
                        }
                    }
                    MouseArea {
                        id: userMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.run(cfg.userCommand)
                    }
                }

                Item { Layout.fillWidth: true }

                PillButton {
                    visible: root.updaterItem.updateAvailable || root.updaterItem.installing
                    text: root.updaterItem.installing ? i18n("Updating…") : i18n("Update to %1", root.updaterItem.latestVersion)
                    iconName: "download"
                    iconFirst: true
                    tooltip: root.updaterItem.status
                    textColor: full.fgColor
                    fontScale: full.fontScale
                    Layout.rightMargin: Kirigami.Units.smallSpacing
                    onClicked: if (!root.updaterItem.installing) root.updaterItem.install()
                }

                FooterButton {
                    visible: cfg.showFilesButton
                    iconName: "system-file-manager"
                    tooltip: i18n("File manager")
                    textColor: full.fgColor
                    onClicked: root.run(cfg.filesCommand)
                }
                FooterButton {
                    visible: cfg.showSettingsButton
                    iconName: "configure"
                    tooltip: i18n("Settings")
                    textColor: full.fgColor
                    onClicked: root.run(cfg.settingsCommand)
                }
                FooterButton {
                    id: powerButton
                    visible: cfg.showLock || cfg.showSleep || cfg.showLogout || cfg.showRestart || cfg.showShutdown
                    iconName: "system-shutdown"
                    tooltip: i18n("Power")
                    textColor: full.fgColor
                    onClicked: powerMenu.popup(powerButton, 0, -powerMenu.implicitHeight)
                }
            }
        }
    }

    // ================= Harbour layout =================
    HarbourView {
        id: harbourView
        anchors.fill: parent
        visible: full.harbourLayout
        fgColor: full.fgColor
        subtleColor: full.subtleColor
        hoverColor: full.hoverColor
        accent: full.accent
        selColor: full.selColor
        fontScale: full.fontScale
    }

    // ================= Modern layout =================
    ModernView {
        id: modernView
        anchors.fill: parent
        visible: cfg.layoutStyle === 2
        fgColor: full.fgColor
        subtleColor: full.subtleColor
        hoverColor: full.hoverColor
        accent: full.accent
        selColor: full.selColor
        fontScale: full.fontScale
    }

    // ================= Neon layout =================
    NeonView {
        id: neonView
        anchors.fill: parent
        visible: cfg.layoutStyle === 3
        fgColor: full.fgColor
        subtleColor: full.subtleColor
        hoverColor: full.hoverColor
        accent: full.accent
        selColor: full.selColor
        fontScale: full.fontScale
    }

    // ---------- Edge resizing (centred mode; Plasma's popup does this itself otherwise) ----------
    // Distances are measured from whichever side stays fixed, so they stay correct while the window grows.
    function edgeDist(horizontal, v) {
        if (horizontal)
            return hFixed === "left" ? v : hFixed === "right" ? full.width - v : Math.abs(v - full.width / 2) * 2
        return vFixed === "top" ? v : vFixed === "bottom" ? full.height - v : Math.abs(v - full.height / 2) * 2
    }
    Repeater {
        // [horizontal?, which edge]
        model: full.framed ? [] : [[true, "left"], [true, "right"], [false, "top"], [false, "bottom"]]
        delegate: MouseArea {
            required property var modelData
            readonly property bool horizontal: modelData[0]
            readonly property string edge: modelData[1]
            // Only edges that can move
            visible: horizontal ? (full.hFixed === "center" || (full.hFixed === "left") === (edge === "right"))
                                : (full.vFixed === "center" || (full.vFixed === "top") === (edge === "bottom"))
            readonly property int t: 6
            x: edge === "right" ? full.width - t : 0
            y: edge === "bottom" ? full.height - t : 0
            width: horizontal ? t : full.width
            height: horizontal ? full.height : t
            z: 200
            hoverEnabled: true
            cursorShape: horizontal ? Qt.SizeHorCursor : Qt.SizeVerCursor
            property real d0: 0
            property int s0: 0
            onPressed: (m) => {
                const p = mapToItem(full, m.x, m.y)
                d0 = full.edgeDist(horizontal, horizontal ? p.x : p.y)
                s0 = horizontal ? full.liveWidth : full.liveHeight
            }
            onPositionChanged: (m) => {
                if (!pressed)
                    return
                const p = mapToItem(full, m.x, m.y)
                const size = Math.round(s0 + full.edgeDist(horizontal, horizontal ? p.x : p.y) - d0)
                if (horizontal)
                    full.liveWidth = Math.max(full.minW, size)
                else
                    full.liveHeight = Math.max(full.minH, size)
            }
            onReleased: {
                cfg.menuWidth = full.liveWidth
                cfg.menuHeight = full.liveHeight
                full.liveWidth = Qt.binding(() => Math.max(cfg.menuWidth, full.minW))
                full.liveHeight = Qt.binding(() => Math.max(cfg.menuHeight, full.minH))
            }
        }
    }

    // ---------- Resize grip ----------
    ResizeGrip {
        visible: cfg.showResizeGrip && full.framed
        corner: cfg.gripCorner
        color: full.fgColor
        minWidth: full.minW
        minHeight: full.minH
        currentWidth: full.liveWidth
        currentHeight: full.liveHeight
        z: 100
        anchors.top: corner < 2 ? parent.top : undefined
        anchors.bottom: corner >= 2 ? parent.bottom : undefined
        anchors.right: (corner === 0 || corner === 2) ? parent.right : undefined
        anchors.left: (corner === 1 || corner === 3) ? parent.left : undefined
        anchors.margins: 2
        onResizing: (w, h) => { full.liveWidth = w; full.liveHeight = h }
        onResized: (w, h) => {
            cfg.menuWidth = w
            cfg.menuHeight = h
            full.liveWidth = Qt.binding(() => Math.max(cfg.menuWidth, full.minW))
            full.liveHeight = Qt.binding(() => Math.max(cfg.menuHeight, full.minH))
        }
    }

    function launchCurrentResult() {
        if (full.searching && resultsList.count > 0)
            root.launch(resultsList.model, Math.max(0, resultsList.currentIndex))
    }
}
