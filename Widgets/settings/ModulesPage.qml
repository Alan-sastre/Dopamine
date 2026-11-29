import QtQuick
import "."
import "../../Config"
import "../controls"

Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 22

    SectionTitle { text: "Editor de módulos" }

    Text {
        width: root.width
        text: "Arrastra los módulos a la columna donde quieras verlos. Puedes ocultar uno sin quitarlo de la barra, o devolverlo a la bandeja inferior para colocarlo después."
        color: Colors.textMuted
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeSm
        wrapMode: Text.WordWrap
        lineHeight: 1.25
    }

    ModuleEditor {
        width: root.width
    }

    SectionTitle { text: "Estilo de los widgets" }

    Text {
        width: root.width
        text: "Elige cómo se dibuja cada widget de la barra. Las miniaturas muestran el resultado antes de aplicarlo."
        color: Colors.textMuted
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeSm
        wrapMode: Text.WordWrap
        lineHeight: 1.25
    }

    WidgetStylePicker {
        width: root.width
        kind: "volume"
        title: "Volumen"
        description: "Completo muestra el slider siempre; Al pasar lo despliega con el cursor; Compacto deja solo el icono y el porcentaje."
    }

    WidgetStylePicker {
        width: root.width
        kind: "sound"
        title: "Sonido"
        description: "Un slider clásico o un ecualizador animado que reacciona mientras suena audio."
    }

    WidgetStylePicker {
        width: root.width
        kind: "media"
        title: "Música"
        description: "Portada con carátula, solo el título, o una animación de ondas mientras suena."
    }

    WidgetStylePicker {
        width: root.width
        kind: "cpu"
        title: "CPU"
        description: "Indicador circular, barras animadas o un pulso de actividad."
    }

    WidgetStylePicker {
        width: root.width
        kind: "ram"
        title: "RAM"
        description: "El mismo repertorio visual que la CPU, independiente para cada widget."
    }

    SectionTitle { text: "Visibilidad" }
    Text {
        width: root.width
        text: "El ojo de cada chip controla si el módulo se dibuja en la barra. Los módulos ocultos siguen guardando su posición para que puedas recuperarlos con un clic."
        color: Colors.textMuted
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeSm
        wrapMode: Text.WordWrap
        lineHeight: 1.25
    }

    SectionTitle { text: "Widgets de escritorio" }

    SettingRow {
        width: root.width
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
        width: root.width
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
        width: root.width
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
        width: root.width
        title: "Escala"
        description: "Tamaño de las tarjetas del escritorio."

        Slider {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: 260
            from: 0.6
            to: 1.6
            step: 0.05
            decimals: 1
            suffix: "×"
            value: Settings.desktopWidgetsScale
            onMoved: value => Settings.desktopWidgetsScale = value
        }
    }

    Text {
        width: root.width
        text: "Con los widgets activos, arrastra las tarjetas sobre el escritorio para colocarlas donde quieras. Su posición se guarda automáticamente."
        color: Colors.textSubtle
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
        wrapMode: Text.WordWrap
        lineHeight: 1.25
        topPadding: 4
    }

    Text {
        width: root.width
        text: "Próximamente: widgets adicionales y módulos de terceros se podrán arrastrar desde esta misma bandeja."
        color: Colors.textSubtle
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
        wrapMode: Text.WordWrap
        lineHeight: 1.25
        topPadding: 4
    }
}
