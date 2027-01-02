import QtQuick
import "../Config"
import "../Services" as Svc
import "controls"

// Tarjeta de notificación compartida por el popover, la isla y los avisos.
// Dentro de un grupo no repite la app y solo redondea los extremos.
Rectangle {
    id: root

    property var notification: null
    property bool compact: false
    property int bodyLines: compact ? 2 : 3
    property int actionLimit: compact ? 2 : 3
    property bool interactive: false
    property bool grouped: false
    property real topRadius: Colors.shapeCard
    property real bottomRadius: Colors.shapeCard
    // Tiempo restante de un aviso, de 1 a 0. Negativo lo oculta.
    property real remaining: -1
    // Los avisos temporales no reciben foco de teclado: ahí no se responde.
    property bool allowReply: !interactive

    signal dismissRequested()
    signal activated()

    readonly property var n: root.notification
    readonly property int pad: 14
    readonly property int swipeLimit: 80
    readonly property string timeText: Svc.Notifications.relativeTime(
        Svc.Notifications.timeOf(root.n))

    function sendReply() {
        if (!root.n || !root.n.hasInlineReply)
            return
        const reply = replyInput.text.trim()
        if (reply.length === 0)
            return
        root.n.sendInlineReply(reply)
        replyInput.text = ""
    }

    width: parent ? parent.width : 0
    implicitHeight: content.implicitHeight + pad * 2 - (root.grouped ? 4 : 0)
    height: implicitHeight

    topLeftRadius: root.topRadius
    topRightRadius: root.topRadius
    bottomLeftRadius: root.bottomRadius
    bottomRightRadius: root.bottomRadius
    color: root.interactive ? Colors.sheet
        : hover.hovered ? Qt.lighter(Colors.card, 1.08) : Colors.card
    opacity: 1 - Math.min(0.6, Math.abs(root.x) / 260)

    Behavior on color { ColorAnimation { duration: Colors.animFast } }
    Behavior on x {
        enabled: !swipe.active
        NumberAnimation {
            duration: Colors.animShape
            easing.type: Easing.OutBack
            easing.overshoot: Colors.overshoot
        }
    }

    HoverHandler { id: hover }

    DragHandler {
        id: swipe
        target: root
        xAxis.enabled: true
        xAxis.minimum: -160
        xAxis.maximum: 160
        yAxis.enabled: false
        cursorShape: Qt.SizeHorCursor
        onActiveChanged: {
            if (swipe.active)
                return
            if (Math.abs(root.x) > root.swipeLimit)
                root.dismissRequested()
            root.x = 0
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: root.activated()
    }

    NotificationAvatar {
        id: avatar
        visible: !root.grouped
        x: root.pad
        y: root.pad
        implicitWidth: 40
        implicitHeight: 40
        appName: root.n ? root.n.appName || "" : ""
        appIcon: root.n ? root.n.appIcon || "" : ""
        image: root.n ? root.n.image || "" : ""
        urgency: root.n ? root.n.urgency : 1
    }

    Column {
        id: content
        x: root.grouped ? root.pad + 2 : avatar.x + avatar.width + 12
        y: root.pad - (root.grouped ? 2 : 0)
        width: parent.width - x - root.pad
        spacing: 3

        Item {
            width: parent.width
            height: Math.max(summaryText.implicitHeight, 22)

            Text {
                id: summaryText
                anchors.left: parent.left
                anchors.right: timeLabel.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                text: root.n ? (root.n.summary || root.n.appName || "Notificación") : ""
                color: Colors.textStrong
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeSm
                font.weight: Font.DemiBold
                textFormat: Text.PlainText
                elide: Text.ElideRight
            }

            Text {
                id: timeLabel
                anchors.right: closeButton.left
                anchors.rightMargin: text.length > 0 ? 6 : 0
                anchors.verticalCenter: parent.verticalCenter
                text: root.timeText
                color: Colors.textOnCard
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
            }

            ExpressiveButton {
                id: closeButton
                anchors.right: parent.right
                anchors.rightMargin: -4
                anchors.verticalCenter: parent.verticalCenter
                implicitHeight: 24
                icon: "󰅖"
                iconPixelSize: 11
                color: hoveredFill
                accessibleName: "Descartar notificación"
                onClicked: root.dismissRequested()

                readonly property color hoveredFill: closeHover.hovered
                    ? Colors.control : "transparent"
                HoverHandler { id: closeHover }
            }
        }

        Text {
            width: parent.width
            visible: text.length > 0
            text: root.n ? (root.n.body || "") : ""
            color: Colors.textOnCard
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeXs
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            maximumLineCount: root.bodyLines
            lineHeight: 1.12
            elide: Text.ElideRight
        }

        Item {
            width: 1
            height: 4
            visible: actionFlow.visible || replyBox.visible
        }

        Flow {
            id: actionFlow
            width: parent.width
            spacing: 6
            visible: root.n !== null && (root.n.actions || []).length > 0

            Repeater {
                model: root.n && root.n.actions
                    ? root.n.actions.slice(0, root.actionLimit) : []

                delegate: ExpressiveButton {
                    required property var modelData
                    required property int index

                    implicitHeight: 30
                    tone: index === 0 ? "accent" : "neutral"
                    onCard: true
                    text: modelData.text || "Abrir"
                    onClicked: Svc.Notifications.invoke(modelData)
                }
            }
        }

        Item {
            width: 1
            height: 3
            visible: actionFlow.visible && replyBox.visible
        }

        Rectangle {
            id: replyBox
            width: parent.width
            height: 38
            radius: Colors.pill(height)
            visible: root.allowReply && root.n !== null
                && root.n.hasInlineReply === true
            color: Colors.sheet
            border.width: replyInput.activeFocus ? 2 : 0
            border.color: Colors.accent

            TextInput {
                id: replyInput
                anchors.left: parent.left
                anchors.leftMargin: 15
                anchors.right: sendButton.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                color: Colors.textStrong
                selectionColor: Colors.accent
                selectedTextColor: Colors.inkOn(Colors.accent)
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                selectByMouse: true
                clip: true
                activeFocusOnTab: true
                onAccepted: root.sendReply()

                Text {
                    anchors.fill: parent
                    visible: replyInput.text.length === 0
                    text: root.n && root.n.inlineReplyPlaceholder
                        ? root.n.inlineReplyPlaceholder : "Responder…"
                    color: Colors.textOnCard
                    font: replyInput.font
                    elide: Text.ElideRight
                }
            }

            ExpressiveButton {
                id: sendButton
                anchors.right: parent.right
                anchors.rightMargin: 4
                anchors.verticalCenter: parent.verticalCenter
                implicitHeight: 30
                icon: "󰒊"
                iconPixelSize: 13
                tone: "accent"
                enabled: replyInput.text.trim().length > 0
                accessibleName: "Enviar respuesta"
                onClicked: root.sendReply()
            }
        }

        Item {
            width: parent.width
            height: 8
            visible: root.remaining >= 0

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width * Math.max(0, Math.min(1, root.remaining))
                height: 3
                radius: 1.5
                color: root.n && root.n.urgency >= 2 ? Colors.red : Colors.accent

                // Igual que el intervalo del servicio, para un avance continuo.
                Behavior on width {
                    enabled: Colors.animations
                    NumberAnimation { duration: 400 }
                }
            }
        }
    }
}
