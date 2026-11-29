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
        spacing: 22

        SectionTitle { text: "Archivo de configuración" }

        Rectangle {
            width:  root.width
            height: 82
            radius: Colors.radius
            color:  Colors.surface
            border.width: 1
            border.color: Colors.border

            Column {
                anchors {
                    fill: parent
                    margins: 12
                }
                spacing: 8

                Text {
                    width: parent.width
                    text:  Settings.configPath
                    color: Colors.textMuted
                    font.family: Colors.fontFamily
                    font.pixelSize: Colors.fontSizeXs
                    elide: Text.ElideMiddle
                }

                Row {
                    spacing: 8

                    ActionButton {
                        text: "Abrir carpeta"
                        icon: "󰉋"
                        onClicked: openFolder.running = true
                    }

                    ActionButton {
                        text: "Abrir JSON"
                        icon: "󰈙"
                        onClicked: openFile.running = true
                    }
                }
            }
        }

        Text {
            width: root.width
            text: "Cada cambio se guarda automáticamente en este archivo."
            color: Colors.textMuted
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeSm
            wrapMode: Text.WordWrap
        }

        SectionTitle { text: "Restablecer" }

        SettingRow {
            width: root.width
            title: "Valores por defecto"
            description: "Vuelve al tema Tokyo Night, barra integrada y módulos originales."

            ActionButton {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: root.confirmReset ? "Confirmar" : "Restablecer"
                icon: "󰔄"
                danger: true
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
            color: Colors.text
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeMd
            font.weight: Font.Medium
        }

        Text {
            width: root.width
            text: "Shell para Hyprland construida con Quickshell, PipeWire y UPower. Configuración persistente en JSON y temas intercambiables en caliente."
            color: Colors.textMuted
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeSm
            wrapMode: Text.WordWrap
            lineHeight: 1.3
        }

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
