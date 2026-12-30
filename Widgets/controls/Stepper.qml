import QtQuick
import "../../Config"

// Valor numérico con botones de menos y más.
Row {
    id: root

    property int value: 0
    property int from: 0
    property int to: 100
    property string suffix: ""
    property string text: value + suffix
    property string accessibleName: ""
    signal moved(int value)

    spacing: 4

    ExpressiveButton {
        implicitHeight: 30
        onCard: true
        icon: "󰍴"
        iconPixelSize: 12
        enabled: root.value > root.from
        accessibleName: "Reducir " + root.accessibleName
        onClicked: root.moved(root.value - 1)
    }

    Text {
        width: Math.round(56 * Math.max(1, Settings.fontScale))
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignHCenter
        text: root.text
        color: Colors.textStrong
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
        font.weight: Font.DemiBold
        font.features: { "tnum": 1 }
    }

    ExpressiveButton {
        implicitHeight: 30
        onCard: true
        icon: "󰐕"
        iconPixelSize: 12
        enabled: root.value < root.to
        accessibleName: "Aumentar " + root.accessibleName
        onClicked: root.moved(root.value + 1)
    }
}
