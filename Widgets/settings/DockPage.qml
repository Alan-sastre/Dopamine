import QtQuick
import Quickshell
import "../../Config"
import "../../Services" as Svc
import "../controls"

Column {
    id: root

    property bool confirmReset: false
    readonly property var pinned: Svc.Dock.apps.filter(app => app.pinned)
    readonly property var matches: {
        const terms = root.normalize(search.text.trim()).split(/\s+/).filter(Boolean)
        if (terms.length === 0) return []
        return DesktopEntries.applications.values
            .filter(app => !app.noDisplay && !Svc.Dock.pinnedIds.includes(app.id)
                && terms.every(term => root.normalize(app.name + " " + app.genericName).includes(term)))
            .sort((a, b) => a.name.localeCompare(b.name)).slice(0, 5)
    }

    function normalize(text) {
        return String(text || "").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "")
    }

    width: parent ? parent.width : 0
    spacing: 3

    // Fila con el icono y el nombre de una aplicación, y sus botones.
    component AppRow: GroupRow {
        id: row
        property string name: ""
        property string iconSource: ""
        default property alias actions: buttons.data

        implicitHeight: 48

        Image {
            id: picture
            anchors.verticalCenter: parent.verticalCenter
            width: 26
            height: 26
            sourceSize: Qt.size(52, 52)
            source: row.iconSource
            asynchronous: true
        }
        Text {
            anchors.left: picture.right
            anchors.leftMargin: 12
            anchors.right: buttons.left
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            text: row.name
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: row.ink
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeSm
        }
        Row {
            id: buttons
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
        }
    }

    SettingRow {
        title: "Mostrar el dock"
        description: "Aplicaciones fijadas y abiertas, siempre a mano."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.dockEnabled
            onToggled: value => Settings.dockEnabled = value
        }
    }

    SettingRow {
        title: "Posición"
        description: "Borde de la pantalla donde se coloca."

        Segmented {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            options: [
                { value: "left", label: "Izquierda" },
                { value: "bottom", label: "Abajo" },
                { value: "right", label: "Derecha" }
            ]
            current: Settings.dockPosition
            onSelected: value => Settings.dockPosition = value
        }
    }

    SettingRow {
        title: "Cuándo se ve"
        description: "Escondido, aparece al llevar el puntero a su borde."

        Segmented {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            options: [
                { value: "always", label: "Siempre" },
                { value: "hide", label: "Se esconde" }
            ]
            current: Settings.dockAutohide ? "hide" : "always"
            onSelected: value => Settings.dockAutohide = value === "hide"
        }
    }

    SectionTitle { text: "Aplicaciones fijadas" }

    Repeater {
        model: ScriptModel {
            values: root.pinned
            objectProp: "key"
        }

        AppRow {
            required property var modelData
            required property int index

            first: index === 0
            last: index === root.pinned.length - 1
            interactive: false
            name: modelData.name
            iconSource: modelData.icon

            ExpressiveButton {
                implicitHeight: 32
                onCard: true
                enabled: index > 0
                icon: "󰁝"
                accessibleName: "Mover " + modelData.name + " antes"
                onClicked: Svc.Dock.move(modelData.key, -1)
            }
            ExpressiveButton {
                implicitHeight: 32
                onCard: true
                enabled: index < root.pinned.length - 1
                icon: "󰁅"
                accessibleName: "Mover " + modelData.name + " después"
                onClicked: Svc.Dock.move(modelData.key, 1)
            }
            ExpressiveButton {
                implicitHeight: 32
                onCard: true
                text: "Quitar"
                accessibleName: "Quitar " + modelData.name + " del dock"
                onClicked: Svc.Dock.setPinned(modelData.key, false)
            }
        }
    }

    Item { width: 1; height: 5 }

    TextBox {
        id: search
        width: parent.width
        icon: "󰐕"
        placeholder: "Añadir una aplicación: escribe su nombre"
        onAccepted: if (root.matches.length > 0) root.add(root.matches[0].id)
    }

    function add(id) {
        Svc.Dock.setPinned(id, true)
        search.text = ""
    }

    Item { width: 1; height: 5; visible: root.matches.length > 0 }

    Repeater {
        model: root.matches

        AppRow {
            required property var modelData
            required property int index

            first: index === 0
            last: index === root.matches.length - 1
            name: modelData.name
            iconSource: Quickshell.iconPath(modelData.icon, "application-x-executable")
            accessibleName: "Fijar " + modelData.name + " en el dock"
            onClicked: root.add(modelData.id)

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Fijar"
                color: Colors.textOnControl
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
            }
        }
    }

    Text {
        visible: search.text.trim() !== "" && root.matches.length === 0
        leftPadding: 4
        topPadding: 4
        text: "No hay ninguna aplicación con ese nombre que no esté ya fijada."
        color: Colors.textOnCard
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
    }

    SectionTitle { text: "Iconos" }

    SettingRow {
        title: "Tamaño"
        description: "Se encogen solos si no caben en la pantalla."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 24
            to: 96
            step: 2
            current: Settings.dockSize
            suffix: " px"
            onChanged: value => Settings.dockSize = Math.round(value)
        }
    }

    SettingRow {
        title: "Aumento al pasar el ratón"
        description: "Cuánto crece el icono señalado. Con 0 no crece."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0
            to: 100
            step: 5
            current: Settings.dockGrowth
            suffix: " %"
            onChanged: value => Settings.dockGrowth = Math.round(value)
        }
    }

    SettingRow {
        title: "Separación"
        description: "Espacio entre un icono y el siguiente."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0
            to: 24
            step: 1
            current: Settings.dockGap
            suffix: " px"
            onChanged: value => Settings.dockGap = Math.round(value)
        }
    }

    SectionTitle { text: "Fondo" }

    SettingRow {
        title: "Opacidad"
        description: "Con 0 solo se ven los iconos y el borde."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0
            to: 100
            step: 5
            current: Settings.dockOpacity * 100
            suffix: " %"
            onChanged: value => Settings.dockOpacity = Math.round(value) / 100
        }
    }

    SettingRow {
        title: "Borde"
        description: "Línea fina alrededor del dock."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.dockBorder
            onToggled: value => Settings.dockBorder = value
        }
    }

    SettingRow {
        title: "Esquinas"
        description: "Redondeo del fondo. Con 0 quedan rectas."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0
            to: 48
            step: 1
            current: Settings.dockRadius
            suffix: " px"
            onChanged: value => Settings.dockRadius = Math.round(value)
        }
    }

    SettingRow {
        title: "Margen interior"
        description: "Espacio entre los iconos y el borde del dock."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 2
            to: 24
            step: 1
            current: Settings.dockPadding
            suffix: " px"
            onChanged: value => Settings.dockPadding = Math.round(value)
        }
    }

    SettingRow {
        title: "Distancia a la pantalla"
        description: "Espacio entre el dock y el borde de la pantalla."

        Slider {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            from: 0
            to: 40
            step: 1
            current: Settings.dockMargin
            suffix: " px"
            onChanged: value => Settings.dockMargin = Math.round(value)
        }
    }

    SectionTitle { text: "Contenido" }

    SettingRow {
        title: "Aplicaciones abiertas"
        description: "Enseña también las que no están fijadas."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.dockRunning
            onToggled: value => Settings.dockRunning = value
        }
    }

    SettingRow {
        title: "Botón de aplicaciones"
        description: "Abre el lanzador con todas las aplicaciones."

        Segmented {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            options: [
                { value: "start", label: "Al principio" },
                { value: "end", label: "Al final" },
                { value: "hidden", label: "Oculto" }
            ]
            current: Settings.dockLauncher
            onSelected: value => Settings.dockLauncher = value
        }
    }

    SettingRow {
        title: "Separadores"
        description: "Línea entre fijadas, abiertas y el botón."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.dockSeparators
            onToggled: value => Settings.dockSeparators = value
        }
    }

    SettingRow {
        title: "Marca de abierta"
        description: "Puntos: uno por ventana. En uso, se alarga."

        Segmented {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            options: [
                { value: "dots", label: "Puntos" },
                { value: "line", label: "Línea" },
                { value: "none", label: "Ninguna" }
            ]
            current: Settings.dockIndicator
            onSelected: value => Settings.dockIndicator = value
        }
    }

    SettingRow {
        title: "Nombre al pasar el ratón"
        description: "Muestra cómo se llama cada aplicación."

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Settings.dockLabels
            onToggled: value => Settings.dockLabels = value
        }
    }

    SectionTitle { text: "Restablecer" }

    SettingRow {
        title: "Aspecto original"
        description: "Devuelve todo lo anterior a como venía, salvo tus aplicaciones fijadas y si el dock se esconde."

        ExpressiveButton {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: root.confirmReset ? "Confirmar" : "Restablecer"
            icon: "󰑓"
            tone: "danger"
            onClicked: {
                if (root.confirmReset) Settings.resetDockStyle()
                root.confirmReset = !root.confirmReset
            }
        }
    }

    Timer {
        interval: 3000
        running: root.confirmReset
        onTriggered: root.confirmReset = false
    }

    Text {
        width: root.width
        text: "En el propio dock: clic derecho en una aplicación para fijarla, quitarla o cerrarla, y arrastra las fijadas para ordenarlas."
        color: Colors.textOnCard
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
        wrapMode: Text.WordWrap
        lineHeight: 1.3
        leftPadding: 4
        topPadding: 8
    }
}
