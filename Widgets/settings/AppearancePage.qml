import QtQuick
import Quickshell.Io
import "../../Config"
import "../controls"

Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 3

    SectionTitle { text: "Vista previa" }

    BarPreview { width: root.width }

    SectionTitle { text: "Tema" }

    Grid {
        id: themeGrid
        width: root.width
        columns: 3
        spacing: 8

        Repeater {
            model: Themes.list

            delegate: ThemeCard {
                width: (themeGrid.width - themeGrid.spacing * 2) / 3
                height: 74
                theme: modelData
                selected: Settings.theme === modelData.id
                onClicked: Settings.theme = modelData.id
            }
        }
    }

    SectionTitle { text: "Fondo de pantalla" }

    SettingRow {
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

    SettingRow {
        title: "Paleta detectada"
        description: Wallpaper.ready
            ? Wallpaper.path.split("/").pop() + " · " + Wallpaper.source
            : "Sin wallpaper detectado (awww, swww o hyprpaper)."

        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            Repeater {
                model: Wallpaper.ready
                    ? [Wallpaper.bg, Wallpaper.surface].concat(Wallpaper.hasAccent
                        ? [Wallpaper.accent, Wallpaper.accentAlt] : []) : []

                delegate: Rectangle {
                    required property color modelData
                    anchors.verticalCenter: parent.verticalCenter
                    width: 24
                    height: 24
                    radius: Colors.pill(height)
                    color: modelData
                }
            }

            ExpressiveButton {
                onCard: true
                icon: "󰑐"
                text: "Extraer ahora"
                onClicked: Wallpaper.refresh()
            }
        }
    }

    SettingsCard {
        height: folders.height + 32

        Column {
            id: folders
            x: 18
            y: 16
            width: parent.width - 36
            spacing: 10

            SectionHeader {
                width: parent.width
                title: "Carpetas de fondos"
                count: Wallpaper.images.length

                ExpressiveButton {
                    implicitHeight: 34
                    onCard: true
                    icon: "󰉋"
                    text: "Elegir carpeta"
                    onClicked: folderPicker.running = true
                }

                ExpressiveButton {
                    implicitHeight: 34
                    onCard: true
                    icon: "󰑐"
                    accessibleName: "Recargar fondos"
                    busy: Wallpaper.scanning
                    onClicked: Wallpaper.scan()
                }
            }

            Rectangle {
                width: parent.width
                height: Math.max(64, dirsEdit.implicitHeight + 24)
                radius: Colors.shapeActive
                color: Colors.bgAlt
                border.width: dirsEdit.activeFocus ? 2 : 0
                border.color: Colors.accent

                TextEdit {
                    id: dirsEdit
                    anchors.fill: parent
                    anchors.margins: 12
                    text: Settings.wallpaperDirs
                    color: Colors.textStrong
                    selectionColor: Colors.accent
                    selectedTextColor: Colors.inkOn(Colors.accent)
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
            }

            Text {
                width: parent.width
                text: "Una ruta por línea o separadas con ;. Se admite ~ como carpeta personal."
                color: Colors.textOnCard
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                wrapMode: Text.WordWrap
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

    SettingsCard {
        height: 68

        Row {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            ExpressiveButton {
                onCard: true
                text: "Auto"
                checked: Settings.accent === ""
                onClicked: Settings.accent = ""
            }

            Repeater {
                model: Themes.accentPresets

                delegate: Rectangle {
                    id: swatch
                    required property var modelData
                    readonly property bool active: Settings.accent === modelData.value

                    width: 36
                    height: 36
                    radius: active ? Colors.shapePressed : Colors.pill(height)
                    color: modelData.value
                    scale: swatchMouse.containsMouse && !active ? 1.1 : 1

                    activeFocusOnTab: true
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: "Acento " + (modelData.name ?? modelData.value)
                    Accessible.checked: active
                    Keys.onSpacePressed: Settings.accent = modelData.value
                    Keys.onReturnPressed: Settings.accent = modelData.value

                    Behavior on scale { NumberAnimation { duration: Colors.animFast } }
                    Behavior on radius {
                        NumberAnimation {
                            duration: Colors.animShape
                            easing.type: Easing.OutBack
                            easing.overshoot: Colors.overshoot
                        }
                    }

                    FocusRing { control: swatch }

                    Text {
                        anchors.centerIn: parent
                        visible: swatch.active
                        text: "󰄬"
                        color: Colors.inkOn(swatch.color)
                        font.family: Colors.iconFont
                        font.pixelSize: 17
                    }

                    MouseArea {
                        id: swatchMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Settings.accent = swatch.modelData.value
                    }
                }
            }
        }
    }

    SectionTitle { text: "Tipografía" }

    SettingRow {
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
            current: Settings.fontScale
            onChanged: value => Settings.fontScale = value
        }
    }

    SettingRow {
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
        title: "Opacidad de la isla y paneles"
        description: "Transparencia de la isla central y los paneles junto a la barra."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0.35
            to: 1
            step: 0.05
            decimals: 2
            current: Settings.menuOpacity
            onChanged: value => Settings.menuOpacity = value
        }
    }

    SettingRow {
        title: "Opacidad de ajustes y launcher"
        description: "Transparencia de las ventanas grandes de personalización."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0.5
            to: 1
            step: 0.05
            decimals: 2
            current: Settings.panelOpacity
            onChanged: value => Settings.panelOpacity = value
        }
    }
}
