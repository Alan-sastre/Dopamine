import QtQuick
import "../../Config"
import "../../Services" as Svc

// Sección central — los módulos centrales viven dentro de una cápsula
// interactiva: la "isla" de Dopamine.
Item {
    id: root

    property var screen: null
    property var barWindow: null

    readonly property bool island: Settings.islandEnabled
    readonly property bool hasContent: centerRow.implicitWidth > 0
    readonly property bool hovered: islandPointer.containsMouse

    implicitWidth: root.island && root.hasContent
        ? centerRow.implicitWidth + Colors.spacingLg * 2
        : centerRow.implicitWidth
    implicitHeight: Colors.barHeight

    Rectangle {
        id: islandBackground
        anchors.centerIn: parent
        width:  Math.min(parent.width, centerRow.implicitWidth + Colors.spacingLg * 2)
        height: Math.min(Colors.barHeight - 4, 30)
        radius: height / 2
        visible: root.island && root.hasContent

        color: root.hovered ? Colors.overlay : Colors.surface
        border.width: Colors.barBorderWidth > 0 ? 1 : 0
        border.color: root.hovered ? Colors.accent : Colors.border
        opacity: 0.92

        Behavior on color { ColorAnimation { duration: Colors.animFast } }
        Behavior on border.color { ColorAnimation { duration: Colors.animFast } }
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
            model: Settings.modulesFor("center")

            delegate: BarModule {
                required property var modelData
                moduleId: modelData
                screen: root.screen
                barWindow: root.barWindow
            }
        }
    }
}
