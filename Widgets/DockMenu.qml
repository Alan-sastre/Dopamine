import QtQuick
import "../Config"
import "../Services" as Svc
import "controls"

// Menú de una aplicación del dock.
Rectangle {
    id: root

    property var app: null
    signal closed()

    readonly property int windowCount: root.app?.windows.length ?? 0
    readonly property var entries: {
        if (!root.app) return []
        const list = []
        if (root.app.entry) {
            list.push({ id: "open", icon: "󰏌", label: root.windowCount > 0 ? "Nueva ventana" : "Abrir" })
            list.push(root.app.pinned
                ? { id: "unpin", icon: "󰐄", label: "Quitar del dock" }
                : { id: "pin", icon: "󰐃", label: "Fijar en el dock" })
        }
        if (root.windowCount > 0)
            list.push({ id: "close", icon: "󰅖", label: root.windowCount === 1 ? "Cerrar"
                : "Cerrar las " + root.windowCount + " ventanas" })
        return list
    }

    function run(id) {
        const key = root.app.key
        root.closed()
        if (id === "open") Svc.Dock.launch(key)
        else if (id === "close") Svc.Dock.closeAll(key)
        else Svc.Dock.setPinned(key, id === "pin")
    }

    width: 210
    height: rows.implicitHeight + 16
    radius: Colors.shapeCard
    color: Colors.sheet
    border.width: 1
    border.color: Colors.border

    onVisibleChanged: if (visible) root.forceActiveFocus()
    Keys.onEscapePressed: root.closed()

    MouseArea { anchors.fill: parent }

    Column {
        id: rows
        x: 8
        y: 8
        width: parent.width - 16
        spacing: 3

        Text {
            width: parent.width
            leftPadding: 6
            bottomPadding: 5
            text: root.app?.name ?? ""
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Colors.textOnCard
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeXs
            font.weight: Font.DemiBold
        }

        Repeater {
            model: root.entries

            GroupRow {
                id: row
                required property var modelData
                required property int index

                implicitHeight: 36
                first: index === 0
                last: index === root.entries.length - 1
                accessibleName: modelData.label
                onClicked: root.run(modelData.id)

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 10

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.icon
                        color: row.ink
                        font.family: Colors.iconFont
                        font.pixelSize: 14
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.label
                        color: row.ink
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeSm
                    }
                }
            }
        }
    }
}
