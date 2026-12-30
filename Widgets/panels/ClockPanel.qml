import QtQuick
import "../../Config"
import "../../Services" as Svc
import "../controls"

// Hora, fecha completa y calendario.
Column {
    width: parent ? parent.width : 0
    spacing: 12

    Column {
        width: parent.width
        leftPadding: 4

        Text {
            text: Svc.Clock.timeShort
            color: Colors.textStrong
            font.family: Colors.fontUi
            font.pixelSize: 44
            font.weight: Font.DemiBold
            font.features: { "tnum": 1 }
        }

        Text {
            text: Svc.Clock.dateFull
            color: Colors.textOnCard
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeSm
        }
    }

    CalendarCard {}
}
