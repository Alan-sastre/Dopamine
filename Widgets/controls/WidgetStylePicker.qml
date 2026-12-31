import QtQuick
import "../../Config"

// Selector ilustrado para el aspecto de un widget de la barra.
// Cada tarjeta dibuja una miniatura del resultado, no solo una etiqueta.
SettingsCard {
    id: root

    property string kind: "volume"
    property string title: ""
    property string description: ""

    readonly property var options: kind === "barStyle"
        ? [
            { value: "integrated", label: "Integrada" },
            { value: "floating", label: "Flotante" },
            { value: "capsule", label: "Cápsula" }
        ]
        : kind === "position"
            ? [
                { value: "top", label: "Arriba" },
                { value: "bottom", label: "Abajo" }
            ]
        : kind === "workspace"
            ? [
                { value: "numbers", label: "Números" },
                { value: "dots", label: "Puntos" },
                { value: "bars", label: "Barras" },
                { value: "rings", label: "Anillos" }
            ]
        : kind === "chip"
            ? [
                { value: "icon", label: "Icono" },
                { value: "ring", label: "Anillo" }
            ]
        : kind === "volume"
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
            : kind === "media"
                ? [
                    { value: "cover", label: "Portada" },
                    { value: "title", label: "Solo título" },
                    { value: "wave", label: "Ondas" }
                ]
            : [
                { value: "default", label: "Predeterminado" },
                { value: "bars", label: "Barras" },
                { value: "pulse", label: "Pulso" }
            ]

    readonly property string current: kind === "barStyle" ? Settings.barStyle
        : kind === "position" ? Settings.barPosition
        : kind === "workspace" ? Settings.workspaceStyle
        : kind === "chip" ? Settings.chipStyle
        : kind === "volume" ? Settings.volumeMode
        : kind === "sound" ? Settings.soundVisual
        : kind === "cpu" ? Settings.cpuVisual
        : kind === "media" ? Settings.mediaVisual
        : kind === "gpu" ? Settings.gpuVisual
        : Settings.ramVisual

    // Explica por qué elegir un estilo no se nota ahora mismo en la barra.
    readonly property string notice: {
        const id = kind === "sound" ? "volume" : kind
        if (!Modules.exists(id)) return ""
        if (Settings.moduleSide(id) === "")
            return Modules.label(id) + " no está en la barra. Añádelo arriba para ver este estilo."
        if (!Settings.moduleVisible(id))
            return Modules.label(id) + " está oculto. Pulsa su ojo arriba para ver este estilo."
        if (kind === "sound" && Settings.volumeMode === "compact")
            return "El volumen está en Compacto. Elige otro modo para ver este estilo."
        return ""
    }

    implicitHeight: column.implicitHeight + 34
    height: implicitHeight

    function apply(value) {
        if (kind === "barStyle") Settings.barStyle = value
        else if (kind === "position") Settings.barPosition = value
        else if (kind === "workspace") Settings.workspaceStyle = value
        else if (kind === "chip") Settings.chipStyle = value
        else if (kind === "volume") Settings.volumeMode = value
        else if (kind === "sound") Settings.soundVisual = value
        else if (kind === "media") Settings.mediaVisual = value
        else if (kind === "cpu") Settings.cpuVisual = value
        else if (kind === "gpu") Settings.gpuVisual = value
        else Settings.ramVisual = value
    }

    Column {
        id: column
        x: 18
        y: 16
        width: root.width - 36
        spacing: 3

        Text {
            text: root.title
            color: Colors.textStrong
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeMd
            font.weight: Font.Medium
        }

        Text {
            width: parent.width
            text: root.description
            color: Colors.textOnCard
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeXs
            bottomPadding: root.notice === "" ? 9 : 0
            wrapMode: Text.WordWrap
        }

        Text {
            visible: root.notice !== ""
            width: parent.width
            text: root.notice
            color: Colors.textStrong
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeXs
            font.weight: Font.Medium
            bottomPadding: 9
            wrapMode: Text.WordWrap
        }

        Row {
            id: tiles
            width: parent.width
            spacing: 8

            Repeater {
                model: root.options

                delegate: Rectangle {
                    id: tile
                    required property var modelData

                    readonly property bool selected: root.current === modelData.value

                    width: (tiles.width - tiles.spacing * (root.options.length - 1))
                        / root.options.length
                    height: 104
                    radius: Colors.shapeActive
                    color: tileMouse.containsMouse ? Colors.control : Colors.bgAlt

                    activeFocusOnTab: true
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: root.title + ": " + modelData.label
                    Accessible.checked: selected
                    Keys.onSpacePressed: root.apply(modelData.value)
                    Keys.onReturnPressed: root.apply(modelData.value)

                    FocusRing { control: tile }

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
                            spacing: 5
                            visible: root.kind === "media"

                            Rectangle {
                                width: modelData.value === "cover" ? 22 : 0
                                height: 22
                                radius: 4
                                color: Colors.control

                                Text {
                                    anchors.centerIn: parent
                                    text: "󰝚"
                                    color: Colors.textOnCard
                                    font.family: Colors.iconFont
                                    font.pixelSize: 10
                                }
                            }

                            Column {
                                spacing: 3
                                anchors.verticalCenter: parent.verticalCenter

                                Rectangle {
                                    width: modelData.value === "wave" ? 20 : 30
                                    height: 4
                                    radius: 2
                                    color: Colors.textStrong
                                }

                                Rectangle {
                                    width: modelData.value === "wave" ? 20 : 24
                                    height: 3
                                    radius: 1.5
                                    color: Colors.textOnCard
                                }

                                Row {
                                    spacing: 2
                                    visible: modelData.value === "wave"

                                    Repeater {
                                        model: 4

                                        Rectangle {
                                            required property int index

                                            width: 3
                                            height: 4 + [4, 10, 6, 8][index]
                                            radius: 1.5
                                            color: Colors.accent
                                        }
                                    }
                                }
                            }
                        }

                        Row {
                            anchors.centerIn: parent
                            spacing: 4
                            visible: root.kind === "volume"

                            Text {
                                text: "󰕾"
                                color: Colors.textOnCard
                                font.family: Colors.iconFont
                                font.pixelSize: 12
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text {
                                visible: modelData.value !== "compact"
                                text: "42"
                                color: Colors.textStrong
                                font.family: Colors.fontFamily
                                font.pixelSize: 9
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Rectangle {
                                width: modelData.value === "compact" ? 0
                                    : modelData.value === "hover" ? 26 : 38
                                height: 4
                                radius: 2
                                color: Colors.control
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
                                color: Colors.control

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
                            visible: root.kind === "sound" && modelData.value === "bars"

                            Repeater {
                                model: 5

                                Rectangle {
                                    required property int index

                                    width: 3
                                    height: 10 + [14, 26, 18, 30, 20][index]
                                    radius: 1.5
                                    color: Colors.accent
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }
                        }

                        Item {
                            anchors.centerIn: parent
                            width: 62
                            height: 36
                            visible: root.kind === "barStyle"

                            Rectangle {
                                anchors.fill: parent
                                radius: 3
                                color: Colors.bg
                                border.width: 1
                                border.color: Colors.border
                            }

                            Rectangle {
                                x: modelData.value === "integrated" ? 0
                                    : modelData.value === "floating" ? 5
                                    : (parent.width - 36) / 2
                                y: modelData.value === "integrated" ? 0 : 5
                                width: modelData.value === "integrated" ? parent.width
                                    : modelData.value === "floating" ? parent.width - 10 : 36
                                height: 7
                                radius: modelData.value === "capsule" ? 3.5
                                    : modelData.value === "floating" ? 2 : 0
                                color: Colors.accent
                                opacity: 0.8
                            }
                        }

                        Item {
                            anchors.centerIn: parent
                            width: 62
                            height: 36
                            visible: root.kind === "position"

                            Rectangle {
                                anchors.fill: parent
                                radius: 3
                                color: Colors.bg
                                border.width: 1
                                border.color: Colors.border
                            }

                            Rectangle {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                y: modelData.value === "top" ? 5 : parent.height - 12
                                height: 7
                                radius: 2
                                color: Colors.accent
                                opacity: 0.8
                            }
                        }

                        Row {
                            anchors.centerIn: parent
                            spacing: 5
                            visible: root.kind === "workspace"

                            Repeater {
                                model: 4

                                Rectangle {
                                    required property int index

                                    width: modelData.value === "dots" ? 7
                                        : modelData.value === "bars" ? 3 : 9
                                    height: modelData.value === "bars" ? 16 : 9
                                    radius: modelData.value === "rings" ? width / 2
                                        : modelData.value === "dots" ? 3.5 : 2
                                    color: index === 0 ? Colors.accent : Colors.control
                                    border.width: modelData.value === "rings" ? 1 : 0
                                    border.color: Colors.accent
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }
                        }

                        Item {
                            anchors.centerIn: parent
                            width: 30
                            height: 30
                            visible: root.kind === "chip"

                            Rectangle {
                                anchors.fill: parent
                                radius: 15
                                color: "transparent"
                                border.width: modelData.value === "ring" ? 2 : 0
                                border.color: Colors.accent
                                opacity: 0.85
                            }

                            Text {
                                anchors.centerIn: parent
                                text: "󰻠"
                                color: Colors.textOnCard
                                font.family: Colors.iconFont
                                font.pixelSize: 13
                            }

                            Text {
                                visible: modelData.value === "ring"
                                anchors.centerIn: parent
                                text: "18"
                                color: Colors.textStrong
                                font.family: Colors.fontFamily
                                font.pixelSize: 8
                            }
                        }

                        Row {
                            anchors.centerIn: parent
                            spacing: 3
                            visible: (root.kind === "cpu" || root.kind === "ram" || root.kind === "gpu")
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
                                text: root.kind === "cpu" ? "18" : root.kind === "gpu" ? "31" : "44"
                                color: Colors.textStrong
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

                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 8
                        width: Math.min(parent.width - 16, tileLabel.implicitWidth + 24)
                        height: 28
                        radius: Colors.pill(height)
                        color: tile.selected ? Colors.accent : "transparent"

                        Behavior on color { ColorAnimation { duration: Colors.animFast } }

                        Text {
                            id: tileLabel
                            anchors.centerIn: parent
                            width: Math.min(implicitWidth, parent.width - 12)
                            text: tile.modelData.label
                            color: tile.selected ? Colors.inkOn(Colors.accent) : Colors.textStrong
                            font.family: Colors.fontUi
                            font.pixelSize: Colors.fontSizeXs
                            font.weight: tile.selected ? Font.DemiBold : Font.Medium
                            elide: Text.ElideRight
                        }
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
