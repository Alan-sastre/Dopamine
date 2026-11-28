import QtQuick
import "../../Config"
import "../controls"

Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 12

    SectionTitle { text: "Elementos de la barra" }

    SettingRow {
        width: root.width
        title: "Botón del launcher"
        description: "Abre la búsqueda de aplicaciones desde la izquierda."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.showLauncherButton
            onToggled: value => Settings.showLauncherButton = value
        }
    }

    SettingRow {
        width: root.width
        title: "Workspaces"
        description: "Números de escritorio y actividad de Hyprland."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.showWorkspaces
            onToggled: value => Settings.showWorkspaces = value
        }
    }

    SettingRow {
        width: root.width
        title: "Reloj"
        description: "Hora principal en el centro de la barra."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.showClock
            onToggled: value => Settings.showClock = value
        }
    }

    SettingRow {
        width: root.width
        title: "Fecha"
        description: "Fecha corta junto al reloj."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.showDate
            onToggled: value => Settings.showDate = value
        }
    }

    SettingRow {
        width: root.width
        title: "CPU"
        description: "Uso del procesador."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.showCpu
            onToggled: value => Settings.showCpu = value
        }
    }

    SettingRow {
        width: root.width
        title: "RAM"
        description: "Uso de memoria."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.showRam
            onToggled: value => Settings.showRam = value
        }
    }

    SettingRow {
        width: root.width
        title: "Batería"
        description: "Solo aparece si el equipo tiene batería."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.showBattery
            onToggled: value => Settings.showBattery = value
        }
    }

    SettingRow {
        width: root.width
        title: "Volumen"
        description: "Icono, porcentaje y slider de PipeWire."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.showVolume
            onToggled: value => Settings.showVolume = value
        }
    }

    SettingRow {
        width: root.width
        title: "Hora a la derecha"
        description: "Muestra una segunda hora compacta antes de los ajustes."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.showTimeRight
            onToggled: value => Settings.showTimeRight = value
        }
    }

    SectionTitle { text: "Próximamente" }

    Text {
        width: root.width
        text: "Los widgets se podrán agregar a la barra desde este panel. La base ya está preparada para módulos independientes."
        color: Colors.textMuted
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeSm
        wrapMode: Text.WordWrap
        lineHeight: 1.25
    }
}
