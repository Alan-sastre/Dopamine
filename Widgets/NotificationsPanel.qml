import QtQuick
import "../Config"
import "../Services" as Svc
import "controls"

// Notificaciones: resumen en el popover y lista más larga en la isla (`full`).
Column {
    id: root

    property bool full: false
    readonly property int limit: root.full ? 5 : 3
    readonly property bool empty: Svc.Notifications.count === 0
        && Svc.Notifications.historyCount === 0
    signal openAll()

    width: parent ? parent.width : 0
    spacing: 12

    NotificationList {
        compact: !root.full
        limit: root.limit
        allowHistory: true
        visible: !root.empty
    }

    EmptyState {
        visible: root.empty
        icon: "󰄬"
        title: "Todo al día"
    }

    Text {
        visible: root.full && Svc.Notifications.count > root.limit
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: "+" + (Svc.Notifications.count - root.limit) + " más"
        color: Colors.textOnCard
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
    }

    Row {
        width: parent.width
        spacing: 8

        ExpressiveButton {
            width: (parent.width - parent.spacing) / 2
            implicitHeight: 40
            icon: Svc.Notifications.dnd ? "󰂛" : "󰂚"
            text: "No molestar"
            checked: Svc.Notifications.dnd
            onClicked: {
                Svc.Notifications.toggleDnd()
                Svc.Toast.info(Svc.Notifications.dnd
                    ? "No molestar activado" : "No molestar desactivado")
            }
        }

        ExpressiveButton {
            width: (parent.width - parent.spacing) / 2
            implicitHeight: 40
            icon: Settings.notificationSound ? "󰕾" : "󰖁"
            text: Settings.notificationSound ? "Con sonido" : "Sin sonido"
            accessibleName: "Sonido de las notificaciones"
            checked: Settings.notificationSound
            onClicked: Svc.Notifications.setSound(!Settings.notificationSound)
        }
    }

    Row {
        width: parent.width
        spacing: 8

        ExpressiveButton {
            width: parent.width - (root.full ? 0 : allButton.width + parent.spacing)
            implicitHeight: 40
            icon: "󰆴"
            text: "Limpiar"
            enabled: !root.empty
            onClicked: Svc.Notifications.clearAll()
        }

        ExpressiveButton {
            id: allButton
            visible: !root.full
            implicitHeight: 40
            icon: "󰏌"
            text: Svc.Notifications.count > root.limit
                ? "+" + (Svc.Notifications.count - root.limit) : ""
            accessibleName: "Ver todas en la isla"
            onClicked: root.openAll()
        }
    }
}
