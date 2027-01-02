import QtQuick
import Quickshell.Widgets
import "../../Config"
import "../controls"

// Galería de fondos de pantalla.
Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 12

    // Los fondos que se añaden a la carpeta aparecen solos.
    Timer {
        interval: 3000
        repeat: true
        triggeredOnStart: true
        running: root.visible
        onTriggered: Wallpaper.scan(true)
    }

    SectionHeader {
        width: parent.width
        title: "Elige un fondo"
        count: Wallpaper.images.length

        ExpressiveButton {
            implicitHeight: 32
            icon: "󰑐"
            text: "Recargar"
            busy: Wallpaper.scanning
            onClicked: Wallpaper.scan()
        }
    }

    EmptyState {
        visible: Wallpaper.images.length === 0 && !Wallpaper.scanning
        icon: "󰸉"
        title: "No hay fondos"
        hint: "Añade una carpeta en Ajustes › Apariencia."
    }

    GridView {
        id: grid
        visible: count > 0
        width: parent.width + 8
        height: Math.min(cellHeight * 3.5, contentHeight)
        cellWidth: Math.floor(width / 3)
        cellHeight: 112
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: Wallpaper.images

        delegate: Item {
            id: tile
            required property string modelData
            readonly property string still: Wallpaper.stills[modelData] || ""
            readonly property bool isVideo: still !== modelData
            readonly property bool current: Wallpaper.path === still
            readonly property bool applying: Wallpaper.pendingPath === modelData
                && Wallpaper.applying

            width: grid.cellWidth
            height: grid.cellHeight

            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: "Usar " + modelData.split("/").pop()
            Keys.onSpacePressed: Wallpaper.apply(modelData)
            Keys.onReturnPressed: Wallpaper.apply(modelData)

            ClippingRectangle {
                id: frame
                width: parent.width - 8
                height: parent.height - 8
                radius: tile.current ? Colors.shapeActive : Colors.shapeCard
                color: Colors.card

                Behavior on radius {
                    NumberAnimation {
                        duration: Colors.animShape
                        easing.type: Easing.OutBack
                        easing.overshoot: Colors.overshoot
                    }
                }

                Image {
                    anchors.fill: parent
                    source: tile.still
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: false
                    sourceSize.width: 340
                    sourceSize.height: 200
                    scale: pointer.containsMouse ? 1.05 : 1

                    Behavior on scale {
                        NumberAnimation { duration: Colors.animNormal; easing.type: Easing.OutCubic }
                    }
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 26
                    color: Colors.bgAlt
                    opacity: pointer.containsMouse || tile.activeFocus || tile.applying ? 0.92 : 0

                    Behavior on opacity { NumberAnimation { duration: Colors.animFast } }

                    Text {
                        anchors.centerIn: parent
                        width: parent.width - 20
                        horizontalAlignment: Text.AlignHCenter
                        text: tile.applying ? "Aplicando…" : tile.modelData.split("/").pop()
                        color: Colors.readable(Colors.text, Colors.bgAlt)
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                        elide: Text.ElideMiddle
                    }
                }
            }

            Rectangle {
                visible: tile.isVideo
                x: 8
                y: 8
                width: 26
                height: 26
                radius: Colors.pill(height)
                color: Colors.bgAlt

                Text {
                    anchors.centerIn: parent
                    text: "󰕧"
                    color: Colors.readable(Colors.text, Colors.bgAlt)
                    font.family: Colors.iconFont
                    font.pixelSize: 15
                }
            }

            Rectangle {
                visible: tile.current
                x: frame.width - width - 8
                y: 8
                width: 26
                height: 26
                radius: Colors.pill(height)
                color: Colors.accent

                Text {
                    anchors.centerIn: parent
                    text: "󰄬"
                    color: Colors.inkOn(Colors.accent)
                    font.family: Colors.iconFont
                    font.pixelSize: 15
                }
            }

            MouseArea {
                id: pointer
                width: frame.width
                height: frame.height
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Wallpaper.apply(tile.modelData)
            }
        }
    }
}
