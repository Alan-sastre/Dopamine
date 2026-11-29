import QtQuick
import "../../Config"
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
    property real dragX: 0
    property real dragY: 0
    property string dropSide: ""
    property int dropIndex: -1
    property bool dropIsNew: false

    readonly property int slotChipsTop: 30   // margen 8 + título 16 + gap 6
    readonly property int slotStep: 36       // chip 32 + gap 4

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
            const center = root.slotChipsTop + i * root.slotStep + 16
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
        spacing: 10

        Row {
            width: parent.width
            spacing: 8
            height: 244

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
            height: catalogColumn.implicitHeight + 16
            radius: Colors.radius
            color: Colors.bgAlt
            border.width: 1
            border.color: Colors.border

            Column {
                id: catalogColumn
                anchors {
                    fill: parent
                    margins: 8
                }
                spacing: 6

                Item {
                    width: parent.width
                    height: 16

                    Text {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Sin colocar"
                        color: Colors.text
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeSm
                        font.weight: Font.Medium
                    }

                    Text {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.catalog.length + " disponible" + (root.catalog.length === 1 ? "" : "s")
                        color: Colors.textMuted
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
                            height: 32
                        }
                    }
                }

                Text {
                    visible: root.catalog.length === 0
                    text: "Todos los módulos están colocados en la barra."
                    color: Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                }
            }
        }

        Row {
            width: parent.width
            spacing: 8

            Text {
                width: parent.width - 156
                text: "Arrastra un chip a una columna. Usa las flechas para ordenarlo y el ojo para ocultarlo sin quitarlo."
                color: Colors.textMuted
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                wrapMode: Text.WordWrap
                lineHeight: 1.25
                anchors.verticalCenter: parent.verticalCenter
            }

            ActionButton {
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
        height: 34
        x: root.dragX - width / 2
        y: root.dragY - height / 2
        radius: Colors.radiusSm
        color: Colors.bgFloat
        border.width: 1
        border.color: Colors.accent
        opacity: 0.97

        Row {
            anchors {
                fill: parent
                leftMargin: 9
                rightMargin: 9
            }
            spacing: 7

            Text {
                text: {
                    const info = Modules.info(root.dragId)
                    return info ? info.icon : "󰅖"
                }
                color: Colors.accent
                font.family: Colors.iconFont
                font.pixelSize: 14
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: {
                    const info = Modules.info(root.dragId)
                    return info ? info.label : root.dragId
                }
                color: Colors.text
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

        radius: Colors.radius
        color: root.dropSide === side
            ? Qt.rgba(Colors.accent.r, Colors.accent.g, Colors.accent.b, 0.13)
            : Colors.bgAlt
        border.width: 1
        border.color: root.dropSide === side ? Colors.accent : Colors.border

        Behavior on color { ColorAnimation { duration: Colors.animFast } }
        Behavior on border.color { ColorAnimation { duration: Colors.animFast } }

        Column {
            anchors {
                fill: parent
                margins: 8
            }
            spacing: 6

            Item {
                width: parent.width
                height: 16

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: slot.title
                    color: root.dropSide === side ? Colors.accent : Colors.text
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeSm
                    font.weight: Font.Medium
                }

                Text {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: (slot.model ? slot.model.length : 0) + " mód."
                    color: Colors.textMuted
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                }
            }

            Column {
                width: parent.width
                spacing: 4

                Repeater {
                    model: slot.model

                    delegate: Chip {
                        moduleId: modelData
                        side: slot.side
                        inSlot: true
                        width: parent.width
                        height: 32
                    }
                }

                Text {
                    visible: !slot.model || slot.model.length === 0
                    text: "Suelta aquí"
                    color: Colors.textSubtle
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
            x: 8
            width: slot.width - 16
            height: 2
            radius: 1
            color: Colors.accent
            y: Math.min(root.slotChipsTop + root.dropIndex * root.slotStep - 2,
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
        readonly property bool shown: Settings.moduleVisible(moduleId)

        height: 32
        radius: Colors.radiusSm
        color: shown ? Colors.surface : Qt.rgba(Colors.surface.r, Colors.surface.g, Colors.surface.b, 0.45)
        opacity: shown ? 1 : 0.62
        border.width: 1
        border.color: root.dragging && root.dragId === moduleId
            ? Colors.accent : "transparent"

        Row {
            id: contentRow
            anchors {
                fill: parent
                leftMargin: 7
                rightMargin: 5
            }
            spacing: 5

            Text {
                text: "󰇙"
                color: Colors.textSubtle
                font.family: Colors.iconFont
                font.pixelSize: 13
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: chip.info ? chip.info.icon : "󰅖"
                color: shown ? Colors.accent : Colors.textMuted
                font.family: Colors.iconFont
                font.pixelSize: 13
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: chip.info ? chip.info.label : chip.moduleId
                color: shown ? Colors.text : Colors.textMuted
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                elide: Text.ElideRight
                width: Math.max(18, chip.width - (chip.inSlot ? 92 : 44))
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                visible: chip.inSlot
                text: chip.shown ? "󰈈" : "󰈉"
                color: eyePointer.containsMouse ? Colors.accent : Colors.textMuted
                font.family: Colors.iconFont
                font.pixelSize: 13
                anchors.verticalCenter: parent.verticalCenter

                MouseArea {
                    id: eyePointer
                    anchors.fill: parent
                    anchors.margins: -4
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Settings.setModuleVisible(chip.moduleId, !chip.shown)
                }
            }

            Text {
                visible: chip.inSlot
                text: "󰅖"
                color: closePointer.containsMouse ? Colors.red : Colors.textMuted
                font.family: Colors.iconFont
                font.pixelSize: 12
                anchors.verticalCenter: parent.verticalCenter

                MouseArea {
                    id: closePointer
                    anchors.fill: parent
                    anchors.margins: -4
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Settings.removeModule(chip.moduleId)
                }
            }

            Text {
                visible: !chip.inSlot
                text: "󰐕"
                color: Colors.textMuted
                font.family: Colors.iconFont
                font.pixelSize: 12
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        // Zona de arrastre: todo el chip salvo los botones de ojo y cerrar.
        MouseArea {
            id: dragArea
            anchors {
                left: parent.left
                top: parent.top
                bottom: parent.bottom
                right: parent.right
                rightMargin: chip.inSlot ? 50 : 22
            }
            preventStealing: true
            cursorShape: root.dragging ? Qt.ClosedHandCursor : Qt.OpenHandCursor

            onPressed: mouse => root.startDrag(chip.moduleId, chip, mouse.x, mouse.y)
            onPositionChanged: mouse => root.updateDrag(chip, mouse.x, mouse.y)
            onReleased: mouse => root.finishDrag(chip, mouse.x, mouse.y)
            onCanceled: root.cancelDrag()
        }

        // Flechas para reordenar dentro de la columna.
        Row {
            visible: chip.inSlot
            anchors.right: parent.right
            anchors.rightMargin: 50
            anchors.verticalCenter: parent.verticalCenter
            spacing: 0

            Text {
                text: "󰅁"
                color: leftStep.containsMouse ? Colors.accent : Colors.textSubtle
                font.family: Colors.iconFont
                font.pixelSize: 11

                MouseArea {
                    id: leftStep
                    anchors.fill: parent
                    anchors.margins: -3
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Settings.moveModuleStep(chip.moduleId, -1)
                }
            }

            Text {
                text: "󰅂"
                color: rightStep.containsMouse ? Colors.accent : Colors.textSubtle
                font.family: Colors.iconFont
                font.pixelSize: 11

                MouseArea {
                    id: rightStep
                    anchors.fill: parent
                    anchors.margins: -3
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Settings.moveModuleStep(chip.moduleId, 1)
                }
            }
        }
    }
}
