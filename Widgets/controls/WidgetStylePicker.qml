import QtQuick
import "../../Config"

// Selector ilustrado para el aspecto de un widget de la barra.
// Cada tarjeta dibuja una miniatura del resultado, no solo una etiqueta.
Item {
    id: root

    property string kind: "volume"
    property string title: ""
    property string description: ""

    readonly property var options: kind === "volume"
        ? [
            { value: "full", label: "Completo" },
            { value: "hover", label: "Al pasar" },
            { value: "compact", label: "Compacto" }
        ]
        : kind === "sound"
            ? [
                { value: "slider", label: "Slider" },
                { value: "bars", label: "Ecualizador" }
            ]
            : [
                { value: "default", label: "Predeterminado" },
                { value: "bars", label: "Barras" },
                { value: "pulse", label: "Pulso" }
            ]

    readonly property string current: kind === "volume" ? Settings.volumeMode
        : kind === "sound" ? Settings.soundVisual
        : kind === "cpu" ? Settings.cpuVisual
        : Settings.ramVisual

    width: parent ? parent.width : 0
    implicitHeight: column.implicitHeight

    function apply(value) {
        if (kind === "volume") Settings.volumeMode = value
        else if (kind === "sound") Settings.soundVisual = value
        else if (kind === "cpu") Settings.cpuVisual = value
        else Settings.ramVisual = value
    }

    Column {
        id: column
        width: root.width
        spacing: 10

        Text {
            text: root.title
            color: Colors.text
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeMd
            font.weight: Font.Medium
        }

        Text {
            width: parent.width
            text: root.description
            color: Colors.textMuted
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeSm
            wrapMode: Text.WordWrap
        }

        Row {
            id: tiles
            width: parent.width
            spacing: 10

            Repeater {
                model: root.options

                delegate: Rectangle {
                    required property var modelData

                    readonly property bool selected: root.current === modelData.value

                    width: (tiles.width - tiles.spacing * (root.options.length - 1))
                        / root.options.length
                    height: 92
                    radius: Colors.radiusSm
                    color: selected ? Qt.rgba(Colors.accent.r, Colors.accent.g, Colors.accent.b, 0.13)
                        : tileMouse.containsMouse ? Colors.overlay : Colors.bgAlt
                    border.width: 1
                    border.color: selected ? Colors.accent
                        : Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.6)

                    Behavior on color { ColorAnimation { duration: Colors.animFast } }

                    Item {
                        id: preview
                        anchors {
                            top: parent.top
                            topMargin: 10
                            left: parent.left
                            right: parent.right
                        }
                        height: 48

                        Row {
                            anchors.centerIn: parent
                            spacing: 4
                            visible: root.kind === "volume"

                            Text {
                                text: "󰕾"
                                color: Colors.textMuted
                                font.family: Colors.iconFont
                                font.pixelSize: 12
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text {
                                visible: modelData.value !== "compact"
                                text: "42"
                                color: Colors.text
                                font.family: Colors.fontFamily
                                font.pixelSize: 9
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Rectangle {
                                width: modelData.value === "compact" ? 0
                                    : modelData.value === "hover" ? 26 : 38
                                height: 4
                                radius: 2
                                color: Colors.surface
                                anchors.verticalCenter: parent.verticalCenter

                                Rectangle {
                                    width: parent.width * 0.42
                                    height: 4
                                    radius: 2
                                    color: Colors.accent
                                }
                            }
                        }

                        Row {
                            anchors.centerIn: parent
                            spacing: 4
                            visible: root.kind === "sound" && modelData.value === "slider"

                            Rectangle {
                                width: 42
                                height: 4
                                radius: 2
                                color: Colors.surface

                                Rectangle {
                                    width: 18
                                    height: 4
                                    radius: 2
                                    color: Colors.accent
                                }
                            }

                            Rectangle {
                                width: 7
                                height: 7
                                radius: 3.5
                                color: Colors.accent
                            }
                        }

                        Row {
                            anchors.centerIn: parent
                            spacing: 3
                            visible: root.kind !== "sound" && root.kind !== "volume"
                                && modelData.value === "bars"

                            Repeater {
                                model: 5

                                Rectangle {
                                    required property int index
                                    width: 4
                                    height: 10 + [14, 26, 18, 30, 20][index]
                                    radius: 2
                                    color: Colors.accent
                                    anchors.verticalCenter: parent.verticalCenter
                                    opacity: 0.55 + index * 0.09
                                }
                            }
                        }

                        Item {
                            anchors.centerIn: parent
                            width: 32
                            height: 32
                            visible: root.kind !== "sound" && root.kind !== "volume"
                                && modelData.value === "default"

                            Rectangle {
                                anchors.fill: parent
                                radius: 16
                                color: "transparent"
                                border.width: 2
                                border.color: Colors.accent
                                opacity: 0.8
                            }

                            Text {
                                anchors.centerIn: parent
                                text: root.kind === "cpu" ? "18" : "44"
                                color: Colors.text
                                font.family: Colors.fontFamily
                                font.pixelSize: 9
                            }
                        }

                        Item {
                            anchors.centerIn: parent
                            width: 34
                            height: 34
                            visible: root.kind !== "sound" && root.kind !== "volume"
                                && modelData.value === "pulse"

                            Rectangle {
                                anchors.fill: parent
                                radius: 17
                                color: "transparent"
                                border.width: 1
                                border.color: Colors.accent
                                opacity: 0.45
                            }

                            Rectangle {
                                anchors.centerIn: parent
                                width: 20
                                height: 20
                                radius: 10
                                color: Qt.rgba(Colors.accent.r, Colors.accent.g, Colors.accent.b, 0.2)
                                border.width: 2
                                border.color: Colors.accent
                            }
                        }
                    }

                    Text {
                        anchors {
                            horizontalCenter: parent.horizontalCenter
                            bottom: parent.bottom
                            bottomMargin: 9
                        }
                        text: modelData.label
                        color: selected ? Colors.text : Colors.textMuted
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                        font.weight: selected ? Font.Medium : Font.Normal
                    }

                    MouseArea {
                        id: tileMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.apply(modelData.value)
                    }
                }
            }
        }
    }
}
