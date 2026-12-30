import QtQuick
import "../../Config"
import "../controls"

Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 3

    SectionTitle { text: "Tamaño" }

    SettingRow {
        title: "Ancho"
        description: "Ancho máximo de la caja de búsqueda."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 480
            to: 900
            step: 10
            current: Settings.launcherWidth
            suffix: " px"
            onChanged: value => Settings.launcherWidth = Math.round(value)
        }
    }

    SettingRow {
        title: "Alto"
        description: "Altura máxima de la lista de resultados."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 320
            to: 700
            step: 10
            current: Settings.launcherHeight
            suffix: " px"
            onChanged: value => Settings.launcherHeight = Math.round(value)
        }
    }

    SettingRow {
        title: "Opacidad"
        description: "Transparencia del fondo del launcher."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0.35
            to: 1
            step: 0.05
            decimals: 2
            current: Settings.launcherOpacity
            onChanged: value => Settings.launcherOpacity = value
        }
    }

    SectionTitle { text: "Comportamiento" }

    SettingRow {
        title: "Mostrar descripciones"
        description: "Nombre genérico o comentario de cada aplicación."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.launcherDescriptions
            onToggled: value => Settings.launcherDescriptions = value
        }
    }

    SettingRow {
        title: "Búsqueda difusa"
        description: "Coincide por prefijo, palabra o subsecuencia, no solo por texto exacto."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.launcherFuzzy
            onToggled: value => Settings.launcherFuzzy = value
        }
    }

    Text {
        width: root.width
        text: "Atajo: SUPER + A. También puedes abrirlo desde la barra o con:\nqs -p ~/Documentos/Dopamine ipc call launcher toggle"
        color: Colors.textOnCard
        font.family: Colors.fontFamily
        font.pixelSize: Colors.fontSizeXs
        wrapMode: Text.WordWrap
        lineHeight: 1.3
        leftPadding: 4
        topPadding: 8
    }
}
