import QtQuick
import "../../Config"
import "../../Services" as Svc

// Sección central — los módulos centrales viven dentro de una cápsula
// interactiva: la "isla" de Dopamine.
Item {
    id: root

    property var screen: null
    property var barWindow: null
    readonly property alias modules: moduleRepeater

    readonly property bool island: Settings.islandEnabled
    readonly property bool hasContent: centerRow.implicitWidth > 0
    readonly property bool hovered: islandPointer.containsMouse

    readonly property bool open: Svc.UI.islandOpen && Svc.UI.islandOwner === ""

    implicitWidth: root.island && root.hasContent
        ? centerRow.implicitWidth + Colors.spacingLg * 2
        : centerRow.implicitWidth
    implicitHeight: Colors.barHeight

    Rectangle {
        id: islandBackground
        anchors.centerIn: parent
        width:  Math.min(parent.width, centerRow.implicitWidth + Colors.spacingLg * 2)
        height: Colors.barHeight - 2
        radius: root.open ? Math.min(Colors.shapePressed, height / 2) : Colors.pill(height)
        visible: root.island && root.hasContent

        color: root.hovered || root.open ? Colors.chipHover : Colors.chipRest

        Behavior on color { ColorAnimation { duration: Colors.animFast } }
        Behavior on radius {
            NumberAnimation {
                duration: Colors.animShape
                easing.type: Easing.OutBack
                easing.overshoot: Colors.overshoot
            }
        }
    }

    // Toda la cápsula es una sola zona de clic: abre el panel de inicio y,
    // si ya está abierto, lo cierra. Los módulos interiores no capturan el
    // ratón para que el resultado no dependa de dónde caiga el puntero.
    MouseArea {
        id: islandPointer
        anchors.fill: islandBackground
        enabled: root.island && root.hasContent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: Svc.UI.toggleHome()
    }

    Row {
        id: centerRow
        anchors.centerIn: parent
        spacing: Colors.spacingSm

        Repeater {
            id: moduleRepeater
            model: Settings.modulesFor("center")

            delegate: BarModule {
                required property var modelData
                anchors.verticalCenter: parent.verticalCenter
                moduleId: modelData
                screen: root.screen
                barWindow: root.barWindow
            }
        }
    }
}
