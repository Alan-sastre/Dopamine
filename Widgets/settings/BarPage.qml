import QtQuick
import "../../Config"
import "../controls"

Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 12

    SectionTitle { text: "Diseño" }

    SettingRow {
        width: root.width
        title: "Estilo de la barra"
        description: "Integrada a los bordes o flotante con esquinas redondeadas."

        Segmented {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            options: [
                { value: "integrated", label: "Integrada" },
                { value: "floating", label: "Flotante" }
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

    SettingRow {
        width: root.width
        title: "Margen flotante"
        description: "Separación con los bordes cuando el estilo es flotante."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0
            to: 24
            step: 1
            value: Settings.barMargin
            suffix: " px"
            onMoved: value => Settings.barMargin = Math.round(value)
        }
    }

    SettingRow {
        width: root.width
        title: "Radio de las esquinas"
        description: "Redondeo de barras, menús y tarjetas."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0
            to: 20
            step: 1
            value: Settings.radius
            suffix: " px"
            onMoved: value => Settings.radius = Math.round(value)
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
