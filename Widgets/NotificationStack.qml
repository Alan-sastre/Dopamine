import QtQuick
import QtQuick.Effects
import "../Config"
import "../Services" as Svc

// Pila de avisos temporales. Cada tarjeta flota por separado y entra desde
// el borde; al pasar el puntero, el tiempo se detiene.
Column {
    id: root

    width: 364
    spacing: 10

    HoverHandler {
        onHoveredChanged: Svc.Notifications.popupsPaused = hovered
    }

    Repeater {
        model: Svc.Notifications.popupEntries

        delegate: Item {
            id: slot
            required property var modelData

            width: root.width
            height: card.height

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
                    property: "x"
                    from: 60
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
                anchors.fill: card
                radius: card.topRadius
                blur: 22
                color: Colors.shadow
                offset.y: 5
                opacity: card.opacity
            }

            NotificationCard {
                id: card
                notification: slot.modelData.notification
                interactive: true
                topRadius: Colors.shapeSheet
                bottomRadius: Colors.shapeSheet
                remaining: (slot.modelData.until - Svc.Notifications.popupClock)
                    / slot.modelData.duration
                onDismissRequested: Svc.Notifications.removePopup(slot.modelData.notification.id)
                onActivated: Svc.Notifications.removePopup(slot.modelData.notification.id)
            }
        }
    }
}
