import QtQuick
import "../Config"

// Botón compacto del selector de capturas: un icono y, si la tiene, su tecla.
// El nombre lo enseña CaptureBar al pasar el ratón.
Rectangle {
    id: root

    property string icon: ""
    property string key: ""
    property string label: ""
    property bool checked: false
    // Distinto de `enabled`: sin estar disponible aún explica qué le falta.
    property bool available: true
    // "plain", "accent" o "danger".
    property string tone: "plain"
    readonly property bool hovered: pointer.containsMouse
    readonly property color fill: root.tone === "danger" ? Colors.red : Colors.accent
    readonly property bool filled: root.checked || root.tone !== "plain"
    readonly property color ink: root.filled ? Colors.inkOn(root.fill) : Colors.textStrong
    signal clicked()

    width: content.implicitWidth + 18
    height: 34
    radius: Colors.shapePressed
    opacity: root.available ? 1 : 0.4
    color: root.filled ? (root.hovered && root.available ? Qt.lighter(root.fill, 1.1) : root.fill)
        : root.hovered && root.available ? Colors.control : "transparent"

    Accessible.role: Accessible.Button
    Accessible.name: root.label
    Accessible.checked: root.checked
    Accessible.onPressAction: if (root.available) root.clicked()

    Behavior on color { ColorAnimation { duration: Colors.animFast } }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: 4

        Text {
            visible: root.key !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: root.key
            color: root.filled ? root.ink : Colors.textOnCard
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeXs
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            color: root.ink
            font.family: Colors.iconFont
            font.pixelSize: 18
        }
    }

    MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: root.available ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: if (root.available) root.clicked()
    }
}
