import QtQuick
import "../../Config"
import "../../Services" as Svc
import "../controls"

Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 22

    SectionTitle { text: "Isla dinámica" }

    Text {
        width: root.width
        text: "La isla del centro de la barra cambia de contenido: calendario, sistema, batería, audio, reproductor y notificaciones. Los módulos ligeros abren un panel junto a la barra; los demás usan esta isla."
        color: Colors.textMuted
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeSm
        wrapMode: Text.WordWrap
        lineHeight: 1.25
    }

    SettingRow {
        width: root.width
        title: "Activar isla"
        description: "Convierte el centro de la barra en una cápsula interactiva."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.islandEnabled
            onToggled: value => Settings.islandEnabled = value
        }
    }

    SettingRow {
        width: root.width
        title: "Reproductor en la isla"
        description: "Muestra la canción actual y abre el panel MPRIS."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.islandShowMedia
            onToggled: value => Settings.islandShowMedia = value
        }
    }

    SettingRow {
        width: root.width
        title: "Notificaciones en la isla"
        description: "Muestra el centro de notificaciones nativo y su estado."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.islandShowNotifications
            onToggled: value => Settings.islandShowNotifications = value
        }
    }

    SettingRow {
        width: root.width
        title: "GitHub en el inicio"
        description: "Muestra el total de contribuciones y abre el panel de GitHub."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.islandShowGithub
            onToggled: value => Settings.islandShowGithub = value
        }
    }

    SettingRow {
        width: root.width
        title: "Portapapeles en el inicio"
        description: "Muestra la última entrada copiada y abre el historial."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.islandShowClipboard
            onToggled: value => Settings.islandShowClipboard = value
        }
    }

    SectionTitle { text: "Acciones rápidas" }

    Row {
        width: root.width
        spacing: 8

        ActionButton {
            text: "Abrir isla"
            icon: "󰕰"
            onClicked: Svc.UI.openIsland("home")
        }

        ActionButton {
            text: Svc.Notifications.dnd ? "Desactivar DND" : "No molestar"
            icon: Svc.Notifications.dnd ? "󰂛" : "󰂚"
            onClicked: Svc.Notifications.toggleDnd()
        }

        ActionButton {
            text: "Ver notificaciones"
            icon: "󰂚"
            onClicked: Svc.Notifications.openPanel()
        }
    }

    SectionTitle { text: "Estado" }

    SettingRow {
        width: root.width
        title: "Reproductor"
        description: Svc.Media.available
            ? Svc.Media.title + " · " + (Svc.Media.artist || Svc.Media.identity)
            : "No hay ningún reproductor MPRIS activo."

        Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: Svc.Media.available ? (Svc.Media.playing ? "Reproduciendo" : "En pausa") : "—"
            color: Svc.Media.available ? Colors.accent : Colors.textSubtle
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeXs
        }
    }

    SettingRow {
        width: root.width
        title: "Notificaciones"
        description: Svc.Notifications.available
            ? Svc.Notifications.count + " activas · Dopamine"
            : "Daemon nativo no disponible."

        Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: Svc.Notifications.dnd ? "No molestar" : "Normal"
            color: Svc.Notifications.dnd ? Colors.yellow : Colors.textMuted
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeXs
        }
    }

    Text {
        width: root.width
        text: "La isla usa MPRIS para el reproductor y el NotificationServer de Quickshell para las notificaciones. Dopamine es ahora el daemon del sistema."
        color: Colors.textSubtle
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
        wrapMode: Text.WordWrap
        lineHeight: 1.25
        topPadding: 4
    }
}
