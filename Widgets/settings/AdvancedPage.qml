import QtQuick
import Quickshell.Io
import "../../Config"
import "../controls"

Item {
    id: root

    property bool confirmReset: false

    width: parent ? parent.width : 0
    implicitHeight: pageColumn.implicitHeight

    Column {
        id: pageColumn
        width: root.width
        spacing: 3

        SectionTitle { text: "Pantalla" }

        SettingRow {
            title: "Apagar la pantalla sin uso"
            description: "Minutos sin tocar teclado ni ratón. No bloquea ni suspende el equipo."

            Segmented {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                options: [
                    { value: "0", label: "Nunca" },
                    { value: "5", label: "5" },
                    { value: "10", label: "10" },
                    { value: "15", label: "15" },
                    { value: "30", label: "30" }
                ]
                current: String(Settings.screenOffMinutes)
                onSelected: value => Settings.screenOffMinutes = Number(value)
            }
        }

        SectionTitle { text: "Archivo de configuración" }

        Rectangle {
            width:  root.width
            height: 104
            radius: Colors.shapeCard
            color: Colors.card

            Column {
                anchors {
                    fill: parent
                    margins: 18
                }
                spacing: 14

                Text {
                    width: parent.width
                    text:  Settings.configPath
                    color: Colors.textOnCard
                    font.family: Colors.fontFamily
                    font.pixelSize: Colors.fontSizeXs
                    elide: Text.ElideMiddle
                }

                Row {
                    spacing: 8

                    ExpressiveButton {
                        onCard: true
                        text: "Abrir carpeta"
                        icon: "󰉋"
                        onClicked: openFolder.running = true
                    }

                    ExpressiveButton {
                        onCard: true
                        text: "Abrir JSON"
                        icon: "󰈙"
                        onClicked: openFile.running = true
                    }
                }
            }
        }

        SettingsNote { text: "Cada cambio se guarda automáticamente en este archivo." }

        SectionTitle { text: "Restablecer" }

        SettingRow {
            title: "Valores por defecto"
            description: "Vuelve al tema Tokyo Night, barra integrada y módulos originales."

            ExpressiveButton {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: root.confirmReset ? "Confirmar" : "Restablecer"
                icon: "󰑓"
                tone: "danger"
                onClicked: {
                    if (root.confirmReset) {
                        Settings.reset()
                        root.confirmReset = false
                    } else {
                        root.confirmReset = true
                        resetTimer.restart()
                    }
                }
            }
        }

        SectionTitle { text: "Acerca de" }

        Text {
            width: root.width
            text: "Dopamine " + Settings.version
            color: Colors.textStrong
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeMd
            font.weight: Font.Medium
            leftPadding: 4
        }

        SettingsNote { text: "Shell para Hyprland construida con Quickshell, PipeWire y UPower. Configuración persistente en JSON y temas intercambiables en caliente." }

        Item { width: 1; height: 4 }
    }

    Process {
        id: openFolder
        command: ["xdg-open", Settings.configDir]
    }

    Process {
        id: openFile
        command: ["xdg-open", Settings.configPath]
    }

    Timer {
        id: resetTimer
        interval: 3000
        onTriggered: root.confirmReset = false
    }
}
