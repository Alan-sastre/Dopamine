import QtQuick
import "../../Config"
import "../../Services" as Svc
import "../controls"

// Historial del portapapeles.
Column {
    id: root

    readonly property var entries: Svc.Clipboard.items.slice(0, 6)
    // Con alguna miniatura, todos los iconos ocupan su ancho y los textos
    // quedan alineados.
    readonly property bool pictured: entries.some(item => Svc.Clipboard.isImage(item))
    property string copiedId: ""

    function copy(item) {
        Svc.Clipboard.copy(item.id)
        Svc.Toast.success(Svc.Clipboard.isImage(item) ? "Imagen copiada al portapapeles"
            : "Elemento copiado al portapapeles")
        root.copiedId = item.id
        copiedTimer.restart()
    }

    width: parent ? parent.width : 0
    spacing: 12

    Timer {
        id: copiedTimer
        interval: 1400
        onTriggered: root.copiedId = ""
    }

    EmptyState {
        visible: Svc.Clipboard.count === 0
        icon: "󰅍"
        title: "Nada copiado todavía"
        hint: "Lo que copies aparecerá aquí."
    }

    Column {
        visible: Svc.Clipboard.count > 0
        width: parent.width
        spacing: 3

        Repeater {
            model: root.entries

            delegate: GroupRow {
                id: row
                required property var modelData
                required property int index
                readonly property bool copied: root.copiedId === modelData.id
                readonly property bool image: Svc.Clipboard.isImage(modelData)

                implicitHeight: image ? 60 : 54
                first: index === 0
                last: index === root.entries.length - 1
                selected: copied
                accessibleName: "Copiar " + modelData.preview
                onClicked: root.copy(modelData)

                Thumbnail {
                    id: thumbnail
                    visible: row.image
                    anchors.verticalCenter: parent.verticalCenter
                    source: Svc.Clipboard.imageOf(row.modelData)
                }

                Text {
                    id: glyph
                    visible: !row.image
                    width: root.pictured ? thumbnail.width : 20
                    horizontalAlignment: Text.AlignHCenter
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.copied ? "󰄬" : "󰅍"
                    color: row.softInk
                    font.family: Colors.iconFont
                    font.pixelSize: 16
                }

                Column {
                    anchors.left: glyph.right
                    anchors.leftMargin: 12
                    anchors.right: remove.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1

                    Text {
                        width: parent.width
                        text: row.modelData.preview
                        color: row.ink
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeSm
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }

                    Text {
                        width: parent.width
                        text: row.copied ? (row.image ? "Copiada" : "Copiado")
                            : [Svc.Clipboard.ago(row.modelData.time),
                                Svc.Clipboard.detailOf(row.modelData)].filter(Boolean).join(" · ")
                        elide: Text.ElideRight
                        color: row.softInk
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                    }
                }

                ExpressiveButton {
                    id: remove
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    implicitHeight: 30
                    onCard: true
                    icon: "󰅖"
                    iconPixelSize: 11
                    accessibleName: "Eliminar del historial"
                    onClicked: {
                        Svc.Clipboard.removeItem(row.modelData.id)
                        Svc.Toast.info("Elemento eliminado del portapapeles")
                    }
                }
            }
        }
    }

    Item {
        visible: Svc.Clipboard.count > 0
        width: parent.width
        height: clear.height

        Text {
            anchors.verticalCenter: parent.verticalCenter
            leftPadding: 4
            text: Svc.Clipboard.count + (Svc.Clipboard.count === 1 ? " elemento" : " elementos")
            color: Colors.textOnCard
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeXs
        }

        ExpressiveButton {
            id: clear
            anchors.right: parent.right
            icon: "󰆴"
            text: "Vaciar historial"
            onClicked: {
                Svc.Clipboard.clear()
                Svc.Toast.info("Historial del portapapeles vaciado")
            }
        }
    }
}
