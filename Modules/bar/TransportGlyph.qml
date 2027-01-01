import QtQuick
import "../../Config"

// Botón de anterior, pausa o siguiente dentro del chip de música.
Text {
    id: transport
    property string icon: ""
    required property BarChip chip
    signal clicked()

    width: 18
    horizontalAlignment: Text.AlignHCenter
    text: transport.icon
    color: transportMouse.containsMouse && !transport.chip.active
        ? Colors.barAccent : transport.chip.ink
    font.family: Colors.iconFont
    font.pixelSize: 14

    MouseArea {
        id: transportMouse
        anchors.fill: parent
        anchors.topMargin: -4
        anchors.bottomMargin: -4
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: transport.clicked()
    }
}
