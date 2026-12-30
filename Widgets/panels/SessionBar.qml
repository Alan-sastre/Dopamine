import QtQuick
import QtQuick.Layouts
import "../../Config"
import "../../Services" as Svc
import "../controls"

// Pie del inicio: accesos a la shell y acciones de sesión.
Item {
    id: root

    property var pendingAction: null

    readonly property var actions: [
        { icon: "󰀻", label: "Lanzador", special: "launcher" },
        { icon: "󰒓", label: "Ajustes", special: "settings" },
        { icon: "󰌾", label: "Bloquear", command: ["hyprlock"] },
        {
            icon: "󰒲", label: "Suspender", command: ["systemctl", "suspend"],
            title: "¿Suspender el equipo?",
            message: "La sesión quedará en pausa."
        },
        {
            icon: "󰜉", label: "Reiniciar", command: ["systemctl", "reboot"], danger: true,
            title: "¿Reiniciar el equipo?",
            message: "Se cerrarán las aplicaciones abiertas."
        },
        {
            icon: "󰐥", label: "Apagar", command: ["systemctl", "poweroff"], danger: true,
            title: "¿Apagar el equipo?",
            message: "Se cerrarán las aplicaciones abiertas."
        }
    ]

    width: parent ? parent.width : 0
    implicitHeight: root.pendingAction ? 62 : 40
    height: implicitHeight

    // La confirmación no debe seguir ahí la próxima vez que se abra.
    Connections {
        target: Svc.UI
        function onIslandOpenChanged() { if (!Svc.UI.islandOpen) root.pendingAction = null }
    }

    function trigger(item) {
        if (item.special === "launcher") {
            Svc.UI.showLauncher()
        } else if (item.special === "settings") {
            Svc.UI.showSettings()
        } else if (item.title) {
            root.pendingAction = item
            cancelButton.forceActiveFocus()
        } else {
            root.run(item.command)
        }
    }

    function cancel() {
        root.pendingAction = null
        root.forceActiveFocus()
    }

    function run(command) {
        Svc.UI.closeIsland()
        Svc.SystemControls.runSession(command)
    }

    RowLayout {
        width: parent.width
        spacing: 8
        visible: root.pendingAction === null

        Repeater {
            model: root.actions

            delegate: ExpressiveButton {
                required property var modelData

                // El sobrante se reparte: con letra grande no se corta ninguno.
                Layout.fillWidth: true
                implicitHeight: 40
                icon: modelData.icon
                text: modelData.label
                onClicked: root.trigger(modelData)
            }
        }
    }

    // Suspender, reiniciar y apagar piden confirmación en el mismo sitio.
    Rectangle {
        width: parent.width
        height: 62
        visible: root.pendingAction !== null
        radius: Colors.shapeCard
        color: Colors.card

        Keys.onEscapePressed: root.cancel()

        Column {
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.right: confirmActions.left
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1

            Text {
                width: parent.width
                text: root.pendingAction ? root.pendingAction.title : ""
                color: Colors.textStrong
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeSm
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            Text {
                width: parent.width
                text: root.pendingAction ? root.pendingAction.message : ""
                color: Colors.textOnCard
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
        }

        Row {
            id: confirmActions
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            ExpressiveButton {
                id: cancelButton
                onCard: true
                text: "Cancelar"
                onClicked: root.cancel()
            }

            ExpressiveButton {
                tone: root.pendingAction && root.pendingAction.danger ? "danger" : "accent"
                text: root.pendingAction ? root.pendingAction.label : ""
                onClicked: {
                    const command = root.pendingAction.command
                    root.pendingAction = null
                    root.run(command)
                }
            }
        }
    }
}
