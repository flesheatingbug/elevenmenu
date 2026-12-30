import QtQuick
import org.kde.kirigami as Kirigami

// The user's picture in a circle, or their initials when there is no picture.
// Kirigami.Avatar is missing from KDE Frameworks 6.0 to 6.31, and using it there
// stops the whole menu from loading.
Item {
    id: avatar
    property string name
    property url source

    readonly property bool hasPicture: picture.status === Image.Ready
    readonly property string initials: {
        const words = name.trim().split(/\s+/).filter(w => w.length > 0)
        if (words.length === 0) return ""
        const first = Array.from(words[0])[0]
        const last = words.length > 1 ? Array.from(words[words.length - 1])[0] : ""
        return (first + last).toUpperCase()
    }

    implicitWidth: Kirigami.Units.iconSizes.medium
    implicitHeight: implicitWidth

    Accessible.role: Accessible.Graphic
    Accessible.name: name

    Rectangle {
        anchors.centerIn: parent
        width: Math.min(parent.width, parent.height)
        height: width
        radius: width / 2
        visible: !avatar.hasPicture
        color: Kirigami.Theme.highlightColor
        antialiasing: true

        Text {
            anchors.fill: parent
            anchors.margins: Math.round(parent.width * 0.2)
            visible: avatar.initials !== ""
            text: avatar.initials
            textFormat: Text.PlainText
            color: Kirigami.Theme.highlightedTextColor
            font.family: Kirigami.Theme.defaultFont.family
            font.pixelSize: Math.max(1, Math.round(parent.width * 0.42))
            fontSizeMode: Text.Fit
            minimumPixelSize: 6
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        Kirigami.Icon {
            anchors.fill: parent
            anchors.margins: Math.round(parent.width * 0.2)
            visible: avatar.initials === ""
            source: "user-identity"
            color: Kirigami.Theme.highlightedTextColor
        }
    }

    Image {
        id: picture
        anchors.centerIn: parent
        width: Math.min(parent.width, parent.height)
        height: width
        visible: avatar.hasPicture
        source: avatar.source
        asynchronous: true
        cache: false
        fillMode: Image.PreserveAspectCrop
        mipmap: true
        sourceSize: Qt.size(Math.ceil(width * Screen.devicePixelRatio),
                            Math.ceil(height * Screen.devicePixelRatio))
        layer.enabled: GraphicsInfo.api !== GraphicsInfo.Software
        layer.textureSize: Qt.size(Math.ceil(width * Screen.devicePixelRatio),
                                   Math.ceil(height * Screen.devicePixelRatio))
        layer.effect: Kirigami.ShadowedTexture {
            radius: width / 2
        }
    }
}
