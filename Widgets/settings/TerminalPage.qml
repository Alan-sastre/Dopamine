import QtQuick
import Quickshell
import Quickshell.Io
import "../../Config"
import "../controls"

Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 22

    property string status: ""

    SectionTitle { text: "Vista previa" }

    Rectangle {
        width: root.width
        height: 150
        radius: Colors.radius
        color: Colors.bg
        border.width: 1
        border.color: Colors.border
        clip: true

        Rectangle {
            anchors.centerIn: parent
            width: root.width - 36
            height: 120
            radius: Math.max(6, Colors.radiusSm)
            color: Qt.rgba(0.04, 0.05, 0.07, Math.max(0.35, Settings.terminalOpacity))
            border.width: 1
            border.color: Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.55)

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
        width: root.width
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
        width: root.width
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
        width: root.width
        title: "Tamaño de letra"
        description: "Tamaño base en píxeles."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 9
            to: 20
            step: 1
            value: Settings.terminalFontSize
            suffix: " px"
            onMoved: value => Settings.terminalFontSize = Math.round(value)
        }
    }

    SettingRow {
        width: root.width
        title: "Opacidad del fondo"
        description: "Transparencia de la ventana de Ghostty."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0.5
            to: 1
            step: 0.05
            decimals: 2
            value: Settings.terminalOpacity
            onMoved: value => Settings.terminalOpacity = value
        }
    }

    SettingRow {
        width: root.width
        title: "Relleno interior"
        description: "Espacio entre el texto y el borde."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0
            to: 28
            step: 1
            value: Settings.terminalPadding
            suffix: " px"
            onMoved: value => Settings.terminalPadding = Math.round(value)
        }
    }

    SectionTitle { text: "Aplicar" }

    Row {
        width: root.width
        spacing: 8

        ActionButton {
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

        ActionButton {
            text: "Abrir terminal"
            icon: "󰆍"
            onClicked: {
                openProc.command = [Settings.terminalApp]
                openProc.running = true
            }
        }
    }

    Text {
        width: root.width
        text: root.status !== "" ? root.status
            : "Se escribe un archivo gestionado en ~/.config/dopamine/terminal/ y se añade un include a ~/.config/ghostty/config. El resto de tu configuración no se toca. Los cambios se ven en terminales nuevas."
        color: root.status !== "" ? Colors.green : Colors.textSubtle
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
        wrapMode: Text.WordWrap
        lineHeight: 1.3
    }

    Text {
        width: root.width
        text: "Alacritty y otros emuladores no se modifican automáticamente; puedes usar los mismos valores (fuente, tamaño, opacidad y relleno) en su configuración."
        color: Colors.textMuted
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
        wrapMode: Text.WordWrap
        lineHeight: 1.3
    }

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
