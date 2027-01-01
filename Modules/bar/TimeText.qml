import QtQuick
import "../../Config"
import "../../Services" as Svc

// Hora o fecha sin fondo; al pulsarla abre el inicio de la isla.
Text {
    id: timeText
    property color restColor: Colors.chipSoftInk

    font.family: Colors.fontUi
    font.pixelSize: Colors.fontSizeXs
    font.features: { "tnum": 1 }
    color: timePointer.containsMouse ? Colors.barAccent : timeText.restColor
    verticalAlignment: Text.AlignVCenter

    Behavior on color { ColorAnimation { duration: Colors.animFast } }

    MouseArea {
        id: timePointer
        anchors.fill: parent
        anchors.margins: -4
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Svc.UI.openIsland("home")
    }
}
