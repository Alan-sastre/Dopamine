import QtQuick
import QtQuick.Controls
import "../../Config"
import "../../Services" as Svc
import "../controls"

// Volumen y silencio de cada vídeo o programa que suena.
Column {
    id: root

    // Con menos sonidos no se enseña.
    property int minimum: 1
    readonly property var entries: Svc.Sounds.entries
    readonly property int rowHeight: Math.ceil(Colors.fontSizeXs * 1.5) + 4 + 34

    visible: root.entries.length >= root.minimum
    width: parent ? parent.width : 0
    spacing: 6

    SectionHeader {
        width: parent.width
        title: "Sonidos"
        count: root.entries.length
    }

    ListView {
        id: list
        width: parent.width
        height: Math.min(count, 4) * (root.rowHeight + spacing) - spacing
        spacing: 10
        clip: interactive
        interactive: count > 4
        boundsBehavior: Flickable.StopAtBounds
        model: root.entries
        ScrollBar.vertical: ThinScrollBar { visible: list.interactive }

        delegate: Item {
            id: row
            required property var modelData

            readonly property string title: Svc.Sounds.titleOf(modelData)
            readonly property string app: Svc.Sounds.appOf(modelData)
            readonly property bool muted: modelData.audio?.muted ?? false
            readonly property real volume: modelData.audio?.volume ?? 0

            width: list.width - (list.interactive ? 14 : 0)
            height: root.rowHeight

            Text {
                id: titleText
                x: 4
                width: parent.width - 8 - (appText.visible ? appText.width + 10 : 0)
                text: row.title
                color: Colors.textStrong
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                font.weight: Font.Medium
                textFormat: Text.PlainText
                maximumLineCount: 1
                elide: Text.ElideRight
            }

            Text {
                id: appText
                visible: row.app !== row.title
                anchors.right: parent.right
                anchors.rightMargin: 4
                width: Math.min(implicitWidth, parent.width * 0.35)
                text: row.app
                color: Colors.textOnCard
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                textFormat: Text.PlainText
                maximumLineCount: 1
                elide: Text.ElideRight
            }

            ExpressiveButton {
                id: mute
                anchors.bottom: parent.bottom
                implicitHeight: 34
                checked: row.muted
                icon: row.muted ? "󰝟" : "󰕾"
                accessibleName: (row.muted ? "Activar el sonido de " : "Silenciar ") + row.title
                onClicked: Svc.Sounds.toggleMute(row.modelData)
            }

            ThickSlider {
                anchors.left: mute.right
                anchors.leftMargin: 8
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                implicitHeight: 34
                fill: row.muted ? Colors.textMuted : Colors.accent
                value: row.volume
                valueText: row.muted ? "Silenciado" : Math.round(row.volume * 100) + "%"
                accessibleName: "Volumen de " + row.title
                onMoved: value => Svc.Sounds.setVolume(row.modelData, value)
            }
        }
    }
}
