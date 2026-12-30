import QtQuick
import "../../Config"
import "../../Services" as Svc
import "../controls"

// Los demás reproductores abiertos, cada uno con su pausa.
Column {
    id: root

    visible: Svc.Media.others.length > 0
    width: parent ? parent.width : 0
    spacing: 3

    SectionHeader {
        width: parent.width
        title: "Otros reproductores"
        count: Svc.Media.others.length
    }

    Repeater {
        model: Svc.Media.others

        delegate: GroupRow {
            id: row
            required property var modelData
            required property int index

            implicitHeight: 52
            interactive: false
            first: index === 0
            last: index === Svc.Media.others.length - 1

            Column {
                anchors.left: parent.left
                anchors.right: toggle.left
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    width: parent.width
                    text: row.modelData.trackTitle || "Sin título"
                    color: row.ink
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    font.weight: Font.Medium
                    textFormat: Text.PlainText
                    maximumLineCount: 1
                    elide: Text.ElideRight
                }

                Text {
                    width: parent.width
                    text: row.modelData.identity || "Reproductor"
                    color: row.softInk
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    textFormat: Text.PlainText
                    maximumLineCount: 1
                    elide: Text.ElideRight
                }
            }

            ExpressiveButton {
                id: toggle
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                implicitHeight: 34
                onCard: true
                enabled: row.modelData.canTogglePlaying
                icon: row.modelData.isPlaying ? "󰏤" : "󰐊"
                accessibleName: (row.modelData.isPlaying ? "Pausar " : "Reproducir ")
                    + (row.modelData.trackTitle || row.modelData.identity)
                onClicked: row.modelData.togglePlaying()
            }
        }
    }
}
