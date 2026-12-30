import QtQuick
import Quickshell
import Quickshell.Io
import "../../Config"
import "../controls"

Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 3

    property string status: ""

    SectionTitle { text: "Vista previa" }

    Rectangle {
        width: root.width
        height: 158
        radius: Colors.shapeCard
        color: Colors.card

        Rectangle {
            anchors.centerIn: parent
            width: root.width - 32
            height: 126
            radius: Colors.shapeActive
            clip: true
            color: Qt.rgba(0.04, 0.05, 0.07, Math.max(0.35, Settings.terminalOpacity))

            Column {
                anchors {
                    fill: parent
                    margins: Math.max(4, Settings.terminalPadding * 0.7)
                }
                spacing: 5

                Row {
                    spacing: 5

                    Repeater {
                        model: ["#ff5f57", "#febc2e", "#28c840"]

                        delegate: Rectangle {
                            required property string modelData
                            width: 7
                            height: 7
                            radius: 3.5
                            color: modelData
                        }
                    }
                }

                Text {
                    text: "alan@dopamine  ~"
                    color: Colors.green
                    font.family: Settings.terminalFont
                    font.pixelSize: Math.max(9, Math.min(18, Settings.terminalFontSize))
                }

                Text {
                    text: "❯ neofetch"
                    color: Colors.text
                    font.family: Settings.terminalFont
                    font.pixelSize: Math.max(9, Math.min(18, Settings.terminalFontSize))
                }

                Text {
                    text: "Dopamine · Ghostty"
                    color: Colors.textMuted
                    font.family: Settings.terminalFont
                    font.pixelSize: Math.max(8, Settings.terminalFontSize - 3)
                }
            }
        }
    }

    SectionTitle { text: "Aplicación" }

    SettingRow {
        title: "Emulador"
        description: "Se usa al abrir la terminal desde Dopamine."

        Segmented {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            options: [
                { value: "ghostty", label: "Ghostty" },
                { value: "alacritty", label: "Alacritty" }
            ]
            current: Settings.terminalApp
            onSelected: value => Settings.terminalApp = value
        }
    }

    SettingRow {
        title: "Fuente"
        description: "Tipografía de la terminal."

        Segmented {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            options: [
                { value: "JetBrainsMono Nerd Font", label: "JetBrains" },
                { value: "FiraCode Nerd Font", label: "Fira" },
                { value: "monospace", label: "Mono" }
            ]
            current: Settings.terminalFont
            onSelected: value => Settings.terminalFont = value
        }
    }

    SettingRow {
        title: "Tamaño de letra"
        description: "Tamaño base en píxeles."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 9
            to: 20
            step: 1
            current: Settings.terminalFontSize
            suffix: " px"
            onChanged: value => Settings.terminalFontSize = Math.round(value)
        }
    }

    SettingRow {
        title: "Opacidad del fondo"
        description: "Transparencia de la ventana de Ghostty."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0.5
            to: 1
            step: 0.05
            decimals: 2
            current: Settings.terminalOpacity
            onChanged: value => Settings.terminalOpacity = value
        }
    }

    SettingRow {
        title: "Relleno interior"
        description: "Espacio entre el texto y el borde."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0
            to: 28
            step: 1
            current: Settings.terminalPadding
            suffix: " px"
            onChanged: value => Settings.terminalPadding = Math.round(value)
        }
    }

    SectionTitle { text: "Aplicar" }

    Row {
        width: root.width
        spacing: 8

        ExpressiveButton {
            text: "Aplicar a Ghostty"
            icon: "󰄬"
            onClicked: {
                applyProc.command = ["python3", Quickshell.shellPath("scripts/terminal.py"),
                    "--font", Settings.terminalFont,
                    "--size", String(Settings.terminalFontSize),
                    "--opacity", String(Settings.terminalOpacity),
                    "--padding", String(Settings.terminalPadding)]
                applyProc.running = true
            }
        }

        ExpressiveButton {
            text: "Abrir terminal"
            icon: "󰆍"
            onClicked: {
                openProc.command = [Settings.terminalApp]
                openProc.running = true
            }
        }
    }

    SettingsNote {
        text: root.status !== "" ? root.status
            : "Se escribe un archivo gestionado en ~/.config/dopamine/terminal/ y se añade un include a ~/.config/ghostty/config. El resto de tu configuración no se toca. Los cambios se ven en terminales nuevas."
        color: root.status === "" ? Colors.textOnCard : Colors.textStrong
    }

    SettingsNote { text: "Alacritty y otros emuladores no se modifican automáticamente; puedes usar los mismos valores (fuente, tamaño, opacidad y relleno) en su configuración." }

    Process {
        id: applyProc
        command: ["true"]
        onExited: exitCode => {
            root.status = exitCode === 0
                ? "Configuración aplicada. Abre una terminal nueva para verla."
                : "No se pudo aplicar la configuración."
        }
    }

    Process {
        id: openProc
        command: ["true"]
        onExited: exitCode => {
            if (exitCode !== 0)
                root.status = "No se pudo abrir " + Settings.terminalApp + "."
        }
    }
}
