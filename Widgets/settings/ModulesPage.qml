import QtQuick
import "."
import "../../Config"
import "../controls"

Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 3

    SectionTitle { text: "Editor de módulos" }

    SettingsNote { text: "Arrastra los módulos a la columna donde quieras verlos, o pulsa uno de «Sin colocar» para añadirlo a la derecha. Los cambios se ven al momento en la barra." }

    ModuleEditor {
        width: root.width
    }

    SectionTitle { text: "Estilo de los widgets" }

    SettingsNote { text: "Elige cómo se dibuja cada widget de la barra. Las miniaturas muestran el resultado antes de aplicarlo." }

    WidgetStylePicker {
        kind: "volume"
        title: "Volumen"
        description: "Completo muestra el slider siempre; Al pasar lo despliega con el cursor; Compacto deja solo el icono y el porcentaje."
    }

    WidgetStylePicker {
        kind: "sound"
        title: "Sonido"
        description: "Un slider clásico o un ecualizador animado que reacciona mientras suena audio."
    }

    WidgetStylePicker {
        kind: "media"
        title: "Música"
        description: "Portada con carátula, solo el título, o una animación de ondas mientras suena."
    }

    WidgetStylePicker {
        kind: "cpu"
        title: "CPU"
        description: "Indicador circular, barras animadas o un pulso de actividad."
    }

    WidgetStylePicker {
        kind: "ram"
        title: "RAM"
        description: "El mismo repertorio visual que la CPU, independiente para cada widget."
    }

    WidgetStylePicker {
        kind: "gpu"
        title: "GPU"
        description: "Los mismos estilos, para el uso de la tarjeta gráfica."
    }

    SectionTitle { text: "Visibilidad" }
    SettingsNote { text: "El ojo de cada chip controla si el módulo se dibuja en la barra. Los módulos ocultos siguen guardando su posición para que puedas recuperarlos con un clic." }

    SectionTitle { text: "Widgets de escritorio" }

    SettingRow {
        title: "Mostrar widgets"
        description: "Coloca el reloj y el estado del sistema directamente sobre el fondo."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.desktopWidgetsEnabled
            onToggled: value => Settings.desktopWidgetsEnabled = value
        }
    }

    SettingRow {
        title: "Reloj grande"
        description: "Hora y fecha completas en una tarjeta."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.desktopClockEnabled
            onToggled: value => Settings.desktopClockEnabled = value
        }
    }

    SettingRow {
        title: "Estado del sistema"
        description: "CPU, RAM y batería en una tarjeta."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.desktopSystemEnabled
            onToggled: value => Settings.desktopSystemEnabled = value
        }
    }

    SettingRow {
        title: "Escala"
        description: "Tamaño de las tarjetas del escritorio."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0.6
            to: 1.6
            step: 0.05
            decimals: 2
            suffix: "×"
            current: Settings.desktopWidgetsScale
            onChanged: value => Settings.desktopWidgetsScale = value
        }
    }

    SettingsNote { text: "Con los widgets activos, arrastra las tarjetas sobre el escritorio para colocarlas donde quieras. Su posición se guarda automáticamente." }

    SettingsNote { text: "Próximamente: widgets adicionales y módulos de terceros se podrán arrastrar desde esta misma bandeja." }
}
