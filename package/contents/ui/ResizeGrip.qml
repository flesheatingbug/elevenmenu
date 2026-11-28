import QtQuick
import org.kde.kirigami as Kirigami

// Drag handle in a corner of the menu. corner: 0 top-right, 1 top-left, 2 bottom-right, 3 bottom-left
Item {
    id: grip

    property int corner: 0
    property color color: Kirigami.Theme.textColor
    property int minWidth: 300
    property int minHeight: 320
    property int startWidth: 0
    property int startHeight: 0
    property point startPos

    readonly property bool growsRight: corner === 0 || corner === 2
    readonly property bool growsDown: corner === 2 || corner === 3

    // Live size while dragging, and the final size on release
    signal resizing(int w, int h)
    signal resized(int w, int h)

    // Set these before a drag starts
    property int currentWidth: 0
    property int currentHeight: 0

    width: Kirigami.Units.gridUnit
    height: width

    Canvas {
        id: canvas
        anchors.fill: parent
        opacity: mouse.containsMouse || mouse.pressed ? 0.9 : 0.35
        rotation: grip.corner === 0 ? -90 : grip.corner === 1 ? 180 : grip.corner === 3 ? 90 : 0
        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()
            ctx.strokeStyle = grip.color
            ctx.lineWidth = 1.5
            ctx.lineCap = "round"
            for (let i = 1; i <= 3; ++i) {
                const o = width * i / 4
                ctx.beginPath()
                ctx.moveTo(width - 1, o)
                ctx.lineTo(o, height - 1)
                ctx.stroke()
            }
        }
        Connections {
            target: grip
            function onColorChanged() { canvas.requestPaint() }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        anchors.margins: -4
        hoverEnabled: true
        cursorShape: (grip.corner === 0 || grip.corner === 3) ? Qt.SizeBDiagCursor : Qt.SizeFDiagCursor

        onPressed: (m) => {
            grip.startPos = mapToGlobal(m.x, m.y)
            grip.startWidth = grip.currentWidth
            grip.startHeight = grip.currentHeight
        }
        onPositionChanged: (m) => {
            if (!pressed)
                return
            const p = mapToGlobal(m.x, m.y)
            const dx = p.x - grip.startPos.x
            const dy = p.y - grip.startPos.y
            const w = Math.max(grip.minWidth, Math.round(grip.startWidth + (grip.growsRight ? dx : -dx)))
            const h = Math.max(grip.minHeight, Math.round(grip.startHeight + (grip.growsDown ? dy : -dy)))
            grip.resizing(w, h)
        }
        onReleased: grip.resized(grip.currentWidth, grip.currentHeight)
    }
}
