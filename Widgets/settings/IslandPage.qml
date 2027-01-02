import QtQuick
import "../../Config"
import "../../Services" as Svc
import "../controls"

Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 3

    SectionTitle { text: "Isla dinámica" }

    SettingsNote { text: "La isla del centro de la barra cambia de contenido: calendario, sistema, batería, audio, reproductor y notificaciones. Los módulos ligeros abren un panel junto a la barra; los demás usan esta isla." }

    SettingRow {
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
        title: "Sonido de las notificaciones"
        description: "Suena al llegar un aviso. No suena en «No molestar» ni con las apps silenciadas."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            accessibleName: "Sonido de las notificaciones"
            checked: Settings.notificationSound
            onToggled: value => Svc.Notifications.setSound(value)
        }
    }

    SettingRow {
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
        id: githubRow
        property bool invalid: false
        title: "Usuario de GitHub"
        description: githubRow.invalid ? "Eso no es un nombre de usuario válido."
            : Svc.Github.user === "" ? "Escríbelo y pulsa Enter. Solo se lee tu perfil público."
            : Svc.Github.loading ? "Leyendo el perfil…"
            : Svc.Github.userUnknown ? "No existe ningún perfil con ese nombre."
            : Svc.Github.available ? Svc.Github.totalLabel + " contribuciones este año."
            : "No se pudo conectar con GitHub. Se reintentará solo."

        TextBox {
            implicitWidth: 240
            width: implicitWidth
            anchors.verticalCenter: parent.verticalCenter
            color: Colors.control
            icon: "󰊤"
            placeholder: "Tu usuario"
            accessibleName: "Usuario de GitHub"
            text: Settings.githubUser
            onTextChanged: githubRow.invalid = false
            onAccepted: {
                githubRow.invalid = !Svc.Github.setUser(text)
                if (!githubRow.invalid) text = Settings.githubUser
            }
            onEscaped: Svc.UI.closeSettings()
        }
    }

    SettingRow {
        title: "Portapapeles en el inicio"
        description: "Muestra la última entrada copiada y abre el historial."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.islandShowClipboard
            onToggled: value => Settings.islandShowClipboard = value
        }
    }

    WeatherSettings {}

    SectionTitle { text: "Acciones rápidas" }

    Row {
        width: root.width
        spacing: 8

        ExpressiveButton {
            text: "Abrir isla"
            icon: "󰕰"
            onClicked: Svc.UI.openIsland("home")
        }

        ExpressiveButton {
            text: Svc.Notifications.dnd ? "Desactivar DND" : "No molestar"
            icon: Svc.Notifications.dnd ? "󰂛" : "󰂚"
            onClicked: Svc.Notifications.toggleDnd()
        }

        ExpressiveButton {
            text: "Ver notificaciones"
            icon: "󰂚"
            onClicked: Svc.Notifications.openPanel()
        }
    }

    SectionTitle { text: "Estado" }

    SettingRow {
        title: "Reproductor"
        description: Svc.Media.available
            ? Svc.Media.title + " · " + (Svc.Media.artist || Svc.Media.identity)
            : "No hay ningún reproductor MPRIS activo."

        Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: Svc.Media.available ? (Svc.Media.playing ? "Reproduciendo" : "En pausa") : "—"
            color: Svc.Media.available ? Colors.accent : Colors.textOnCard
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeXs
        }
    }

    SettingRow {
        title: "Notificaciones"
        description: Svc.Notifications.available
            ? Svc.Notifications.count + " activas · Dopamine"
            : "Daemon nativo no disponible."

        Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: Svc.Notifications.dnd ? "No molestar" : "Normal"
            color: Svc.Notifications.dnd ? Colors.yellow : Colors.textOnCard
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeXs
        }
    }

    SettingsNote { text: "La isla usa MPRIS para el reproductor y el NotificationServer de Quickshell para las notificaciones. Dopamine es ahora el daemon del sistema." }
}
