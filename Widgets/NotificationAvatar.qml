import QtQuick
import Quickshell
import Quickshell.Widgets
import "../Config"

// Avatar circular de una app. Muestra la imagen de la notificación, el icono
// del tema o un símbolo, por ese orden. El color indica la urgencia.
Rectangle {
    id: root

    property string appName: ""
    property string appIcon: ""
    property string image: ""
    property int urgency: 1
    property bool muted: false

    readonly property string themedIcon: root.resolveIcon()
    readonly property bool hasImage: picture.status === Image.Ready
    readonly property bool hasIcon: !root.hasImage && icon.status === Image.Ready
    readonly property color fill: root.urgency >= 2 ? Colors.red
        : root.muted || root.urgency <= 0 || root.hasIcon ? Colors.control
        : Colors.accentAlt

    function resolveIcon() {
        const raw = root.appIcon.trim()
        if (raw.length === 0)
            return ""
        if (raw.startsWith("image://") || raw.startsWith("file://")
                || raw.startsWith("/"))
            return raw
        return Quickshell.hasThemeIcon(raw) ? Quickshell.iconPath(raw) : ""
    }

    function glyph() {
        const haystack = (root.appName + " " + root.appIcon).toLowerCase()
        const has = words => words.some(word => haystack.includes(word))
        if (has(["reboot", "restart", "reinici"]))
            return "󰜉"
        if (has(["update", "actualiz", "cachyos"]))
            return "󰚰"
        if (has(["fish", "terminal", "ghostty", "kitty", "alacritty", "shell", "bash", "zsh"]))
            return "󰆍"
        return "󰂚"
    }

    implicitWidth: 36
    implicitHeight: 36
    width: implicitWidth
    height: implicitHeight
    radius: Colors.pill(height)
    color: root.fill

    Behavior on color { ColorAnimation { duration: Colors.animFast } }

    ClippingRectangle {
        anchors.fill: parent
        radius: root.radius
        color: "transparent"

        Image {
            id: picture
            anchors.fill: parent
            source: root.image
            visible: root.hasImage
            fillMode: Image.PreserveAspectCrop
            sourceSize: Qt.size(96, 96)
            asynchronous: true
        }
    }

    Image {
        id: icon
        anchors.centerIn: parent
        width: Math.round(parent.width * 0.6)
        height: width
        source: root.themedIcon
        visible: root.hasIcon
        fillMode: Image.PreserveAspectFit
        sourceSize: Qt.size(64, 64)
        asynchronous: true
    }

    Text {
        anchors.centerIn: parent
        visible: !root.hasImage && !root.hasIcon
        text: root.muted ? "󰂛" : root.glyph()
        color: Colors.inkOn(root.fill)
        font.family: Colors.iconFont
        font.pixelSize: Math.round(root.width * 0.48)
    }
}
