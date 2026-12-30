import QtQuick
import QtQuick.Effects
import "../Config"
import "../Services" as Svc
import "controls"

// Píldoras con avisos de acciones, alineadas a la derecha.
Column {
    id: root

    width: 340
    spacing: 8

    Repeater {
        model: Svc.Toast.items

        delegate: Item {
            id: slot
            required property var modelData

            readonly property color tone: Svc.Toast.toneColor(modelData.tone)

            width: root.width
            height: pill.height

            transform: Translate { id: shift }

            // Solo se anima al llegar: la lista se regenera con cada cambio.
            Component.onCompleted: {
                if (Colors.animations && Date.now() - modelData.created < 250)
                    enter.start()
            }

            ParallelAnimation {
                id: enter
                NumberAnimation {
                    target: shift
                    property: "y"
                    from: 28
                    to: 0
                    duration: Colors.animShape
                    easing.type: Easing.OutBack
                    easing.overshoot: Colors.overshoot
                }
                NumberAnimation {
                    target: slot
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: Colors.animNormal
                }
            }

            RectangularShadow {
                anchors.fill: pill
                radius: pill.radius
                blur: 20
                color: Colors.shadow
                offset.y: 4
            }

            Rectangle {
                id: pill
                anchors.right: parent.right
                width: Math.min(root.width, label.implicitWidth + 98)
                height: Math.max(48, label.implicitHeight + 20)
                radius: Math.min(Colors.pill(height), Colors.pill(48))
                color: Colors.sheet

                Rectangle {
                    id: badge
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    width: 32
                    height: 32
                    radius: Colors.pill(height)
                    color: slot.tone

                    Text {
                        anchors.centerIn: parent
                        text: slot.modelData.icon || "󰋽"
                        color: Colors.inkOn(slot.tone)
                        font.family: Colors.iconFont
                        font.pixelSize: 16
                    }
                }

                Text {
                    id: label
                    anchors.left: badge.right
                    anchors.leftMargin: 11
                    anchors.right: closeButton.left
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    text: slot.modelData.text
                    color: Colors.textStrong
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    font.weight: Font.Medium
                    textFormat: Text.PlainText
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }

                ExpressiveButton {
                    id: closeButton
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    implicitHeight: 26
                    icon: "󰅖"
                    iconPixelSize: 11
                    color: closeHover.hovered ? Colors.card : "transparent"
                    accessibleName: "Cerrar aviso"
                    onClicked: Svc.Toast.dismiss(slot.modelData.id)

                    HoverHandler { id: closeHover }
                }
            }
        }
    }
}
