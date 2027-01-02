import QtQuick
import "../../Config"
import "../controls"

Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 3

    SectionTitle { text: "Vista previa" }

    BarPreview { width: root.width }

    SectionTitle { text: "Colores" }

    ColorRow {
        title: "Fondo de la barra"
        description: "Si la barra es transparente, al elegir un color se vuelve visible."
        value: Settings.barColor
        automatic: Colors.bg
        onPicked: value => {
            Settings.barColor = value
            if (value !== "" && Settings.barOpacity === 0) Settings.barOpacity = 1
        }
    }

    ColorRow {
        title: "Fondo de los widgets"
        description: "También el de la isla. Si son transparentes, se vuelven visibles."
        value: Settings.chipColor
        automatic: Colors.card
        onPicked: value => {
            Settings.chipColor = value
            if (value !== "" && Settings.chipOpacity === 0) Settings.chipOpacity = 1
        }
    }

    ColorRow {
        title: "Texto e iconos"
        description: "En automático se adapta al fondo para que se lea."
        value: Settings.barInk
        automatic: Colors.barInk
        onPicked: value => Settings.barInk = value
    }

    ColorRow {
        title: "Color destacado"
        description: "Escritorio activo, indicadores y panel abierto."
        value: Settings.barAccent
        automatic: Colors.accent
        onPicked: value => Settings.barAccent = value
    }

    ColorRow {
        title: "Escritorios ocupados"
        description: "El punto de los escritorios que tienen ventanas."
        value: Settings.barDots
        automatic: Colors.barDots
        onPicked: value => Settings.barDots = value
    }

    ColorRow {
        title: "Animación de la música"
        description: "Las ondas que se mueven mientras suena una canción."
        value: Settings.barWave
        automatic: Colors.barWave
        onPicked: value => Settings.barWave = value
    }

    SectionTitle { text: "Diseño" }

    WidgetStylePicker {
        kind: "barStyle"
        title: "Estilo de la barra"
        description: "Integrada a los bordes, flotante o cápsula. La miniatura muestra la forma real."
    }

    WidgetStylePicker {
        kind: "position"
        title: "Posición"
        description: "Arriba o abajo de la pantalla."
    }

    SettingRow {
        title: "Superficie"
        description: "Fondo completo o módulos directamente sobre el wallpaper."

        Segmented {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            options: [
                { value: "full", label: "Completa" },
                { value: "bare", label: "Desnuda" }
            ]
            current: Settings.barSides
            onSelected: value => Settings.barSides = value
        }
    }

    SettingRow {
        title: "Autoocultar"
        description: "La barra se esconde y aparece al acercar el puntero."
        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.barAutohide
            onToggled: value => Settings.barAutohide = value
        }
    }

    SettingRow {
        title: "Reservar espacio"
        description: "Las ventanas empiezan debajo de la barra. Desactívalo para superponerla."
        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.barReserveSpace
            onToggled: value => Settings.barReserveSpace = value
        }
    }

    SettingRow {
        title: "Sombra"
        description: "Sombra suave bajo la barra flotante."
        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.barShadow
            onToggled: value => Settings.barShadow = value
        }
    }

    SectionTitle { text: "Interacción" }

    SettingRow {
        title: "Paneles junto a la barra"
        description: "Reproductor, volumen, notificaciones y batería se abren como un panel pegado a su icono en vez de la isla central."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.barPopovers
            onToggled: value => Settings.barPopovers = value
        }
    }

    SectionTitle { text: "Layouts rápidos" }

    SettingsNote { text: "Un punto de partida; después puedes mover cada módulo a tu gusto." }

    Row {
        width: root.width
        spacing: 6

        Repeater {
            model: [
                { id: "island",  label: "Isla" },
                { id: "grouped", label: "Agrupada" },
                { id: "spread",  label: "Extendida" },
                { id: "minimal", label: "Minimal" },
                { id: "bezel",   label: "Bisel" }
            ]

            ExpressiveButton {
                required property var modelData
                text: modelData.label
                onClicked: Settings.applyPreset(modelData.id)
            }
        }
    }

    SectionTitle { text: "Dimensiones" }

    SettingRow {
        title: "Altura"
        description: "Altura del contenido de la barra."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 28
            to: 56
            step: 1
            current: Settings.barHeight
            suffix: " px"
            onChanged: value => Settings.barHeight = Math.round(value)
        }
    }

    SettingRow {
        title: "Opacidad de la barra"
        description: "Fondo de la barra. A 0 desaparece, también su sombra."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0
            to: 1
            step: 0.05
            decimals: 2
            current: Settings.barOpacity
            onChanged: value => Settings.barOpacity = value
        }
    }

    SettingRow {
        title: "Opacidad de los widgets"
        description: "Fondo de cada widget y de la isla. A 0 quedan solo los iconos y el texto."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0
            to: 1
            step: 0.05
            decimals: 2
            current: Settings.chipOpacity
            onChanged: value => Settings.chipOpacity = value
        }
    }

    SectionTitle { text: "Márgenes y borde" }

    SettingRow {
        title: "Margen exterior horizontal"
        description: "Separación lateral entre la barra y la pantalla."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0
            to: 40
            step: 1
            current: Settings.effectiveBarMarginX
            suffix: " px"
            onChanged: value => Settings.barMarginX = Math.round(value)
        }
    }

    SettingRow {
        title: "Margen exterior vertical"
        description: "Separación superior o inferior de la barra."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0
            to: 40
            step: 1
            current: Settings.effectiveBarMarginY
            suffix: " px"
            onChanged: value => Settings.barMarginY = Math.round(value)
        }
    }

    SettingRow {
        title: "Padding interior"
        description: "Espacio entre los módulos y el borde de la barra."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0
            to: 32
            step: 1
            current: Settings.barPadding
            suffix: " px"
            onChanged: value => Settings.barPadding = Math.round(value)
        }
    }

    SettingRow {
        title: "Grosor del borde"
        description: "Borde de la barra flotante o línea interior de la integrada."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0
            to: 4
            step: 1
            current: Settings.barBorderWidth
            suffix: " px"
            onChanged: value => Settings.barBorderWidth = Math.round(value)
        }
    }

    SettingRow {
        title: "Radio de la barra"
        description: "Redondeo de la superficie de la barra."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0
            to: 28
            step: 1
            current: Settings.barRadius
            suffix: " px"
            onChanged: value => Settings.barRadius = Math.round(value)
        }
    }

    SettingRow {
        title: "Radio de tarjetas y paneles"
        description: "Redondeo de ajustes, launcher y menús."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0
            to: 28
            step: 1
            current: Settings.radius
            suffix: " px"
            onChanged: value => Settings.radius = Math.round(value)
        }
    }

    WidgetStylePicker {
        kind: "workspace"
        title: "Estilo de workspaces"
        description: "Números, puntos, barras o anillos."
    }

    WidgetStylePicker {
        kind: "chip"
        title: "Forma de los indicadores"
        description: "Icono simple o anillo de progreso."
    }

    SettingRow {
        title: "Cifras de los indicadores"
        description: "Siempre visibles, solo al pasar el puntero o nunca."

        Segmented {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            options: [
                { value: "always", label: "Siempre" },
                { value: "hover", label: "Hover" },
                { value: "never", label: "Nunca" }
            ]
            current: Settings.chipFigure
            onSelected: value => Settings.chipFigure = value
        }
    }

    SettingRow {
        title: "Cantidad de workspaces"
        description: "Número mínimo de workspaces visibles."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 3
            to: 10
            step: 1
            current: Settings.workspaceCount
            onChanged: value => Settings.workspaceCount = Math.round(value)
        }
    }

    SettingRow {
        title: "Esquinas de pantalla"
        description: "Redondea las cuatro esquinas del monitor."
        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.screenCorners
            onToggled: value => Settings.screenCorners = value
        }
    }

    SettingRow {
        title: "Radio de las esquinas"
        description: "Tamaño del recorte en las esquinas de la pantalla."
        visible: Settings.screenCorners

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 4
            to: 40
            step: 1
            current: Settings.screenCornerRadius
            suffix: " px"
            onChanged: value => Settings.screenCornerRadius = Math.round(value)
        }
    }

    SettingRow {
        title: "Isla central"
        description: "El reloj central se convierte en una cápsula interactiva."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.islandEnabled
            onToggled: value => Settings.islandEnabled = value
        }
    }

    SettingRow {
        title: "Separadores"
        description: "Líneas sutiles entre los grupos de la barra."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.showSeparators
            onToggled: value => Settings.showSeparators = value
        }
    }
}
