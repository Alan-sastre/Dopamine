import QtQuick
import "../../Config"
import "../controls"

Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 12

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
}
