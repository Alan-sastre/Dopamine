import QtQuick
import Quickshell.Services.SystemTray
import "../../Config"
import "../../Services" as Svc
import "."

// Editor visual de la barra: arrastra módulos entre izquierda, centro y
// derecha, o desde la bandeja de módulos sin colocar. El orden también se
// puede ajustar con las flechas de cada chip.
Item {
    id: root

    width: parent ? parent.width : 0
    implicitHeight: contentColumn.implicitHeight

    property string dragId: ""
    property bool dragging: false
    property point dragStart
    property real dragX: 0
    property real dragY: 0
    property string dropSide: ""
    property int dropIndex: -1
    property bool dropIsNew: false

    readonly property int slotChipsTop: 40   // margen 12 + título 20 + gap 8
    readonly property int slotStep: 39       // chip 36 + gap 3

    // Forzamos la lectura de las tres listas para que el binding se actualice
    // cuando el editor mueve un módulo.
    readonly property var leftModel: {
        Settings.leftModules
        return Settings.modulesFor("left")
    }
    readonly property var centerModel: {
        Settings.centerModules
        return Settings.modulesFor("center")
    }
    readonly property var rightModel: {
        Settings.rightModules
        return Settings.modulesFor("right")
    }
    readonly property var catalog: {
        Settings.leftModules
        Settings.centerModules
        Settings.rightModules
        return Modules.list.filter(m => Settings.moduleSide(m.id) === "")
    }

    // Módulos colocados que la barra no dibuja porque no hay nada que mostrar.
    readonly property string missingNote: {
        const waiting = (id, missing, text) => missing && Settings.moduleSide(id) !== ""
            && Settings.moduleVisible(id) ? "\n" + text : ""
        return waiting("battery", !Svc.SystemInfo.hasBattery,
                "Batería no aparece en la barra porque este equipo no tiene.")
            + waiting("mouse", !Svc.Mouse.present,
                "Batería del ratón aparecerá cuando se conecte el ratón.")
            + waiting("tray", SystemTray.items.values.length === 0,
                "La bandeja del sistema aparecerá cuando alguna aplicación la use.")
    }

    function _point(chip, mx, my) {
        return chip.mapToItem(root, mx, my)
    }

    function _sideAt(point) {
        const slots = [
            { side: "left",   item: leftSlot },
            { side: "center", item: centerSlot },
            { side: "right",  item: rightSlot }
        ]
        for (const slot of slots) {
            const p = slot.item.mapFromItem(root, point.x, point.y)
            if (p.x >= 0 && p.y >= 0
                    && p.x <= slot.item.width && p.y <= slot.item.height)
                return slot.side
        }
        return ""
    }

    function _modelFor(side) {
        return side === "left" ? root.leftModel
            : side === "center" ? root.centerModel
            : side === "right" ? root.rightModel
            : []
    }

    // Índice de inserción según la altura del puntero dentro de la columna.
    function _indexAt(side, point) {
        const slot = side === "left" ? leftSlot
            : side === "center" ? centerSlot : rightSlot
        const p = slot.mapFromItem(root, point.x, point.y)
        const model = _modelFor(side)
        let index = 0
        for (let i = 0; i < model.length; i++) {
            const center = root.slotChipsTop + i * root.slotStep + 18
            if (p.y > center) index = i + 1
        }
        // Al mover dentro de la misma columna, el chip arrastrado sigue en la
        // lista: descontarlo para que el destino coincida con lo que se ve.
        const from = Settings.moduleSide(root.dragId)
        const oldIndex = from !== "" ? _modelFor(from).indexOf(root.dragId) : -1
        if (side === from && oldIndex !== -1 && oldIndex < index) index--
        return Math.max(0, Math.min(index, model.length))
    }

    function _updateDrop(point) {
        const side = _sideAt(point)
        root.dropSide = side
        root.dropIndex = side === "" ? -1 : _indexAt(side, point)
        root.dropIsNew = side !== "" && Settings.moduleSide(root.dragId) !== side
    }

    function startDrag(id, chip, mx, my) {
        const point = _point(chip, mx, my)
        root.dragId = id
        root.dragging = true
        root.dragStart = point
        root.dragX = point.x
        root.dragY = point.y
        _updateDrop(point)
    }

    function updateDrag(chip, mx, my) {
        if (!root.dragging) return
        const point = _point(chip, mx, my)
        root.dragX = point.x
        root.dragY = point.y
        _updateDrop(point)
    }

    function finishDrag(chip, mx, my) {
        if (!root.dragging) return
        const point = _point(chip, mx, my)
        const side = _sideAt(point)
        if (side !== "") {
            const index = _indexAt(side, point)
            Settings.moveModule(root.dragId, side, index)
        } else if (!chip.inSlot && Math.abs(point.x - root.dragStart.x)
                + Math.abs(point.y - root.dragStart.y) < 8) {
            Settings.moveModule(root.dragId, "right")
        }
        cancelDrag()
    }

    function cancelDrag() {
        root.dragging = false
        root.dragId = ""
        root.dropSide = ""
        root.dropIndex = -1
        root.dropIsNew = false
    }

    Column {
        id: contentColumn
        width: root.width
        spacing: 8

        Row {
            width: parent.width
            spacing: 8
            height: root.slotChipsTop + 14 + root.slotStep * Math.max(5,
                root.leftModel.length, root.centerModel.length, root.rightModel.length)

            Slot {
                id: leftSlot
                side: "left"
                title: "Izquierda"
                model: root.leftModel
                width: (parent.width - 16) / 3
                height: parent.height
            }

            Slot {
                id: centerSlot
                side: "center"
                title: "Centro"
                model: root.centerModel
                width: (parent.width - 16) / 3
                height: parent.height
            }

            Slot {
                id: rightSlot
                side: "right"
                title: "Derecha"
                model: root.rightModel
                width: (parent.width - 16) / 3
                height: parent.height
            }
        }

        Rectangle {
            width: parent.width
            height: catalogColumn.implicitHeight + 28
            radius: Colors.shapeCard
            color: Colors.card

            Column {
                id: catalogColumn
                anchors {
                    fill: parent
                    margins: 14
                }
                spacing: 8

                Item {
                    width: parent.width
                    height: 20

                    Text {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Sin colocar"
                        color: Colors.textStrong
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeSm
                        font.weight: Font.Medium
                    }

                    Text {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.catalog.length + " disponible" + (root.catalog.length === 1 ? "" : "s")
                        color: Colors.textOnControl
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                    }
                }

                Flow {
                    width: parent.width
                    spacing: 6

                    Repeater {
                        model: root.catalog
                        delegate: Chip {
                            moduleId: modelData.id
                            side: ""
                            inSlot: false
                            width: 170
                        }
                    }
                }

                Text {
                    visible: root.catalog.length === 0
                    text: "Todos los módulos están colocados en la barra."
                    color: Colors.textOnControl
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                }
            }
        }

        Row {
            width: parent.width
            spacing: 8

            Text {
                width: parent.width - restore.width - 8
                text: "Usa las flechas para ordenar un módulo, el ojo para ocultarlo sin quitarlo y la cruz para devolverlo a «Sin colocar»."
                    + root.missingNote
                color: Colors.textOnControl
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                wrapMode: Text.WordWrap
                lineHeight: 1.25
                anchors.verticalCenter: parent.verticalCenter
            }

            ExpressiveButton {
                id: restore
                text: "Restaurar layout"
                icon: "󰑓"
                onClicked: Settings.resetModuleLayout()
            }
        }
    }

    // Chip flotante que sigue al cursor.
    Rectangle {
        id: ghost
        visible: root.dragging
        z: 100
        width: 180
        height: 38
        x: root.dragX - width / 2
        y: root.dragY - height / 2
        radius: Colors.shapePressed
        color: Colors.accent
        scale: 1.04

        Row {
            anchors {
                fill: parent
                leftMargin: 14
                rightMargin: 9
            }
            spacing: 7

            Text {
                text: {
                    const info = Modules.info(root.dragId)
                    return info ? info.icon : "󰅖"
                }
                color: Colors.inkOn(Colors.accent)
                font.family: Colors.iconFont
                font.pixelSize: 14
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: {
                    const info = Modules.info(root.dragId)
                    return info ? info.label : root.dragId
                }
                color: Colors.inkOn(Colors.accent)
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeSm
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    component Slot: Rectangle {
        id: slot

        property string side: ""
        property string title: ""
        property var model: []

        radius: Colors.shapeCard
        color: root.dropSide === side ? Qt.tint(Colors.card,
            Qt.rgba(Colors.accent.r, Colors.accent.g, Colors.accent.b, 0.16)) : Colors.card

        Behavior on color { ColorAnimation { duration: Colors.animFast } }

        Column {
            anchors {
                fill: parent
                margins: 12
            }
            spacing: 8

            Item {
                width: parent.width
                height: 20

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: slot.title
                    color: root.dropSide === side ? Colors.accent : Colors.textStrong
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeSm
                    font.weight: Font.Medium
                }

                Text {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: (slot.model ? slot.model.length : 0) + " mód."
                    color: Colors.textOnControl
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                }
            }

            Column {
                width: parent.width
                spacing: 3

                Repeater {
                    model: slot.model

                    delegate: Chip {
                        moduleId: modelData
                        side: slot.side
                        inSlot: true
                        width: parent.width
                    }
                }

                Text {
                    visible: !slot.model || slot.model.length === 0
                    text: "Suelta aquí"
                    color: Colors.textOnControl
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    horizontalAlignment: Text.AlignHCenter
                    width: parent.width
                    topPadding: 14
                }
            }
        }

        // Marca de inserción: indica exactamente dónde caerá el módulo.
        Rectangle {
            visible: root.dragging && root.dropSide === slot.side
                && root.dropIndex >= 0
            x: 12
            width: slot.width - 24
            height: 4
            radius: 2
            color: Colors.accent
            y: Math.min(root.slotChipsTop + root.dropIndex * root.slotStep - 3,
                slot.height - 10)
            z: 10
        }
    }

    component Chip: Rectangle {
        id: chip

        property string moduleId: ""
        property string side: ""
        property bool inSlot: true

        readonly property var info: Modules.info(moduleId)
        readonly property bool shown: !inSlot || Settings.moduleVisible(moduleId)

        height: 36
        radius: Colors.pill(height)
        color: Colors.control
        opacity: root.dragging && root.dragId === moduleId ? 0.3 : shown ? 1 : 0.6

        Row {
            id: contentRow
            anchors {
                fill: parent
                leftMargin: 12
                rightMargin: 10
            }
            spacing: 5

            Text {
                text: "󰇙"
                color: Colors.textOnControl
                font.family: Colors.iconFont
                font.pixelSize: 13
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: chip.info ? chip.info.icon : "󰅖"
                color: shown ? Colors.accent : Colors.textOnControl
                font.family: Colors.iconFont
                font.pixelSize: 13
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: chip.info ? chip.info.label : chip.moduleId
                color: shown ? Colors.textStrong : Colors.textOnControl
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                elide: Text.ElideRight
                width: Math.max(18, chip.width - (chip.inSlot ? 136 : 78))
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        // Zona de arrastre: todo el chip salvo los botones de la derecha.
        MouseArea {
            id: dragArea
            anchors {
                left: parent.left
                top: parent.top
                bottom: parent.bottom
                right: parent.right
                rightMargin: chip.inSlot ? 88 : 0
            }
            preventStealing: true
            cursorShape: root.dragging ? Qt.ClosedHandCursor : Qt.OpenHandCursor

            onPressed: mouse => root.startDrag(chip.moduleId, chip, mouse.x, mouse.y)
            onPositionChanged: mouse => root.updateDrag(chip, mouse.x, mouse.y)
            onReleased: mouse => root.finishDrag(chip, mouse.x, mouse.y)
            onCanceled: root.cancelDrag()
        }

        Text {
            visible: !chip.inSlot
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            text: "󰐕"
            color: Colors.textOnControl
            font.family: Colors.iconFont
            font.pixelSize: 12
        }

        Row {
            visible: chip.inSlot
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter

            MiniButton {
                icon: "󰅃"
                label: "Subir"
                onClicked: Settings.moveModuleStep(chip.moduleId, -1)
            }

            MiniButton {
                icon: "󰅀"
                label: "Bajar"
                onClicked: Settings.moveModuleStep(chip.moduleId, 1)
            }

            MiniButton {
                icon: chip.shown ? "󰈈" : "󰈉"
                label: chip.shown ? "Ocultar" : "Mostrar"
                onClicked: Settings.setModuleVisible(chip.moduleId, !chip.shown)
            }

            MiniButton {
                icon: "󰅖"
                label: "Quitar de la barra"
                hoverColor: Colors.red
                onClicked: Settings.removeModule(chip.moduleId)
            }
        }
    }
}
