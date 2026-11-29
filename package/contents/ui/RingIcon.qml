import QtQuick

// The Eleven Menu ring, drawn natively so it always renders and stays sharp.
Item {
    id: ring
    property color color: "#ffffff"
    property real diameter: Math.min(width, height)

    Rectangle {
        anchors.centerIn: parent
        width: Math.round(ring.diameter)
        height: width
        radius: width / 2
        color: "transparent"
        border.color: ring.color
        border.width: Math.max(2, Math.round(width * 0.22))
        antialiasing: true
    }
}
