import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import QtCore
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import org.kde.coreaddons as KCoreAddons

// Neon look: three columns. A sidebar (user, pages, Settings/System, Lock/Log Out/Power Off),
// the middle with search, pinned apps as cards and Recommended files, and a Places panel
// (Home, your folders, Open Settings, System Information). A footer holds the power and view buttons.
// Uses `root` (main.qml), `full` and `powerMenu` (FullRepresentation.qml) from the creating context.
Item {
    id: nv

    readonly property var cfg: Plasmoid.configuration
    readonly property bool active: visible

    property color fgColor: Kirigami.Theme.textColor
    property color subtleColor: Qt.rgba(fgColor.r, fgColor.g, fgColor.b, 0.65)
    property color hoverColor: Qt.rgba(fgColor.r, fgColor.g, fgColor.b, 0.07)
    property color accent: Kirigami.Theme.highlightColor
    property color selColor: accent
    property real fontScale: 1

    property alias searchInput: search.input
    readonly property string searchText: search.text
    readonly property bool searching: search.text.length > 0

    // "home" | "all" | "frequent" | "recent"
    property string section: "home"
    readonly property int viewMode: Math.max(0, Math.min(2, cfg.viewMode))
    readonly property int radius: Math.max(cfg.tileRadius, 6)
    readonly property real navHeight: Kirigami.Units.gridUnit * 2.5
    readonly property bool showPlaces: cfg.showPlacesPanel && width >= Kirigami.Units.gridUnit * 52
    readonly property color lineColor: Qt.rgba(fgColor.r, fgColor.g, fgColor.b, 0.08)
    readonly property color selTextColor: (0.299 * accent.r + 0.587 * accent.g + 0.114 * accent.b) < 0.6 ? "#ffffff" : "#111111"

    readonly property string sectionTitle: section === "all" ? i18n("All Applications")
        : section === "frequent" ? i18n("Frequent Apps")
        : (cfg.recommendedMode === 1 ? i18n("Recent Apps") : i18n("Recent Files"))

    readonly property var keyPane: searching ? resultsPane : section === "home" ? pinnedPane : listPane

    function go(sec) {
        search.text = ""
        section = sec
    }
    function reset() {
        section = cfg.startInAllApps ? "all" : "home"
        search.text = ""
        pinnedPane.reset()
        listPane.reset()
        resultsPane.reset()
    }
    function openPlace(url) {
        root.closeMenu()
        Qt.openUrlExternally(url)
    }

    KCoreAddons.KUser { id: kuser }

    // Your folders (XDG user dirs)
    readonly property var places: [
        { label: i18n("Desktop"), icon: "user-desktop-symbolic", loc: StandardPaths.DesktopLocation },
        { label: i18n("Documents"), icon: "folder-documents-symbolic", loc: StandardPaths.DocumentsLocation },
        { label: i18n("Downloads"), icon: "folder-download-symbolic", loc: StandardPaths.DownloadLocation },
        { label: i18n("Music"), icon: "folder-music-symbolic", loc: StandardPaths.MusicLocation },
        { label: i18n("Pictures"), icon: "folder-pictures-symbolic", loc: StandardPaths.PicturesLocation },
        { label: i18n("Videos"), icon: "folder-videos-symbolic", loc: StandardPaths.MoviesLocation }
    ]

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            // ===================== Sidebar =====================
            Item {
                Layout.fillHeight: true
                Layout.preferredWidth: Math.round(Math.max(Kirigami.Units.gridUnit * 11,
                                                          Math.min(nv.width * 0.2, Kirigami.Units.gridUnit * 14)))

                Rectangle {
                    anchors.right: parent.right
                    height: parent.height
                    width: 1
                    color: nv.lineColor
                }

                Flickable {
                    id: sideFlick
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.largeSpacing * 1.5
                    anchors.rightMargin: Kirigami.Units.largeSpacing * 2
                    contentHeight: sideCol.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    ColumnLayout {
                        id: sideCol
                        width: sideFlick.width
                        spacing: 2

                        // User
                        Rectangle {
                            visible: nv.cfg.showUser
                            Layout.fillWidth: true
                            Layout.bottomMargin: Kirigami.Units.largeSpacing
                            implicitHeight: Math.round(Kirigami.Units.gridUnit * 3.2)
                            radius: nv.radius
                            color: userMouse.containsMouse ? nv.hoverColor : "transparent"
                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: Kirigami.Units.smallSpacing
                                spacing: Kirigami.Units.largeSpacing * 2
                                Kirigami.Avatar {
                                    Layout.preferredWidth: Math.round(Kirigami.Units.gridUnit * 2.6)
                                    Layout.preferredHeight: Layout.preferredWidth
                                    source: kuser.faceIconUrl
                                    name: kuser.fullName || kuser.loginName
                                }
                                PlasmaComponents.Label {
                                    Layout.fillWidth: true
                                    text: kuser.fullName || kuser.loginName
                                    elide: Text.ElideRight
                                    color: nv.fgColor
                                    font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.1 * nv.fontScale
                                }
                            }
                            MouseArea {
                                id: userMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.run(nv.cfg.userCommand)
                            }
                        }

                        NavItem {
                            label: i18n("Home"); iconSource: "go-home"
                            selected: nv.section === "home" && !nv.searching
                            fgColor: nv.fgColor; hoverColor: nv.hoverColor; selColor: nv.selColor
                            fontScale: nv.fontScale; cornerRadius: nv.radius; rowHeight: nv.navHeight
                            onActivated: nv.go("home")
                        }
                        NavItem {
                            label: i18n("All Applications"); iconSource: "view-list-icons"
                            selected: nv.section === "all" && !nv.searching
                            fgColor: nv.fgColor; hoverColor: nv.hoverColor; selColor: nv.selColor
                            fontScale: nv.fontScale; cornerRadius: nv.radius; rowHeight: nv.navHeight
                            onActivated: nv.go("all")
                        }
                        NavItem {
                            label: i18n("Frequent Apps"); iconSource: "document-open-recent"
                            selected: nv.section === "frequent" && !nv.searching
                            fgColor: nv.fgColor; hoverColor: nv.hoverColor; selColor: nv.selColor
                            fontScale: nv.fontScale; cornerRadius: nv.radius; rowHeight: nv.navHeight
                            onActivated: nv.go("frequent")
                        }
                        NavItem {
                            visible: nv.cfg.showRecommended
                            label: nv.cfg.recommendedMode === 1 ? i18n("Recent Apps") : i18n("Recent Files")
                            iconSource: "document-multiple"
                            selected: nv.section === "recent" && !nv.searching
                            fgColor: nv.fgColor; hoverColor: nv.hoverColor; selColor: nv.selColor
                            fontScale: nv.fontScale; cornerRadius: nv.radius; rowHeight: nv.navHeight
                            onActivated: nv.go("recent")
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.topMargin: Kirigami.Units.largeSpacing
                            Layout.bottomMargin: Kirigami.Units.largeSpacing
                            implicitHeight: 1
                            color: nv.lineColor
                        }

                        NavItem {
                            visible: nv.cfg.showSettingsButton
                            label: i18n("Settings"); iconSource: "configure"
                            fgColor: nv.fgColor; hoverColor: nv.hoverColor; selColor: nv.selColor
                            fontScale: nv.fontScale; cornerRadius: nv.radius; rowHeight: nv.navHeight
                            onActivated: root.run(nv.cfg.settingsCommand)
                        }
                        NavItem {
                            label: i18n("System"); iconSource: "monitor"
                            fgColor: nv.fgColor; hoverColor: nv.hoverColor; selColor: nv.selColor
                            fontScale: nv.fontScale; cornerRadius: nv.radius; rowHeight: nv.navHeight
                            onActivated: root.run(nv.cfg.systemCommand)
                        }

                        Rectangle {
                            visible: nv.cfg.showFooter && (nv.cfg.showLock || nv.cfg.showLogout || nv.cfg.showShutdown)
                            Layout.fillWidth: true
                            Layout.topMargin: Kirigami.Units.largeSpacing
                            Layout.bottomMargin: Kirigami.Units.largeSpacing
                            implicitHeight: 1
                            color: nv.lineColor
                        }

                        NavItem {
                            visible: nv.cfg.showFooter && nv.cfg.showLock
                            label: i18n("Lock Screen"); iconSource: "system-lock-screen"
                            fgColor: nv.fgColor; hoverColor: nv.hoverColor; selColor: nv.selColor
                            fontScale: nv.fontScale; cornerRadius: nv.radius; rowHeight: nv.navHeight
                            onActivated: root.run(nv.cfg.lockCommand)
                        }
                        NavItem {
                            visible: nv.cfg.showFooter && nv.cfg.showLogout
                            label: i18n("Log Out"); iconSource: "system-log-out"
                            fgColor: nv.fgColor; hoverColor: nv.hoverColor; selColor: nv.selColor
                            fontScale: nv.fontScale; cornerRadius: nv.radius; rowHeight: nv.navHeight
                            onActivated: root.run(nv.cfg.logoutCommand)
                        }
                        NavItem {
                            visible: nv.cfg.showFooter && nv.cfg.showShutdown
                            label: i18n("Power Off"); iconSource: "system-shutdown"
                            fgColor: nv.fgColor; hoverColor: nv.hoverColor; selColor: nv.selColor
                            fontScale: nv.fontScale; cornerRadius: nv.radius; rowHeight: nv.navHeight
                            onActivated: root.run(nv.cfg.shutdownCommand)
                        }
                    }
                }
            }

            // ===================== Middle =====================
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.leftMargin: Kirigami.Units.largeSpacing * 2
                Layout.rightMargin: Kirigami.Units.largeSpacing * 2
                Layout.topMargin: Kirigami.Units.largeSpacing * 2
                Layout.bottomMargin: Kirigami.Units.largeSpacing
                spacing: Kirigami.Units.largeSpacing * 1.5

                SearchBox {
                    id: search
                    Layout.fillWidth: true
                    fgColor: nv.fgColor
                    accent: nv.accent
                    fontScale: nv.fontScale
                    cornerRadius: nv.radius
                    placeholder: nv.cfg.searchPlaceholder.length > 0 ? nv.cfg.searchPlaceholder
                                                                     : i18n("Search applications, files and settings…")
                    onTextChanged: root.runnerModel.query = text
                    onAccepted: nv.keyPane.launchCurrent()
                    onDownPressed: nv.keyPane.down()
                    onUpPressed: nv.keyPane.up()
                    onEscapePressed: {
                        if (text.length > 0)
                            text = ""
                        else if (nv.section !== "home")
                            nv.go("home")
                        else
                            root.closeMenu()
                    }
                }

                // ---- Home: pinned cards + recommended ----
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    visible: !nv.searching && nv.section === "home"
                    spacing: Kirigami.Units.largeSpacing

                    PlasmaComponents.Label {
                        visible: nv.cfg.showPinned
                        text: i18n("Pinned Applications")
                        font.bold: true
                        color: nv.fgColor
                        font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.15 * nv.fontScale
                    }

                    AppsPane {
                        id: pinnedPane
                        visible: nv.cfg.showPinned
                        Layout.fillWidth: true
                        Layout.fillHeight: !nv.cfg.showRecommended
                        readonly property int perRow: Math.max(1, Math.floor(width / Math.round(iconSize * 1.8 + Kirigami.Units.gridUnit * 2)))
                        readonly property int cellH: iconSize + Math.round(Kirigami.Units.gridUnit * 3.6 * nv.fontScale)
                        Layout.preferredHeight: nv.cfg.showRecommended
                            ? cellH * Math.max(1, Math.min(nv.cfg.pinnedRows, Math.ceil(count / perRow))) : -1
                        model: nv.active ? root.rootModel.favoritesModel : null
                        mode: 0
                        tileStyle: 2
                        iconSize: Math.round(nv.cfg.pinnedIconSize * 1.1)
                        pinnedView: true
                        emptyText: i18n("Right-click any app to pin it here")
                        fgColor: nv.fgColor; hoverColor: nv.hoverColor; accent: nv.accent
                        fontScale: nv.fontScale; radius: nv.radius
                    }

                    RowLayout {
                        visible: nv.cfg.showRecommended
                        Layout.fillWidth: true
                        Layout.topMargin: Kirigami.Units.largeSpacing
                        PlasmaComponents.Label {
                            text: i18n("Recommended")
                            font.bold: true
                            color: nv.fgColor
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.15 * nv.fontScale
                        }
                        Item { Layout.fillWidth: true }
                        LinkLabel {
                            text: i18n("More")
                            linkColor: nv.accent
                            fontScale: nv.fontScale
                            onClicked: nv.go("recent")
                        }
                    }

                    GridView {
                        id: recGrid
                        visible: nv.cfg.showRecommended
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        interactive: false
                        cellWidth: Math.floor(width / 2)
                        cellHeight: Math.max(nv.cfg.listIconSize + 4, Kirigami.Units.gridUnit * 2) + Kirigami.Units.largeSpacing * 2
                        model: nv.active ? root.recentModel : null
                        delegate: AppRow {
                            width: recGrid.cellWidth
                            height: recGrid.cellHeight
                            visible: index < nv.cfg.recommendedCount
                            iconSource: model.decoration
                            title: model.display
                            subtitle: model.description || ""
                            iconSize: nv.cfg.listIconSize + 4
                            textColor: nv.fgColor
                            hoverColor: nv.hoverColor
                            radius: nv.radius
                            fontScale: nv.fontScale
                            onClicked: root.launch(recGrid.model, index)
                            onContextRequested: (item) => full.openContext(model.favoriteId, -1, item)
                        }
                        PlasmaComponents.Label {
                            anchors.centerIn: parent
                            visible: recGrid.count === 0
                            text: nv.cfg.recommendedMode === 1 ? i18n("Apps you use will show up here")
                                                               : i18n("Your recent files will show up here")
                            color: nv.subtleColor
                        }
                    }
                }

                // ---- Other pages and search results ----
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    visible: nv.searching || nv.section !== "home"
                    spacing: Kirigami.Units.largeSpacing

                    PlasmaComponents.Label {
                        text: nv.searching ? i18n("Best matches") : nv.sectionTitle
                        font.bold: true
                        color: nv.fgColor
                        font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.15 * nv.fontScale
                    }
                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        AppsPane {
                            id: listPane
                            anchors.fill: parent
                            visible: !nv.searching && nv.section !== "home"
                            model: !nv.active || !visible ? null
                                 : nv.section === "all" ? root.allAppsModel
                                 : nv.section === "frequent" ? root.frequentModel
                                 : root.recentModel
                            mode: nv.viewMode
                            tileStyle: 2
                            iconSize: nv.cfg.pinnedIconSize
                            listIconSize: nv.cfg.listIconSize
                            sectioned: nv.section === "all"
                            showSubtitles: nv.section === "recent"
                            emptyText: nv.section === "all" ? i18n("No apps") : i18n("Nothing here yet")
                            fgColor: nv.fgColor; hoverColor: nv.hoverColor; accent: nv.accent
                            fontScale: nv.fontScale; radius: nv.radius
                        }
                        AppsPane {
                            id: resultsPane
                            anchors.fill: parent
                            visible: nv.searching
                            model: nv.active && visible ? full.searchModel : null
                            mode: 1
                            listIconSize: nv.cfg.listIconSize
                            showSubtitles: true
                            keyboardHighlight: true
                            emptyText: i18n("No results")
                            fgColor: nv.fgColor; hoverColor: nv.hoverColor; accent: nv.accent
                            fontScale: nv.fontScale; radius: nv.radius
                        }
                    }
                }
            }

            // ===================== Places panel =====================
            ColumnLayout {
                visible: nv.showPlaces
                Layout.fillHeight: true
                Layout.fillWidth: false
                Layout.preferredWidth: Math.round(Math.max(Kirigami.Units.gridUnit * 12,
                                                          Math.min(nv.width * 0.19, Kirigami.Units.gridUnit * 14)))
                Layout.topMargin: Kirigami.Units.largeSpacing * 2
                Layout.rightMargin: Kirigami.Units.largeSpacing
                Layout.bottomMargin: Kirigami.Units.largeSpacing
                spacing: Kirigami.Units.largeSpacing

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: nv.radius + 2
                    color: Qt.rgba(nv.fgColor.r, nv.fgColor.g, nv.fgColor.b, 0.04)
                    border.width: 1
                    border.color: Qt.rgba(nv.fgColor.r, nv.fgColor.g, nv.fgColor.b, 0.05)

                    Flickable {
                        id: placesFlick
                        anchors.fill: parent
                        anchors.margins: Kirigami.Units.largeSpacing
                        contentHeight: placesCol.implicitHeight
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        ColumnLayout {
                            id: placesCol
                            width: placesFlick.width
                            spacing: 2

                            // Home folder
                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: homeCol.implicitHeight + Kirigami.Units.largeSpacing * 3
                                radius: nv.radius
                                color: homeMouse.containsMouse ? nv.hoverColor : "transparent"
                                ColumnLayout {
                                    id: homeCol
                                    anchors.centerIn: parent
                                    spacing: Kirigami.Units.largeSpacing
                                    Kirigami.Icon {
                                        Layout.alignment: Qt.AlignHCenter
                                        source: "user-home"
                                        implicitWidth: Math.round(Kirigami.Units.iconSizes.huge * 1.4)
                                        implicitHeight: implicitWidth
                                    }
                                    PlasmaComponents.Label {
                                        Layout.alignment: Qt.AlignHCenter
                                        text: i18n("Home")
                                        color: nv.fgColor
                                        font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.15 * nv.fontScale
                                    }
                                }
                                MouseArea {
                                    id: homeMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.run(nv.cfg.filesCommand)
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.topMargin: Kirigami.Units.smallSpacing
                                Layout.bottomMargin: Kirigami.Units.largeSpacing
                                implicitHeight: 1
                                color: nv.lineColor
                            }

                            Repeater {
                                model: nv.places
                                delegate: NavItem {
                                    required property var modelData
                                    label: modelData.label
                                    iconSource: modelData.icon
                                    fgColor: nv.fgColor
                                    labelColor: Qt.tint(nv.fgColor, Qt.rgba(nv.accent.r, nv.accent.g, nv.accent.b, 0.35))
                                    hoverColor: nv.hoverColor; selColor: nv.selColor
                                    fontScale: nv.fontScale; cornerRadius: nv.radius
                                    rowHeight: Kirigami.Units.gridUnit * 2.2
                                    onActivated: nv.openPlace(StandardPaths.writableLocation(modelData.loc))
                                }
                            }
                        }
                    }
                }

                // Open Settings (filled) + System Information (outlined)
                Rectangle {
                    visible: nv.cfg.showSettingsButton
                    Layout.fillWidth: true
                    implicitHeight: Math.round(Kirigami.Units.gridUnit * 2.4)
                    radius: nv.radius
                    color: settingsMouse.containsMouse ? Qt.lighter(nv.accent, 1.12) : nv.accent
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Kirigami.Units.largeSpacing * 2
                        spacing: Kirigami.Units.largeSpacing * 1.5
                        Kirigami.Icon {
                            source: "configure"
                            implicitWidth: Kirigami.Units.iconSizes.smallMedium
                            implicitHeight: Kirigami.Units.iconSizes.smallMedium
                            isMask: true
                            color: nv.selTextColor
                        }
                        PlasmaComponents.Label {
                            Layout.fillWidth: true
                            text: i18n("Open Settings")
                            elide: Text.ElideRight
                            color: nv.selTextColor
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize * nv.fontScale
                        }
                    }
                    MouseArea {
                        id: settingsMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.run(nv.cfg.settingsCommand)
                    }
                }
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: Math.round(Kirigami.Units.gridUnit * 2.4)
                    radius: nv.radius
                    color: infoMouse.containsMouse ? nv.hoverColor : Qt.rgba(nv.fgColor.r, nv.fgColor.g, nv.fgColor.b, 0.04)
                    border.width: 1
                    border.color: Qt.rgba(nv.fgColor.r, nv.fgColor.g, nv.fgColor.b, 0.08)
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Kirigami.Units.largeSpacing * 2
                        spacing: Kirigami.Units.largeSpacing * 1.5
                        Kirigami.Icon {
                            source: "help-about"
                            implicitWidth: Kirigami.Units.iconSizes.smallMedium
                            implicitHeight: Kirigami.Units.iconSizes.smallMedium
                            isMask: true
                            color: nv.fgColor
                        }
                        PlasmaComponents.Label {
                            Layout.fillWidth: true
                            text: i18n("System Information")
                            elide: Text.ElideRight
                            color: nv.fgColor
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize * nv.fontScale
                        }
                    }
                    MouseArea {
                        id: infoMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.run(nv.cfg.infoCommand)
                    }
                }
            }
        }

        // ===================== Footer: power + view buttons =====================
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: Math.round(Kirigami.Units.gridUnit * 3.4)

            Item {
                anchors.fill: parent
                anchors.leftMargin: full.drawLayer ? -full.edgeL : 0
                anchors.rightMargin: full.drawLayer ? -full.edgeR : 0
                anchors.bottomMargin: full.drawLayer ? -full.edgeB : 0
                clip: true
                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: parent.height + radius
                    color: full.footerColor
                    radius: full.drawLayer ? nv.cfg.cornerRadius : 0
                    antialiasing: true
                }
            }
            Rectangle {
                anchors.top: parent.top
                x: full.drawLayer ? -full.edgeL : 0
                width: parent.width + (full.drawLayer ? full.edgeL + full.edgeR : 0)
                height: 1
                color: nv.lineColor
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Kirigami.Units.largeSpacing * 2
                anchors.rightMargin: Kirigami.Units.largeSpacing * 3
                spacing: Kirigami.Units.largeSpacing

                HarbourToolButton {
                    id: nPower
                    visible: nv.cfg.showLock || nv.cfg.showSleep || nv.cfg.showLogout || nv.cfg.showRestart || nv.cfg.showShutdown
                    iconName: "system-shutdown"
                    tooltip: i18n("Power")
                    checkedTint: nv.accent
                    fgColor: nv.fgColor; cornerRadius: nv.radius
                    implicitWidth: Math.round(Kirigami.Units.gridUnit * 2.4)
                    onClicked: powerMenu.popup(nPower, 0, -powerMenu.implicitHeight)
                }

                Item { Layout.fillWidth: true }

                PillButton {
                    visible: root.updaterItem.updateAvailable || root.updaterItem.installing
                    text: root.updaterItem.installing ? i18n("Updating…") : i18n("Update to %1", root.updaterItem.latestVersion)
                    iconName: "download"
                    iconFirst: true
                    tooltip: root.updaterItem.status
                    textColor: nv.fgColor
                    fontScale: nv.fontScale
                    onClicked: if (!root.updaterItem.installing) root.updaterItem.install()
                }

                Repeater {
                    model: [
                        { icon: "view-list-icons", tip: i18n("Icons") },
                        { icon: "view-list-details", tip: i18n("List") },
                        { icon: "view-list-text", tip: i18n("Compact list") }
                    ]
                    delegate: HarbourToolButton {
                        required property var modelData
                        required property int index
                        iconName: modelData.icon
                        tooltip: modelData.tip
                        checked: nv.viewMode === index
                        checkedTint: nv.accent
                        fgColor: nv.fgColor; cornerRadius: nv.radius
                        implicitWidth: Math.round(Kirigami.Units.gridUnit * 2.4)
                        onClicked: {
                            nv.cfg.viewMode = index
                            if (nv.section === "home" && !nv.searching)
                                nv.go("all")
                        }
                    }
                }

                Item { implicitWidth: Kirigami.Units.largeSpacing }

                HarbourToolButton {
                    iconName: "search"
                    tooltip: i18n("Search")
                    checkedTint: nv.accent
                    fgColor: nv.fgColor; cornerRadius: nv.radius
                    implicitWidth: Math.round(Kirigami.Units.gridUnit * 2.4)
                    onClicked: search.input.forceActiveFocus()
                }
            }
        }
    }
}
