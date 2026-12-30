import QtQuick
import "../../Config"
import "../../Services" as Svc

// Indicador de grabación: solo existe mientras se graba, en todas las barras.
BarChip {
    id: root

    visible: Svc.Recording.active
    accessibleName: (Svc.Recording.paused ? "Grabación en pausa, " : "Grabando, ")
        + Svc.Recording.time

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 8
        height: 8
        radius: Svc.Recording.paused ? 2 : 4
        color: Svc.Recording.paused ? root.softInk : Colors.red
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: Svc.Recording.stage === "saving" ? "Guardando…" : Svc.Recording.time
        color: root.ink
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
        font.features: { "tnum": 1 }
    }

    Text {
        visible: Svc.Recording.microphone
        anchors.verticalCenter: parent.verticalCenter
        text: "󰍬"
        color: Colors.red
        font.family: Colors.iconFont
        font.pixelSize: 13
    }

    TransportGlyph {
        visible: Svc.Recording.stage === "recording" || Svc.Recording.paused
        anchors.verticalCenter: parent.verticalCenter
        chip: root
        icon: Svc.Recording.paused ? "󰐊" : "󰏤"
        Accessible.role: Accessible.Button
        Accessible.name: Svc.Recording.paused ? "Reanudar la grabación" : "Pausar la grabación"
        onClicked: Svc.Recording.togglePause()
    }

    Rectangle {
        visible: Svc.Recording.stage !== "saving"
        anchors.verticalCenter: parent.verticalCenter
        width: stopLabel.implicitWidth + 16
        height: root.height - 6
        radius: Colors.pill(height)
        color: stopPointer.containsMouse ? Qt.lighter(Colors.red, 1.08) : Colors.red

        Accessible.role: Accessible.Button
        Accessible.name: "Parar y guardar la grabación"
        Accessible.onPressAction: Svc.Recording.stop()

        Behavior on color { ColorAnimation { duration: Colors.animFast } }

        Text {
            id: stopLabel
            anchors.centerIn: parent
            text: "Parar"
            color: Colors.inkOn(Colors.red)
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeXs
            font.weight: Font.DemiBold
        }

        MouseArea {
            id: stopPointer
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Svc.Recording.stop()
        }
    }
}
