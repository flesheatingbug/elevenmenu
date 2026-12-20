import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import org.kde.coreaddons as KCoreAddons

// Modern look: a sidebar (user, Home, Applications, Recent Files, Settings, Power),
// a Home page with pinned apps in rounded tiles and a Recent list, and a bottom bar
// with the search box and grid/list buttons.
// Uses `root` (main.qml), `full` and `powerMenu` (FullRepresentation.qml) from the creating context.
Item {
    id: mv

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

    // "home" | "apps" | "recent"
    property string section: "home"
    readonly property bool listMode: cfg.viewMode !== 0
    readonly property int radius: Math.max(cfg.tileRadius, 6)
    readonly property string recentTitle: cfg.recommendedMode === 1 ? i18n("Recent Apps") : i18n("Recent Files")

    // The pane the arrow keys and Enter act on
    readonly property var keyPane: searching ? resultsPane
        : section === "apps" ? appsPane
        : section === "recent" ? recentPane
        : pinnedPane

    function go(sec) {
        search.text = ""
        section = sec
    }
    function reset() {
        section = cfg.startInAllApps ? "apps" : "home"
        search.text = ""
        pinnedPane.reset()
        appsPane.reset()
        recentPane.reset()
        resultsPane.reset()
    }
    function clearRecent() {
        root.recentModel.trigger(0, "forgetAll", null)
    }

    KCoreAddons.KUser { id: kuser }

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
                                                          Math.min(mv.width * 0.34, Kirigami.Units.gridUnit * 16)))

                Rectangle {
                    anchors.right: parent.right
                    height: parent.height
                    width: 1
                    color: Qt.rgba(mv.fgColor.r, mv.fgColor.g, mv.fgColor.b, 0.08)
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
                        spacing: Kirigami.Units.smallSpacing

                        // User
                        Rectangle {
                            visible: mv.cfg.showUser
                            Layout.fillWidth: true
                            Layout.bottomMargin: Kirigami.Units.smallSpacing
                            implicitHeight: Math.round(Kirigami.Units.gridUnit * 3.4)
                            radius: mv.radius
                            color: userMouse.containsMouse ? mv.hoverColor : "transparent"
                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: Kirigami.Units.smallSpacing
                                spacing: Kirigami.Units.largeSpacing * 2
                                Kirigami.Avatar {
                                    Layout.preferredWidth: Math.round(Kirigami.Units.gridUnit * 2.8)
                                    Layout.preferredHeight: Layout.preferredWidth
                                    source: kuser.faceIconUrl
                                    name: kuser.fullName || kuser.loginName
                                }
                                PlasmaComponents.Label {
                                    Layout.fillWidth: true
                                    text: kuser.fullName || kuser.loginName
                                    elide: Text.ElideRight
                                    color: mv.fgColor
                                    font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.1 * mv.fontScale
                                }
                            }
                            MouseArea {
                                id: userMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.run(mv.cfg.userCommand)
                            }
                        }

                        NavItem {
                            label: i18n("Home"); iconSource: "go-home"
                            selected: mv.section === "home" && !mv.searching
                            fgColor: mv.fgColor; hoverColor: mv.hoverColor; selColor: mv.selColor
                            fontScale: mv.fontScale * 1.05; cornerRadius: mv.radius
                            rowHeight: Kirigami.Units.gridUnit * 2.8
                            onActivated: mv.go("home")
                        }
                        NavItem {
                            label: i18n("Applications"); iconSource: "view-list-icons"
                            selected: mv.section === "apps" && !mv.searching
                            fgColor: mv.fgColor; hoverColor: mv.hoverColor; selColor: mv.selColor
                            fontScale: mv.fontScale * 1.05; cornerRadius: mv.radius
                            rowHeight: Kirigami.Units.gridUnit * 2.8
                            onActivated: mv.go("apps")
                        }
                        NavItem {
                            visible: mv.cfg.showRecommended
                            label: mv.recentTitle; iconSource: "document-open-recent"
                            selected: mv.section === "recent" && !mv.searching
                            fgColor: mv.fgColor; hoverColor: mv.hoverColor; selColor: mv.selColor
                            fontScale: mv.fontScale * 1.05; cornerRadius: mv.radius
                            rowHeight: Kirigami.Units.gridUnit * 2.8
                            onActivated: mv.go("recent")
                        }

                        Rectangle {
                            visible: mv.cfg.showFooter
                            Layout.fillWidth: true
                            Layout.topMargin: Kirigami.Units.largeSpacing
                            Layout.bottomMargin: Kirigami.Units.largeSpacing
                            implicitHeight: 1
                            color: Qt.rgba(mv.fgColor.r, mv.fgColor.g, mv.fgColor.b, 0.08)
                        }

                        NavItem {
                            visible: mv.cfg.showFooter && mv.cfg.showSettingsButton
                            label: i18n("Settings"); iconSource: "configure"
                            fgColor: mv.fgColor; hoverColor: mv.hoverColor; selColor: mv.selColor
                            fontScale: mv.fontScale * 1.05; cornerRadius: mv.radius
                            rowHeight: Kirigami.Units.gridUnit * 2.8
                            onActivated: root.run(mv.cfg.settingsCommand)
                        }
                        NavItem {
                            id: powerItem
                            visible: mv.cfg.showFooter && (mv.cfg.showLock || mv.cfg.showSleep || mv.cfg.showLogout
                                                          || mv.cfg.showRestart || mv.cfg.showShutdown)
                            label: i18n("Power"); iconSource: "system-shutdown"
                            fgColor: mv.fgColor; hoverColor: mv.hoverColor; selColor: mv.selColor
                            fontScale: mv.fontScale * 1.05; cornerRadius: mv.radius
                            rowHeight: Kirigami.Units.gridUnit * 2.8
                            onActivated: powerMenu.popup(powerItem, powerItem.width / 2, powerItem.height / 2)
                        }
                    }
                }
            }

            // ===================== Content =====================
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.margins: Kirigami.Units.largeSpacing * 3
                Layout.bottomMargin: Kirigami.Units.largeSpacing * 1.5

                // ---- Home: Pinned + Recent ----
                ColumnLayout {
                    anchors.fill: parent
                    visible: !mv.searching && mv.section === "home"
                    spacing: Kirigami.Units.largeSpacing

                    RowLayout {
                        visible: mv.cfg.showPinned
                        Layout.fillWidth: true
                        PlasmaComponents.Label {
                            text: i18n("Pinned")
                            font.bold: true
                            color: mv.fgColor
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.15 * mv.fontScale
                        }
                        Item { Layout.fillWidth: true }
                        LinkLabel {
                            text: i18n("See all")
                            linkColor: mv.accent
                            fontScale: mv.fontScale
                            onClicked: mv.go("apps")
                        }
                    }

                    AppsPane {
                        id: pinnedPane
                        visible: mv.cfg.showPinned
                        Layout.fillWidth: true
                        Layout.fillHeight: !mv.cfg.showRecommended
                        // As many rows as are needed, up to the Layout page's "rows"
                        readonly property int perRow: Math.max(1, Math.floor(width / Math.round(iconSize * 1.6 + Kirigami.Units.gridUnit * 2)))
                        readonly property int cellH: Math.round(iconSize * 1.6) + Math.round(Kirigami.Units.gridUnit * 3.0 * mv.fontScale)
                        Layout.preferredHeight: mv.cfg.showRecommended
                            ? cellH * Math.max(1, Math.min(mv.cfg.pinnedRows, Math.ceil(count / perRow))) : -1
                        model: mv.active ? root.rootModel.favoritesModel : null
                        mode: 0
                        tileStyle: 1
                        iconSize: Math.round(mv.cfg.pinnedIconSize * 1.1)
                        pinnedView: true
                        emptyText: i18n("Right-click any app to pin it here")
                        fgColor: mv.fgColor; hoverColor: mv.hoverColor; accent: mv.accent
                        fontScale: mv.fontScale; radius: mv.radius
                    }

                    Rectangle {
                        visible: mv.cfg.showPinned && mv.cfg.showRecommended
                        Layout.fillWidth: true
                        Layout.topMargin: Kirigami.Units.smallSpacing
                        implicitHeight: 1
                        color: Qt.rgba(mv.fgColor.r, mv.fgColor.g, mv.fgColor.b, 0.08)
                    }

                    RowLayout {
                        visible: mv.cfg.showRecommended
                        Layout.fillWidth: true
                        PlasmaComponents.Label {
                            text: i18n("Recent")
                            font.bold: true
                            color: mv.fgColor
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.15 * mv.fontScale
                        }
                        Item { Layout.fillWidth: true }
                        LinkLabel {
                            text: i18n("Clear")
                            visible: recentList.count > 0
                            linkColor: mv.accent
                            fontScale: mv.fontScale
                            onClicked: mv.clearRecent()
                        }
                    }

                    ListView {
                        id: recentList
                        visible: mv.cfg.showRecommended
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        interactive: false
                        boundsBehavior: Flickable.StopAtBounds
                        model: mv.active ? root.recentModel : null
                        readonly property int rowH: Math.max(mv.cfg.listIconSize, Kirigami.Units.gridUnit) + Kirigami.Units.largeSpacing * 1.5
                        // Only whole rows: as many as fit, up to the Layout page's "items"
                        readonly property int shown: Math.min(mv.cfg.recommendedCount, Math.max(1, Math.floor(height / rowH)))
                        delegate: AppRow {
                            width: recentList.width
                            height: visible ? recentList.rowH : 0
                            visible: index < recentList.shown
                            iconSource: model.decoration
                            title: model.display
                            subtitle: model.description || ""
                            subtitleRight: true
                            iconSize: mv.cfg.listIconSize
                            textColor: mv.fgColor
                            hoverColor: mv.hoverColor
                            radius: mv.radius
                            fontScale: mv.fontScale
                            onClicked: root.launch(recentList.model, index)
                            onContextRequested: (item) => full.openContext(model.favoriteId, -1, item)
                        }
                        PlasmaComponents.Label {
                            anchors.centerIn: parent
                            visible: recentList.count === 0
                            text: mv.cfg.recommendedMode === 1 ? i18n("Apps you use will show up here")
                                                               : i18n("Your recent files will show up here")
                            color: mv.subtleColor
                        }
                    }
                }

                // ---- Applications / Recent / Search results ----
                ColumnLayout {
                    anchors.fill: parent
                    visible: mv.searching || mv.section !== "home"
                    spacing: Kirigami.Units.largeSpacing

                    RowLayout {
                        Layout.fillWidth: true
                        PlasmaComponents.Label {
                            text: mv.searching ? i18n("Best matches")
                                : mv.section === "apps" ? i18n("Applications") : mv.recentTitle
                            font.bold: true
                            color: mv.fgColor
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.15 * mv.fontScale
                        }
                        Item { Layout.fillWidth: true }
                        LinkLabel {
                            visible: !mv.searching && mv.section === "recent" && recentPane.count > 0
                            text: i18n("Clear")
                            linkColor: mv.accent
                            fontScale: mv.fontScale
                            onClicked: mv.clearRecent()
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        AppsPane {
                            id: appsPane
                            anchors.fill: parent
                            visible: !mv.searching && mv.section === "apps"
                            model: mv.active && visible ? root.allAppsModel : null
                            mode: mv.listMode ? 1 : 0
                            tileStyle: 1
                            iconSize: mv.cfg.pinnedIconSize
                            listIconSize: mv.cfg.listIconSize
                            sectioned: true
                            emptyText: i18n("No apps")
                            fgColor: mv.fgColor; hoverColor: mv.hoverColor; accent: mv.accent
                            fontScale: mv.fontScale; radius: mv.radius
                        }
                        AppsPane {
                            id: recentPane
                            anchors.fill: parent
                            visible: !mv.searching && mv.section === "recent"
                            model: mv.active && visible ? root.recentModel : null
                            mode: mv.listMode ? 1 : 0
                            tileStyle: 1
                            iconSize: mv.cfg.pinnedIconSize
                            listIconSize: mv.cfg.listIconSize
                            showSubtitles: true
                            emptyText: i18n("Nothing here yet")
                            fgColor: mv.fgColor; hoverColor: mv.hoverColor; accent: mv.accent
                            fontScale: mv.fontScale; radius: mv.radius
                        }
                        AppsPane {
                            id: resultsPane
                            anchors.fill: parent
                            visible: mv.searching
                            model: mv.active && visible ? full.searchModel : null
                            mode: 1
                            listIconSize: mv.cfg.listIconSize
                            showSubtitles: true
                            keyboardHighlight: true
                            emptyText: i18n("No results")
                            fgColor: mv.fgColor; hoverColor: mv.hoverColor; accent: mv.accent
                            fontScale: mv.fontScale; radius: mv.radius
                        }
                    }
                }
            }
        }

        // ===================== Bottom bar: search + view buttons =====================
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: Math.round(Kirigami.Units.gridUnit * 4)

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
                    radius: full.drawLayer ? mv.cfg.cornerRadius : 0
                    antialiasing: true
                }
            }
            Rectangle {
                anchors.top: parent.top
                x: full.drawLayer ? -full.edgeL : 0
                width: parent.width + (full.drawLayer ? full.edgeL + full.edgeR : 0)
                height: 1
                color: Qt.rgba(mv.fgColor.r, mv.fgColor.g, mv.fgColor.b, 0.08)
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Kirigami.Units.largeSpacing * 1.5
                anchors.rightMargin: Kirigami.Units.largeSpacing * 3
                spacing: Kirigami.Units.largeSpacing

                SearchBox {
                    id: search
                    Layout.preferredWidth: Math.round(mv.width * 0.72)
                    fgColor: mv.fgColor
                    accent: mv.accent
                    fontScale: mv.fontScale
                    cornerRadius: mv.radius
                    placeholder: mv.cfg.searchPlaceholder.length > 0 ? mv.cfg.searchPlaceholder : i18n("Search applications…")
                    onTextChanged: root.runnerModel.query = text
                    onAccepted: mv.keyPane.launchCurrent()
                    onDownPressed: mv.keyPane.down()
                    onUpPressed: mv.keyPane.up()
                    onEscapePressed: {
                        if (text.length > 0)
                            text = ""
                        else if (mv.section !== "home")
                            mv.go("home")
                        else
                            root.closeMenu()
                    }
                }

                Item { Layout.fillWidth: true }

                PillButton {
                    visible: root.updaterItem.updateAvailable || root.updaterItem.installing
                    text: root.updaterItem.installing ? i18n("Updating…") : i18n("Update to %1", root.updaterItem.latestVersion)
                    iconName: "download"
                    iconFirst: true
                    tooltip: root.updaterItem.status
                    textColor: mv.fgColor
                    fontScale: mv.fontScale
                    onClicked: if (!root.updaterItem.installing) root.updaterItem.install()
                }

                HarbourToolButton {
                    iconName: "view-list-icons"
                    tooltip: i18n("Icons")
                    checked: !mv.listMode
                    checkedTint: mv.accent
                    fgColor: mv.fgColor; cornerRadius: mv.radius
                    implicitWidth: Math.round(Kirigami.Units.gridUnit * 2.5)
                    onClicked: mv.cfg.viewMode = 0
                }
                HarbourToolButton {
                    iconName: "view-list-details"
                    tooltip: i18n("List")
                    checked: mv.listMode
                    checkedTint: mv.accent
                    fgColor: mv.fgColor; cornerRadius: mv.radius
                    implicitWidth: Math.round(Kirigami.Units.gridUnit * 2.5)
                    onClicked: mv.cfg.viewMode = 1
                }
            }
        }
    }
}
