import QtQuick
import "../../Config"

// Ajuste de color: «Automático» o uno elegido en un selector que se despliega
// debajo, con paleta, tono y código. `value` vacío significa automático.
SettingsCard {
    id: root

    property string title: ""
    property string description: ""
    property string value: ""
    // Color que se usa en automático.
    property color automatic: Colors.card
    signal picked(string value)

    property bool open: false
    readonly property color shown: root.value !== "" ? root.value : root.automatic

    // El tono se guarda aparte: un gris o un negro no lo conservan.
    property real hue: 0
    property real saturation: 0
    property real brightness: 0
    property string _sent: ""
    // Escribir el código desde aquí no cuenta como elección.
    property bool _syncing: false

    implicitHeight: header.height + (root.open ? body.implicitHeight + 18 : 0)
    height: implicitHeight
    clip: true

    Behavior on implicitHeight {
        NumberAnimation { duration: Colors.animNormal; easing.type: Easing.OutCubic }
    }

    onValueChanged: if (root.value !== root._sent) root.load()
    onOpenChanged: if (root.open) root.load()

    function load() {
        const color = root.shown
        if (color.hsvHue >= 0) root.hue = color.hsvHue
        root.saturation = color.hsvSaturation
        root.brightness = color.hsvValue
        root.showCode(root.hex(color))
    }

    function hex(color) {
        return "#" + [color.r, color.g, color.b]
            .map(part => Math.round(part * 255).toString(16).padStart(2, "0")).join("")
    }

    function showCode(value) {
        root._syncing = true
        code.text = value
        root._syncing = false
    }

    function send(value) {
        root._sent = value
        root.picked(value)
    }

    function setHsv(hue, saturation, brightness) {
        const clamp = part => Math.max(0, Math.min(1, part))
        root.hue = clamp(hue)
        root.saturation = clamp(saturation)
        root.brightness = clamp(brightness)
        const value = root.hex(Qt.hsva(root.hue, root.saturation, root.brightness, 1))
        root.showCode(value)
        root.send(value)
    }

    function setCode(text) {
        const match = text.trim().match(/^#?([0-9a-f]{6})$/i)
        if (!match) return
        const value = "#" + match[1].toLowerCase()
        if (value === root.value) return
        root.send(value)
        const color = Qt.color(value)
        if (color.hsvHue >= 0) root.hue = color.hsvHue
        root.saturation = color.hsvSaturation
        root.brightness = color.hsvValue
    }

    Item {
        id: header
        width: parent.width
        height: Math.max(64, labels.implicitHeight + 28)

        Column {
            id: labels
            anchors.left: parent.left
            anchors.leftMargin: 18
            anchors.right: actions.left
            anchors.rightMargin: 24
            anchors.verticalCenter: parent.verticalCenter
            spacing: 3

            Text {
                width: parent.width
                text: root.title
                color: Colors.textStrong
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeMd
                font.weight: Font.Medium
                wrapMode: Text.WordWrap
            }
            Text {
                width: parent.width
                text: root.description
                color: Colors.textOnCard
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                wrapMode: Text.WordWrap
                lineHeight: 1.15
            }
        }

        Row {
            id: actions
            anchors.right: parent.right
            anchors.rightMargin: 18
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 28
                height: 28
                radius: Colors.pill(height)
                color: root.shown
                border.width: 1
                border.color: Colors.textOnCard
            }
            ExpressiveButton {
                onCard: true
                text: "Automático"
                checked: root.value === ""
                accessibleName: root.title + ": automático"
                onClicked: {
                    root.send("")
                    root.open = false
                }
            }
            ExpressiveButton {
                onCard: true
                icon: root.open ? "󰅃" : "󰅀"
                text: "Elegir color"
                checked: root.value !== ""
                accessibleName: root.title + ": elegir color"
                onClicked: root.open = !root.open
            }
        }
    }

    Column {
        id: body
        x: 18
        y: header.height
        width: parent.width - 36
        visible: root.open
        spacing: 12

        // Saturación en horizontal y brillo en vertical.
        Rectangle {
            id: field
            width: parent.width
            height: 150
            radius: Colors.shapeActive
            color: Qt.hsva(root.hue, 1, 1, 1)

            activeFocusOnTab: true
            Accessible.role: Accessible.Slider
            Accessible.name: "Saturación y brillo"
            Keys.onLeftPressed: root.setHsv(root.hue, root.saturation - 0.02, root.brightness)
            Keys.onRightPressed: root.setHsv(root.hue, root.saturation + 0.02, root.brightness)
            Keys.onUpPressed: root.setHsv(root.hue, root.saturation, root.brightness + 0.02)
            Keys.onDownPressed: root.setHsv(root.hue, root.saturation, root.brightness - 0.02)

            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "#ffffffff" }
                    GradientStop { position: 1; color: "#00ffffff" }
                }
            }
            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                gradient: Gradient {
                    GradientStop { position: 0; color: "#00000000" }
                    GradientStop { position: 1; color: "#ff000000" }
                }
            }
            Knob {
                x: root.saturation * field.width - width / 2
                y: (1 - root.brightness) * field.height - height / 2
                color: Qt.hsva(root.hue, root.saturation, root.brightness, 1)
            }
            MouseArea {
                anchors.fill: parent
                preventStealing: true
                cursorShape: Qt.CrossCursor
                function pick(mouse) {
                    root.setHsv(root.hue, mouse.x / width, 1 - mouse.y / height)
                }
                onPressed: mouse => pick(mouse)
                onPositionChanged: mouse => pick(mouse)
            }
            FocusRing { control: field }
        }

        Rectangle {
            id: hueBar
            width: parent.width
            height: 20
            radius: Colors.pill(height)
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "#ff0000" }
                GradientStop { position: 1 / 6; color: "#ffff00" }
                GradientStop { position: 2 / 6; color: "#00ff00" }
                GradientStop { position: 3 / 6; color: "#00ffff" }
                GradientStop { position: 4 / 6; color: "#0000ff" }
                GradientStop { position: 5 / 6; color: "#ff00ff" }
                GradientStop { position: 1; color: "#ff0000" }
            }

            activeFocusOnTab: true
            Accessible.role: Accessible.Slider
            Accessible.name: "Tono"
            Keys.onLeftPressed: root.setHsv(root.hue - 0.01, root.saturation, root.brightness)
            Keys.onRightPressed: root.setHsv(root.hue + 0.01, root.saturation, root.brightness)

            Knob {
                x: root.hue * hueBar.width - width / 2
                anchors.verticalCenter: parent.verticalCenter
                color: Qt.hsva(root.hue, 1, 1, 1)
            }
            MouseArea {
                anchors.fill: parent
                preventStealing: true
                cursorShape: Qt.PointingHandCursor
                onPressed: mouse => root.setHsv(mouse.x / width, root.saturation, root.brightness)
                onPositionChanged: mouse => root.setHsv(mouse.x / width, root.saturation, root.brightness)
            }
            FocusRing { control: hueBar }
        }

        Row {
            spacing: 8

            TextBox {
                id: code
                width: 150
                implicitHeight: 36
                color: Colors.control
                placeholder: "#7aa2f7"
                accessibleName: "Código del color"
                onTextChanged: if (!root._syncing) root.setCode(text)
            }

            Repeater {
                model: [{ name: "Negro", value: "#000000" }, { name: "Blanco", value: "#ffffff" }]
                    .concat(Themes.accentPresets)

                delegate: Rectangle {
                    id: swatch
                    required property var modelData
                    anchors.verticalCenter: parent.verticalCenter
                    width: 28
                    height: 28
                    radius: Colors.pill(height)
                    color: modelData.value
                    border.width: root.value === modelData.value ? 3 : 1
                    border.color: root.value === modelData.value ? Colors.textStrong : Colors.textOnCard

                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: modelData.name
                    Keys.onSpacePressed: code.text = modelData.value
                    Keys.onReturnPressed: code.text = modelData.value

                    FocusRing { control: swatch }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: code.text = swatch.modelData.value
                    }
                }
            }
        }
    }

    component Knob: Rectangle {
        width: 18
        height: 18
        radius: 9
        border.width: 3
        border.color: "#ffffff"

        Rectangle {
            anchors.fill: parent
            anchors.margins: -1
            radius: width / 2
            color: "transparent"
            border.width: 1
            border.color: "#80000000"
        }
    }
}
