import QtQuick
import "../../Config"

// Dato destacado: icono, etiqueta y valor. Con `ratio` añade su nivel.
Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property string value: ""
    property real ratio: -1
    property bool interactive: false
    signal clicked()

    readonly property bool metered: root.ratio >= 0

    implicitHeight: root.metered ? 76 : 58
    height: implicitHeight
    radius: Math.min(Colors.shapeCard, height / 2)
    color: root.interactive && pointer.containsMouse ? Colors.control : Colors.card

    activeFocusOnTab: root.interactive
    Accessible.role: root.interactive ? Accessible.Button : Accessible.StaticText
    Accessible.name: root.label + ", " + root.value
    Keys.onSpacePressed: if (root.interactive) root.clicked()
    Keys.onReturnPressed: if (root.interactive) root.clicked()

    Behavior on color { ColorAnimation { duration: Colors.animFast } }

    FocusRing { control: root }

    Column {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        spacing: 9

        Item {
            width: parent.width
            height: Math.max(glyph.height, labels.height)

            Text {
                id: glyph
                visible: root.icon !== ""
                width: visible ? 22 : 0
                anchors.verticalCenter: parent.verticalCenter
                text: root.icon
                color: Colors.accent
                font.family: Colors.iconFont
                font.pixelSize: 19
            }

            Column {
                id: labels
                anchors.left: glyph.right
                anchors.leftMargin: glyph.visible ? 9 : 0
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    width: parent.width
                    text: root.label
                    color: pointer.containsMouse && root.interactive
                        ? Colors.textOnControl : Colors.textOnCard
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeXs
                    elide: Text.ElideRight
                }

                Text {
                    width: parent.width
                    text: root.value
                    color: Colors.textStrong
                    font.family: Colors.fontUi
                    font.pixelSize: Colors.fontSizeMd
                    font.weight: Font.DemiBold
                    font.features: { "tnum": 1 }
                    elide: Text.ElideRight
                }
            }
        }

        Meter {
            visible: root.metered
            width: parent.width
            ratio: root.ratio
            fill: root.ratio >= 0.9 ? Colors.red : Colors.accent
            track: pointer.containsMouse && root.interactive
                ? Qt.lighter(Colors.control, 1.3) : Colors.control
        }
    }

    MouseArea {
        id: pointer
        anchors.fill: parent
        enabled: root.interactive
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
