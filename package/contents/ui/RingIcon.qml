import QtQuick
import org.kde.kirigami as Kirigami

// The Eleven Menu ring, drawn natively so it always renders and stays sharp.
// Proportions match the original artwork: outer ring 91.4% of the box, ring 18.4% thick.
Item {
    id: ring
    property color color: Kirigami.Theme.textColor

    Rectangle {
        anchors.centerIn: parent
        readonly property real box: Math.min(ring.width, ring.height)
        width: Math.round(box * 0.914)
        height: width
        radius: width / 2
        color: "transparent"
        border.color: ring.color
        border.width: Math.max(2, Math.round(box * 0.184))
        antialiasing: true
    }
}
