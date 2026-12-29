import QtQuick
import Quickshell
import "../Config"

// Tarjeta de notificación compartida por el popover, la isla y los avisos.
// El icono de la app se resuelve con el tema de iconos y, si no existe,
// cae a una inicial con el color de acento.
Rectangle {
    id: root

    property var notification: null
    property bool compact: false
    property int bodyLines: compact ? 2 : 3
    property int actionLimit: compact ? 2 : 3
    property bool interactive: false
    property bool grouped: false
    // Los avisos temporales no reciben foco de teclado: ahí no se responde.
    property bool allowReply: !interactive

    signal dismissRequested()
    signal activated()

    readonly property var n: root.notification
    readonly property bool showHeader: !root.grouped
    readonly property int urgency: root.n ? root.n.urgency : 1
    readonly property color urgencyColor: urgency >= 2 ? Colors.red
        : urgency <= 0 ? Colors.textSubtle : Colors.accent
    readonly property string appName: root.n ? (root.n.appName || "Notificación") : ""
    readonly property string appIconName: root.n ? String(root.n.appIcon || "").trim() : ""
    readonly property string resolvedIcon: root.resolveIcon()
    readonly property string fallbackGlyph: root.resolveFallbackGlyph()
    readonly property int iconSize: compact ? 28 : 32
    readonly property int pad: compact ? 9 : 11

    function resolveIcon() {
        const raw = root.appIconName
        if (raw.length === 0)
            return ""
        if (raw.startsWith("image://") || raw.startsWith("file://")
                || raw.startsWith("/"))
            return raw
        if (Quickshell.hasThemeIcon(raw))
            return Quickshell.iconPath(raw)
        return ""
    }

    function sendReply() {
        if (!root.n || !root.n.hasInlineReply)
            return
        const reply = replyInput.text.trim()
        if (reply.length === 0)
            return
        root.n.sendInlineReply(reply)
        replyInput.text = ""
    }

    function resolveFallbackGlyph() {
        const haystack = (root.appName + " " + root.appIconName).toLowerCase()
        if (haystack.includes("reboot") || haystack.includes("restart")
                || haystack.includes("reinici"))
            return "󰜉"
        if (haystack.includes("update") || haystack.includes("actualiz")
                || haystack.includes("cachyos"))
            return "󰚰"
        if (haystack.includes("fish") || haystack.includes("terminal")
                || haystack.includes("ghostty") || haystack.includes("kitty")
                || haystack.includes("alacritty") || haystack.includes("shell")
                || haystack.includes("bash") || haystack.includes("zsh"))
            return "󰆍"
        return "󰂚"
    }

    width: parent ? parent.width : 0
    implicitHeight: content.implicitHeight + pad * 2
    height: implicitHeight

    radius: compact ? Colors.radiusSm : Colors.radius
    color: hover.hovered || root.interactive ? Colors.surface : Colors.overlay
    border.width: 1
    border.color: Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.35)
    clip: true

    Behavior on color { ColorAnimation { duration: Colors.animFast } }
    Behavior on x {
        enabled: !swipe.active
        NumberAnimation { duration: Colors.animFast; easing.type: Easing.OutCubic }
    }

    HoverHandler { id: hover }

    DragHandler {
        id: swipe
        target: root
        xAxis.enabled: true
        xAxis.minimum: -120
        xAxis.maximum: 160
        yAxis.enabled: false
        cursorShape: Qt.SizeHorCursor
        onActiveChanged: {
            if (swipe.active)
                return
            if (root.x > 80)
                root.dismissRequested()
            root.x = 0
        }
    }

    // Barra de urgencia.
    Rectangle {
        anchors {
            left: parent.left
            top: parent.top
            bottom: parent.bottom
        }
        width: 3
        color: root.urgencyColor
        opacity: 0.85
    }

    Row {
        id: content
        x: root.pad + 6
        y: root.pad
        width: parent.width - root.pad * 2 - 6 - 18
        spacing: root.showHeader ? 9 : 0

        Rectangle {
            visible: root.showHeader
            width: root.compact ? 28 : 32
            height: width
            radius: 9
            color: Qt.rgba(root.urgencyColor.r, root.urgencyColor.g,
                root.urgencyColor.b, 0.16)

            Image {
                id: appIcon
                anchors.fill: parent
                anchors.margins: 5
                source: root.resolvedIcon
                visible: source !== "" && status === Image.Ready
                fillMode: Image.PreserveAspectFit
                asynchronous: true
            }

            Text {
                anchors.centerIn: parent
                visible: !appIcon.visible
                text: root.fallbackGlyph
                color: root.urgencyColor
                font.family: Colors.iconFont
                font.pixelSize: root.compact ? 15 : 17
            }
        }

        Column {
            width: parent.width - (root.showHeader ? (root.compact ? 37 : 41) : 0)
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Text {
                width: parent.width
                visible: root.showHeader
                text: root.appName
                color: Colors.textMuted
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                elide: Text.ElideRight
            }

            Text {
                width: parent.width
                visible: text.length > 0
                text: root.n ? (root.n.summary || "") : ""
                color: Colors.text
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeSm
                font.weight: Font.Medium
                elide: Text.ElideRight
            }

            Text {
                width: parent.width
                visible: text.length > 0
                text: root.n ? (root.n.body || "") : ""
                color: Colors.textMuted
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                maximumLineCount: root.bodyLines
                elide: Text.ElideRight
            }

            Row {
                width: parent.width
                spacing: 6
                visible: root.n && root.n.actions && root.n.actions.length > 0

                Repeater {
                    model: root.n && root.n.actions
                        ? root.n.actions.slice(0, root.actionLimit) : []

                    delegate: Rectangle {
                        required property var modelData

                        height: 21
                        width: actionLabel.implicitWidth + 16
                        radius: 6
                        color: actionMouse.containsMouse
                            ? Qt.rgba(Colors.accent.r, Colors.accent.g, Colors.accent.b, 0.18)
                            : Colors.overlay
                        border.width: 1
                        border.color: Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.5)

                        Text {
                            id: actionLabel
                            anchors.centerIn: parent
                            text: modelData.text || "Abrir"
                            color: actionMouse.containsMouse ? Colors.accent : Colors.text
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                        }

                        MouseArea {
                            id: actionMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: modelData.invoke()
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 28
                radius: 6
                visible: root.allowReply && root.n !== null
                    && root.n.hasInlineReply === true
                color: Colors.overlay
                border.width: 1
                border.color: replyInput.activeFocus ? Colors.accent
                    : Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.5)

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 4
                    spacing: 4

                    Item {
                        width: parent.width - 28
                        height: parent.height

                        TextInput {
                            id: replyInput
                            anchors.fill: parent
                            color: Colors.text
                            selectionColor: Colors.accent
                            selectedTextColor: Colors.bg
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                            verticalAlignment: TextInput.AlignVCenter
                            selectByMouse: true
                            clip: true
                            onAccepted: root.sendReply()
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: replyInput.text.length === 0
                            text: root.n && root.n.inlineReplyPlaceholder
                                ? root.n.inlineReplyPlaceholder : "Responder…"
                            color: Colors.textSubtle
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                            elide: Text.ElideRight
                            width: parent.width
                        }
                    }

                    Rectangle {
                        width: 24
                        height: 22
                        anchors.verticalCenter: parent.verticalCenter
                        radius: 5
                        color: replySendMouse.containsMouse && replyInput.text.trim().length > 0
                            ? Colors.accent
                            : Qt.rgba(Colors.accent.r, Colors.accent.g, Colors.accent.b, 0.14)

                        Text {
                            anchors.centerIn: parent
                            text: "󰅂"
                            color: replySendMouse.containsMouse && replyInput.text.trim().length > 0
                                ? Colors.bg : Colors.accent
                            font.family: Colors.iconFont
                            font.pixelSize: 12
                        }

                        MouseArea {
                            id: replySendMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.sendReply()
                        }
                    }
                }
            }
        }
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: 9
        anchors.top: parent.top
        anchors.topMargin: 7
        text: "󰅖"
        color: closeMouse.containsMouse ? Colors.red : Colors.textSubtle
        font.family: Colors.iconFont
        font.pixelSize: 11

        MouseArea {
            id: closeMouse
            anchors.fill: parent
            anchors.margins: -5
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.dismissRequested()
        }
    }

    MouseArea {
        anchors.fill: parent
        z: -1
        cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: root.activated()
    }
}
