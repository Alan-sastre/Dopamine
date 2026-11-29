import QtQuick
import Quickshell.Io
import "../../Config"
import "../controls"

Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 22

    SectionTitle { text: "Vista previa" }

    BarPreview { width: root.width }

    SectionTitle { text: "Tema" }

    Grid {
        id: themeGrid
        width: root.width
        columns: 3
        spacing: 10

        Repeater {
            model: Themes.list

            delegate: ThemeCard {
                width: (themeGrid.width - themeGrid.spacing * 2) / 3
                theme: modelData
                selected: Settings.theme === modelData.id
                onClicked: Settings.theme = modelData.id
            }
        }
    }

    SectionTitle { text: "Fondo de pantalla" }

    SettingRow {
        width: root.width
        title: "Sincronizar con el wallpaper"
        description: "Extrae la paleta del fondo activo y la aplica a toda la shell."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.wallpaperSync
            onToggled: value => {
                Settings.wallpaperSync = value
                if (value) Wallpaper.refresh()
            }
        }
    }

    Row {
        width: root.width
        spacing: 10

        ActionButton {
            text: "Extraer ahora"
            icon: "󰑐"
            onClicked: Wallpaper.refresh()
        }

        Rectangle {
            width: 28
            height: 28
            radius: 14
            color: Wallpaper.ready ? Wallpaper.accent : Colors.surface
            border.width: 1
            border.color: Colors.border
        }

        Rectangle {
            width: 28
            height: 28
            radius: 14
            color: Wallpaper.ready ? Wallpaper.bg : Colors.bg
            border.width: 1
            border.color: Colors.border
        }

        Text {
            width: parent.width - 100
            anchors.verticalCenter: parent.verticalCenter
            text: Wallpaper.ready
                ? (Wallpaper.path.split("/").pop() + " · " + Wallpaper.source)
                : "Sin wallpaper detectado (awww, swww o hyprpaper)"
            color: Colors.textMuted
            font.family: Colors.fontFamily
            font.pixelSize: Colors.fontSizeXs
            elide: Text.ElideMiddle
        }
    }

    Rectangle {
        width: root.width
        height: 132
        radius: Colors.radius
        color: Colors.overlay
        border.width: 1
        border.color: Colors.border

        Column {
            anchors {
                fill: parent
                margins: 10
            }
            spacing: 6

            Row {
                width: parent.width

                Text {
                    text: "Carpetas de fondos"
                    color: Colors.text
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeSm
                    font.weight: Font.Medium
                }

                Item { width: parent.width - 260; height: 1 }

                Text {
                    text: Wallpaper.images.length + " imágenes"
                    color: Colors.textSubtle
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                }
            }

            TextEdit {
                id: dirsEdit
                width: parent.width
                height: 50
                text: Settings.wallpaperDirs
                color: Colors.text
                selectionColor: Colors.accent
                selectedTextColor: Colors.bg
                font.family: Colors.fontFamily
                font.pixelSize: Colors.fontSizeXs
                wrapMode: TextEdit.WrapAnywhere
                selectByMouse: true
                clip: true

                onTextChanged: {
                    if (text !== Settings.wallpaperDirs)
                        saveDirs.restart()
                }
            }

            Row {
                width: parent.width
                spacing: 6

                ActionButton {
                    text: "Elegir carpeta"
                    icon: "󰉋"
                    onClicked: folderPicker.running = true
                }

                ActionButton {
                    text: "Recargar"
                    icon: "󰑐"
                    onClicked: Wallpaper.scan()
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 220
                    text: "Una ruta por línea. Se expande ~ y se separan con ;"
                    color: Colors.textSubtle
                    font.family: Colors.fontUi
                    font.pixelSize: 9
                    elide: Text.ElideRight
                }
            }
        }
    }

    Timer {
        id: saveDirs
        interval: 500
        onTriggered: {
            Settings.wallpaperDirs = dirsEdit.text
            Wallpaper.scan()
        }
    }

    Process {
        id: folderPicker
        command: ["zenity", "--file-selection", "--directory",
            "--title=Elige una carpeta de fondos"]
        stdout: StdioCollector {
            onStreamFinished: root.addFolder(text.trim())
        }
    }

    function addFolder(path) {
        if (!path) return
        const current = Settings.wallpaperDirs.split(/[\n;]+/)
            .map(item => item.trim()).filter(item => item.length > 0)
        if (current.indexOf(path) === -1) current.push(path)
        Settings.wallpaperDirs = current.join("\n")
        dirsEdit.text = Settings.wallpaperDirs
        Wallpaper.scan()
    }

    SectionTitle { text: "Color de acento" }

    Row {
        spacing: 8

        Rectangle {
            width:  56
            height: 28
            radius: 14
            color:  Settings.accent === "" ? Colors.accent : Colors.surface
            border.width: 1
            border.color: Settings.accent === "" ? Colors.accent : Colors.border

            Text {
                anchors.centerIn: parent
                text: "Auto"
                color: Settings.accent === "" ? Colors.bg : Colors.textMuted
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                font.weight: Font.Medium
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Settings.accent = ""
            }
        }

        Repeater {
            model: Themes.accentPresets

            delegate: Rectangle {
                required property var modelData

                width:  28
                height: 28
                radius: 14
                color:  modelData.value
                border.width: Settings.accent === modelData.value ? 2 : 0
                border.color: Colors.text

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Settings.accent = modelData.value
                }
            }
        }
    }

    SectionTitle { text: "Tipografía" }

    SettingRow {
        width: root.width
        title: "Fuente de interfaz"
        description: "Fecha, ajustes y textos del launcher."

        Segmented {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            options: [
                { value: "Adwaita Sans", label: "Adwaita" },
                { value: "Noto Sans", label: "Noto" },
                { value: "Inter", label: "Inter" }
            ]
            current: Settings.fontUi
            onSelected: value => Settings.fontUi = value
        }
    }

    SettingRow {
        width: root.width
        title: "Fuente monoespaciada"
        description: "Hora, porcentajes y elementos técnicos."

        Segmented {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            options: [
                { value: "JetBrainsMono Nerd Font", label: "JetBrains" },
                { value: "FiraCode Nerd Font", label: "Fira" },
                { value: "monospace", label: "Mono" }
            ]
            current: Settings.fontFamily
            onSelected: value => Settings.fontFamily = value
        }
    }

    SettingRow {
        width: root.width
        title: "Escala del texto"
        description: "Aumenta o reduce todos los tamaños de fuente."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0.8
            to: 1.4
            step: 0.05
            decimals: 2
            suffix: "×"
            value: Settings.fontScale
            onMoved: value => Settings.fontScale = value
        }
    }

    SettingRow {
        width: root.width
        title: "Idioma"
        description: "Formato de fecha y textos de la interfaz."

        Segmented {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            options: [
                { value: "es_MX", label: "Español" },
                { value: "en_US", label: "English" }
            ]
            current: Settings.locale
            onSelected: value => Settings.locale = value
        }
    }

    SectionTitle { text: "Hora" }

    SettingRow {
        width: root.width
        title: "Formato del reloj"
        description: "Hora de 24 horas o formato de 12 horas con AM/PM."

        Segmented {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            options: [
                { value: "24", label: "24 h" },
                { value: "12", label: "12 h" }
            ]
            current: Settings.clock24h ? "24" : "12"
            onSelected: value => Settings.clock24h = value === "24"
        }
    }

    SectionTitle { text: "Movimiento" }

    SettingRow {
        width: root.width
        title: "Animaciones"
        description: "Apertura de paneles, cambios de tamaño y transiciones de los widgets."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.animationsEnabled
            onToggled: value => Settings.animationsEnabled = value
        }
    }

    SectionTitle { text: "Menús" }

    SettingRow {
        width: root.width
        title: "Opacidad de la isla y paneles"
        description: "Transparencia de la isla central y los paneles junto a la barra."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0.35
            to: 1
            step: 0.05
            decimals: 2
            value: Settings.menuOpacity
            onMoved: value => Settings.menuOpacity = value
        }
    }

    SettingRow {
        width: root.width
        title: "Opacidad de ajustes y launcher"
        description: "Transparencia de las ventanas grandes de personalización."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0.5
            to: 1
            step: 0.05
            decimals: 2
            value: Settings.panelOpacity
            onMoved: value => Settings.panelOpacity = value
        }
    }
}
