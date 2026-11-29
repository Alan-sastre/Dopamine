import QtQuick
import "../../Config"
import "../controls"

Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 18

    SectionTitle { text: "Vista previa" }

    BarPreview { width: root.width }

    SectionTitle { text: "Diseño" }

    SettingRow {
        width: root.width
        title: "Estilo de la barra"
        description: "Integrada a los bordes, flotante o cápsula."

        Segmented {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            options: [
                { value: "integrated", label: "Integrada" },
                { value: "floating", label: "Flotante" },
                { value: "capsule", label: "Cápsula" }
            ]
            current: Settings.barStyle
            onSelected: value => Settings.barStyle = value
        }
    }

    SettingRow {
        width: root.width
        title: "Posición"
        description: "Arriba o abajo de la pantalla."

        Segmented {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            options: [
                { value: "top", label: "Arriba" },
                { value: "bottom", label: "Abajo" }
            ]
            current: Settings.barPosition
            onSelected: value => Settings.barPosition = value
        }
    }

    SettingRow {
        width: root.width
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
        width: root.width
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
        width: root.width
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
        width: root.width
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
        width: root.width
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

    Text {
        width: root.width
        text: "Un punto de partida; después puedes mover cada módulo a tu gusto."
        color: Colors.textMuted
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
        wrapMode: Text.WordWrap
    }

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

            ActionButton {
                required property var modelData
                text: modelData.label
                onClicked: Settings.applyPreset(modelData.id)
            }
        }
    }

    SectionTitle { text: "Dimensiones" }

    SettingRow {
        width: root.width
        title: "Altura"
        description: "Altura del contenido de la barra."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 28
            to: 56
            step: 1
            value: Settings.barHeight
            suffix: " px"
            onMoved: value => Settings.barHeight = Math.round(value)
        }
    }

    SettingRow {
        width: root.width
        title: "Opacidad"
        description: "Transparencia del fondo de la barra."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0.2
            to: 1
            step: 0.05
            decimals: 2
            value: Settings.barOpacity
            onMoved: value => Settings.barOpacity = value
        }
    }

    SectionTitle { text: "Márgenes y borde" }

    SettingRow {
        width: root.width
        title: "Margen exterior horizontal"
        description: "Separación lateral entre la barra y la pantalla."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0
            to: 40
            step: 1
            value: Settings.effectiveBarMarginX
            suffix: " px"
            onMoved: value => Settings.barMarginX = Math.round(value)
        }
    }

    SettingRow {
        width: root.width
        title: "Margen exterior vertical"
        description: "Separación superior o inferior de la barra."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0
            to: 40
            step: 1
            value: Settings.effectiveBarMarginY
            suffix: " px"
            onMoved: value => Settings.barMarginY = Math.round(value)
        }
    }

    SettingRow {
        width: root.width
        title: "Padding interior"
        description: "Espacio entre los módulos y el borde de la barra."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0
            to: 32
            step: 1
            value: Settings.barPadding
            suffix: " px"
            onMoved: value => Settings.barPadding = Math.round(value)
        }
    }

    SettingRow {
        width: root.width
        title: "Grosor del borde"
        description: "Borde de la barra flotante o línea interior de la integrada."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0
            to: 4
            step: 1
            value: Settings.barBorderWidth
            suffix: " px"
            onMoved: value => Settings.barBorderWidth = Math.round(value)
        }
    }

    SettingRow {
        width: root.width
        title: "Radio de la barra"
        description: "Redondeo de la superficie de la barra."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0
            to: 28
            step: 1
            value: Settings.barRadius
            suffix: " px"
            onMoved: value => Settings.barRadius = Math.round(value)
        }
    }

    SettingRow {
        width: root.width
        title: "Radio de tarjetas y paneles"
        description: "Redondeo de ajustes, launcher y menús."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0
            to: 28
            step: 1
            value: Settings.radius
            suffix: " px"
            onMoved: value => Settings.radius = Math.round(value)
        }
    }

    SettingRow {
        width: root.width
        title: "Estilo de workspaces"
        description: "Números, puntos, barras o anillos."

        Segmented {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            options: [
                { value: "numbers", label: "Números" },
                { value: "dots", label: "Puntos" },
                { value: "bars", label: "Barras" },
                { value: "rings", label: "Anillos" }
            ]
            current: Settings.workspaceStyle
            onSelected: value => Settings.workspaceStyle = value
        }
    }

    SettingRow {
        width: root.width
        title: "Forma de los indicadores"
        description: "Icono simple o anillo de progreso."

        Segmented {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            options: [
                { value: "icon", label: "Icono" },
                { value: "ring", label: "Anillo" }
            ]
            current: Settings.chipStyle
            onSelected: value => Settings.chipStyle = value
        }
    }

    SettingRow {
        width: root.width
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
        width: root.width
        title: "Cantidad de workspaces"
        description: "Número mínimo de workspaces visibles."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 3
            to: 10
            step: 1
            value: Settings.workspaceCount
            onMoved: value => Settings.workspaceCount = Math.round(value)
        }
    }

    SettingRow {
        width: root.width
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
        width: root.width
        title: "Radio de las esquinas"
        description: "Tamaño del recorte en las esquinas de la pantalla."
        visible: Settings.screenCorners

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 4
            to: 40
            step: 1
            value: Settings.screenCornerRadius
            suffix: " px"
            onMoved: value => Settings.screenCornerRadius = Math.round(value)
        }
    }

    SettingRow {
        width: root.width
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
        width: root.width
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
