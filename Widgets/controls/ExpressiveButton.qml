import QtQuick
import "../../Config"

// Botón expresivo: píldora en reposo, bloque lleno al activarse y esquinas
// más cerradas mientras se pulsa. Sin texto queda redondo.
Rectangle {
    id: root

    property string icon: ""
    property string text: ""
    // "neutral", "accent", "alt" o "danger".
    property string tone: "neutral"
    property bool checked: false
    property bool busy: false
    // Sobre una tarjeta necesita un tono más para distinguirse.
    property bool onCard: false
    property int iconPixelSize: 15
    property string accessibleName: root.text
    signal clicked()

    readonly property bool filled: root.tone !== "neutral" || root.checked
    readonly property color fill: root.tone === "danger" ? Colors.red
        : root.tone === "alt" ? Colors.accentAlt
        : root.filled ? Colors.accent
        : root.onCard ? Colors.control : Colors.card
    readonly property color ink: root.filled ? Colors.inkOn(root.fill) : Colors.textStrong

    function trigger() {
        if (root.enabled && !root.busy)
            root.clicked()
    }

    implicitHeight: 36
    height: implicitHeight
    // Con el ancho natural del texto, no con el recortado: si dependiera del
    // recortado, una fila que reparte el ancho se recalcularía sin fin.
    implicitWidth: root.text.length > 0
        ? label.implicitWidth + 28 + (glyph.visible ? glyph.implicitWidth + content.spacing : 0)
        : root.implicitHeight
    width: implicitWidth
    radius: pointer.pressed ? Math.min(Colors.shapePressed, height / 2)
        : root.checked ? Math.min(Colors.shapeActive, height / 2)
        : Colors.pill(height)
    color: root.filled
        ? (pointer.containsMouse ? Qt.lighter(root.fill, 1.08) : root.fill)
        : (pointer.containsMouse ? (root.onCard ? Qt.lighter(root.fill, 1.12) : Colors.control)
            : root.fill)
    opacity: root.enabled ? 1 : 0.45

    activeFocusOnTab: root.enabled
    Accessible.role: Accessible.Button
    Accessible.name: root.accessibleName
    Accessible.onPressAction: root.trigger()
    Keys.onSpacePressed: root.trigger()
    Keys.onReturnPressed: root.trigger()
    Keys.onEnterPressed: root.trigger()

    Behavior on color { ColorAnimation { duration: Colors.animFast } }
    Behavior on radius {
        NumberAnimation {
            duration: Colors.animShape
            easing.type: Easing.OutBack
            easing.overshoot: Colors.overshoot
        }
    }

    FocusRing { control: root }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: 7

        Text {
            id: glyph
            visible: root.icon !== "" || root.busy
            text: root.busy ? "󰑐" : root.icon
            color: root.ink
            font.family: Colors.iconFont
            font.pixelSize: root.iconPixelSize
            anchors.verticalCenter: parent.verticalCenter

            RotationAnimation on rotation {
                running: root.busy && Colors.animations
                from: 0
                to: 360
                duration: 900
                loops: Animation.Infinite
                onStopped: glyph.rotation = 0
            }
        }

        Text {
            id: label
            visible: root.text.length > 0
            width: Math.min(implicitWidth, Math.max(0, root.width - 20
                - (glyph.visible ? glyph.width + content.spacing : 0)))
            text: root.text
            color: root.ink
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeXs
            font.weight: Font.Medium
            elide: Text.ElideRight
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.trigger()
    }
}
