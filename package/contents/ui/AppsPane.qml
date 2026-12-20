import QtQuick
import QtQuick.Controls as QQC2
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

// A list of apps or files shown as an icon grid, a list, or a compact list.
// Used by the Modern and Neon looks. Uses `root` (main.qml) and `full` (FullRepresentation.qml).
Item {
    id: pane

    property var model: null
    // 0 = icon grid, 1 = list, 2 = compact list
    property int mode: 0
    property int iconSize: 48
    property int listIconSize: 28
    property int tileStyle: 0
    property bool showSubtitles: false
    property bool pinnedView: false            // drag to reorder, Move left/right in the menu
    property bool sectioned: false             // A, B, C… headings in list modes
    property bool keyboardHighlight: false     // show the current item (while searching)
    property string emptyText: ""

    property color fgColor: Kirigami.Theme.textColor
    property color subtleColor: Qt.rgba(fgColor.r, fgColor.g, fgColor.b, 0.65)
    property color hoverColor: Qt.rgba(fgColor.r, fgColor.g, fgColor.b, 0.08)
    property color accent: Kirigami.Theme.highlightColor
    property real fontScale: 1
    property real radius: 6

    readonly property int count: model ? model.count : 0
    readonly property bool gridMode: mode === 0

    function reset() {
        grid.currentIndex = 0
        list.currentIndex = 0
        grid.positionViewAtBeginning()
        list.positionViewAtBeginning()
    }
    function down() { gridMode ? grid.moveCurrentIndexDown() : list.incrementCurrentIndex() }
    function up() { gridMode ? grid.moveCurrentIndexUp() : list.decrementCurrentIndex() }
    function launchCurrent() {
        if (count === 0)
            return
        root.launch(model, Math.max(0, gridMode ? grid.currentIndex : list.currentIndex))
    }
    onModelChanged: reset()

    GridView {
        id: grid
        anchors.fill: parent
        visible: pane.gridMode
        clip: true
        model: pane.gridMode ? pane.model : null
        currentIndex: 0
        highlightMoveDuration: 0
        flickableDirection: Flickable.VerticalFlick
        boundsBehavior: Flickable.DragOverBounds
        pressDelay: 60
        maximumFlickVelocity: full.flickVelocity
        flickDeceleration: full.flickDecel
        QQC2.ScrollBar.vertical: PlasmaComponents.ScrollBar {}

        readonly property int minCell: pane.tileStyle === 1 ? Math.round(pane.iconSize * 1.6 + Kirigami.Units.gridUnit * 2)
                                 : pane.tileStyle === 2 ? Math.round(pane.iconSize * 1.8 + Kirigami.Units.gridUnit * 2)
                                 : Math.round(pane.iconSize * 1.5 + Kirigami.Units.gridUnit * 2)
        readonly property int columns: Math.max(1, Math.floor(width / minCell))
        cellWidth: Math.floor(width / columns)
        cellHeight: (pane.tileStyle === 1 ? Math.round(pane.iconSize * 1.6) : pane.iconSize)
                    + Math.round(Kirigami.Units.gridUnit * (pane.tileStyle === 2 ? 3.6 : 3.0) * pane.fontScale)

        delegate: AppTile {
            width: grid.cellWidth
            height: grid.cellHeight
            iconSource: model.decoration
            text: model.display
            iconSize: pane.iconSize
            tileStyle: pane.tileStyle
            accentColor: pane.accent
            textColor: pane.fgColor
            hoverColor: pane.hoverColor
            radius: pane.radius
            fontScale: pane.fontScale
            highlighted: pane.keyboardHighlight && GridView.isCurrentItem
            draggable: pane.pinnedView
            onClicked: root.launch(grid.model, index)
            onContextRequested: (item) => full.openContext(model.favoriteId, pane.pinnedView ? index : -1, item)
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
        visible: !pane.gridMode
        clip: true
        model: pane.gridMode ? null : pane.model
        currentIndex: 0
        highlightMoveDuration: 0
        flickableDirection: Flickable.VerticalFlick
        boundsBehavior: Flickable.DragOverBounds
        pressDelay: 60
        maximumFlickVelocity: full.flickVelocity
        flickDeceleration: full.flickDecel
        QQC2.ScrollBar.vertical: PlasmaComponents.ScrollBar {}

        readonly property bool compact: pane.mode === 2
        readonly property int rowIcon: compact ? Kirigami.Units.iconSizes.smallMedium : pane.listIconSize

        section.property: pane.sectioned ? "display" : ""
        section.criteria: ViewSection.FirstCharacter
        section.delegate: PlasmaComponents.Label {
            required property string section
            width: list.width
            leftPadding: Kirigami.Units.largeSpacing * 1.5
            topPadding: Kirigami.Units.smallSpacing
            bottomPadding: Kirigami.Units.smallSpacing
            text: section.toUpperCase()
            font.bold: true
            color: pane.accent
            font.pointSize: Kirigami.Theme.smallFont.pointSize * pane.fontScale
        }

        delegate: AppRow {
            width: list.width - Kirigami.Units.largeSpacing
            height: list.compact
                    ? Math.round(Kirigami.Units.gridUnit * 1.7)
                    : Math.max(list.rowIcon, Kirigami.Units.gridUnit * (pane.showSubtitles ? 2 : 1)) + Kirigami.Units.largeSpacing * 1.5
            iconSource: model.decoration
            title: model.display
            subtitle: pane.showSubtitles && !list.compact ? (model.description || "") : ""
            iconSize: list.rowIcon
            textColor: pane.fgColor
            hoverColor: pane.hoverColor
            radius: pane.radius
            fontScale: pane.fontScale
            highlighted: pane.keyboardHighlight && ListView.isCurrentItem
            onClicked: root.launch(list.model, index)
            onContextRequested: (item) => full.openContext(model.favoriteId, pane.pinnedView ? index : -1, item)
        }
    }

    PlasmaComponents.Label {
        anchors.centerIn: parent
        width: parent.width * 0.8
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        visible: pane.count === 0 && pane.emptyText.length > 0
        text: pane.emptyText
        color: pane.subtleColor
    }
}
