import QtQuick
import "../../Config"
import "../../Services" as Svc
import "../controls"

// Notas y tareas, con papelera.
Column {
    id: root

    property bool trashMode: false
    readonly property var entries: root.trashMode
        ? Svc.Notes.trashItems
        : Svc.Notes.items.slice().sort((a, b) => {
            const doneDiff = (a.done ? 1 : 0) - (b.done ? 1 : 0)
            return doneDiff !== 0 ? doneDiff : b.created - a.created
        })

    width: parent ? parent.width : 0
    spacing: 12

    Component.onCompleted: noteInput.focusInput()

    Segmented {
        width: parent.width
        stretch: true
        onCard: false
        options: [
            { value: "tasks", label: "Tareas · " + Svc.Notes.count },
            { value: "trash", label: "Papelera · " + Svc.Notes.trashCount }
        ]
        current: root.trashMode ? "trash" : "tasks"
        onSelected: value => {
            root.trashMode = value === "trash"
            if (!root.trashMode) noteInput.focusInput()
        }
    }

    TextBox {
        id: noteInput
        visible: !root.trashMode
        width: parent.width
        implicitHeight: 44
        icon: "󰐕"
        placeholder: "Nueva nota o tarea…"
        onAccepted: {
            if (text.trim().length > 0) {
                Svc.Notes.add(text.trim())
                text = ""
            }
        }
        onEscaped: Svc.UI.islandBack()
    }

    ListView {
        id: list
        visible: root.entries.length > 0
        width: parent.width
        height: Math.min(300, contentHeight)
        clip: true
        spacing: 3
        boundsBehavior: Flickable.StopAtBounds
        model: root.entries

        delegate: GroupRow {
            id: row
            required property var modelData
            required property int index

            width: list.width
            implicitHeight: 50
            first: index === 0
            last: index === list.count - 1
            interactive: !root.trashMode
            accessibleName: modelData.text
            onClicked: Svc.Notes.toggle(modelData.id)

            Rectangle {
                id: check
                visible: !root.trashMode
                width: visible ? 22 : 0
                height: 22
                anchors.verticalCenter: parent.verticalCenter
                radius: row.modelData.done ? Math.min(Colors.shapeInner + 2, 11)
                    : Colors.pill(height)
                color: row.modelData.done ? Colors.accent : "transparent"
                border.width: row.modelData.done ? 0 : 2
                border.color: row.softInk

                Behavior on radius {
                    NumberAnimation {
                        duration: Colors.animShape
                        easing.type: Easing.OutBack
                        easing.overshoot: Colors.overshoot
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: row.modelData.done === true
                    text: "󰄬"
                    color: Colors.inkOn(Colors.accent)
                    font.family: Colors.iconFont
                    font.pixelSize: 15
                }
            }

            Column {
                anchors.left: check.right
                anchors.leftMargin: root.trashMode ? 0 : 12
                anchors.right: actions.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1

                Text {
                    width: parent.width
                    text: row.modelData.text
                    color: root.trashMode || row.modelData.done ? row.softInk : row.ink
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeSm
                    font.strikeout: !root.trashMode && row.modelData.done === true
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                }

                Text {
                    visible: root.trashMode && row.modelData.deletedAt > 0
                    text: "Eliminada el " + Qt.formatDateTime(
                        new Date(row.modelData.deletedAt * 1000), "d MMM")
                    color: row.softInk
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                }
            }

            Row {
                id: actions
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                ExpressiveButton {
                    visible: root.trashMode
                    implicitHeight: 30
                    onCard: true
                    icon: "󰑨"
                    iconPixelSize: 13
                    accessibleName: "Restaurar"
                    onClicked: Svc.Notes.restore(row.modelData.id)
                }

                ExpressiveButton {
                    implicitHeight: 30
                    onCard: true
                    icon: "󰅖"
                    iconPixelSize: 11
                    accessibleName: root.trashMode ? "Eliminar para siempre" : "Mover a la papelera"
                    onClicked: {
                        if (root.trashMode) Svc.Notes.purge(row.modelData.id)
                        else Svc.Notes.removeItem(row.modelData.id)
                    }
                }
            }
        }
    }

    EmptyState {
        visible: root.entries.length === 0
        icon: root.trashMode ? "󰆴" : "󰄬"
        title: root.trashMode ? "La papelera está vacía" : "Nada pendiente"
        hint: root.trashMode ? "" : "Escribe arriba para añadir una nota."
    }

    Item {
        visible: root.entries.length > 0
        width: parent.width
        height: 36

        Text {
            anchors.verticalCenter: parent.verticalCenter
            leftPadding: 4
            text: root.trashMode ? Svc.Notes.trashCount + " en la papelera"
                : Svc.Notes.pendingCount + (Svc.Notes.pendingCount === 1
                    ? " pendiente" : " pendientes")
            color: Colors.textOnCard
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeXs
        }

        ExpressiveButton {
            anchors.right: parent.right
            visible: root.trashMode || Svc.Notes.hasDone
            icon: "󰆴"
            text: root.trashMode ? "Vaciar papelera" : "Limpiar hechas"
            onClicked: {
                if (root.trashMode) Svc.Notes.emptyTrash()
                else Svc.Notes.clearDone()
            }
        }
    }
}
