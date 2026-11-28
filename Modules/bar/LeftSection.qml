import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import "../../Config"
import "../../Services" as Svc

// Sección izquierda — launcher + workspaces
Item {
    id: root

    implicitWidth:  workspacesRow.implicitWidth + Colors.spacingMd * 2
    implicitHeight: Colors.barHeight

    // Pantalla de esta barra; se usa para saber cuál es SU workspace activo.
    property var screen: null
    readonly property var monitor: root.screen ? Hyprland.monitorFor(root.screen) : Hyprland.focusedMonitor

    readonly property int workspaceCount: Math.max(1, Settings.workspaceCount)

    // ── Helpers ──────────────────────────────────────────────────

    // Devuelve el workspace con ese id, o null si no existe
    function workspaceById(id) {
        for (const ws of Hyprland.workspaces.values)
            if (ws.id === id) return ws
        return null
    }

    // Cambia de workspace respetando el modo (Lua o hyprlang) de Hyprland
    function focusWorkspace(id) {
        if (Hyprland.usingLua)
            Hyprland.dispatch(`hl.dsp.focus({ workspace = "${id}" })`)
        else
            Hyprland.dispatch("workspace " + id)
    }

    // ── Workspaces ───────────────────────────────────────────────
    Row {
        id: workspacesRow
        anchors.centerIn: parent
        spacing: Colors.spacingSm

        // Botón del launcher de apps
        LauncherButton {
            visible: Settings.showLauncherButton
        }

        Repeater {
            // Mostrar el mínimo configurado, o más si hay workspaces ocupados
            model: {
                let maxId = root.workspaceCount
                for (const ws of Hyprland.workspaces.values) {
                    if (ws.id > maxId) maxId = ws.id
                }
                return maxId
            }

            delegate: WorkspaceButton {
                visible:  Settings.showWorkspaces
                wsId:     modelData + 1
                isActive: (root.monitor?.activeWorkspace?.id ?? -1) === (modelData + 1)
                hasWindows: {
                    const ws = root.workspaceById(modelData + 1)
                    return ws ? ws.toplevels.values.length > 0 : false
                }
            }
        }
    }

    // ── Botón de workspace individual ───────────────────────────
    component WorkspaceButton: Rectangle {
        id: wsBtn

        property int  wsId:       1
        property bool isActive:   false
        property bool hasWindows: false
        readonly property bool hovered: pointer.containsMouse

        width:  isActive ? 30 : 22
        height: 22
        radius: Colors.radiusSm

        color: isActive
            ? Colors.accent
            : hovered
                ? Colors.overlay
                : "transparent"

        Behavior on color { ColorAnimation { duration: Colors.animFast } }
        Behavior on width { NumberAnimation { duration: Colors.animFast; easing.type: Easing.OutCubic } }

        // El número SIEMPRE se muestra. El punto inferior solo indica
        // que el workspace tiene ventanas abiertas.
        Text {
            anchors.centerIn: parent
            text:           wsBtn.wsId.toString()
            font.family:    Colors.fontFamily
            font.pixelSize: Colors.fontSizeSm
            font.bold:      wsBtn.isActive
            color: wsBtn.isActive
                ? Colors.bg
                : wsBtn.hasWindows
                    ? Colors.text
                    : Colors.textMuted

            Behavior on color { ColorAnimation { duration: Colors.animFast } }
        }

        // Indicador inferior para workspace con ventanas
        Rectangle {
            anchors {
                horizontalCenter: parent.horizontalCenter
                bottom: parent.bottom
                bottomMargin: 2
            }
            width:  wsBtn.hasWindows && !wsBtn.isActive ? 4 : 0
            height: 2
            radius: 1
            color:  Colors.accentAlt
            visible: wsBtn.hasWindows && !wsBtn.isActive

            Behavior on width { NumberAnimation { duration: Colors.animFast } }
        }

        MouseArea {
            id: pointer
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.focusWorkspace(wsBtn.wsId)
        }
    }

    // ── Botón del launcher ───────────────────────────────────────
    component LauncherButton: Rectangle {
        id: launchBtn

        readonly property bool hovered: pointer.containsMouse

        width:  28
        height: 24
        radius: Colors.radiusSm

        color: hovered ? Colors.overlay : "transparent"

        Behavior on color { ColorAnimation { duration: Colors.animFast } }

        Text {
            anchors.centerIn: parent
            text:           "󰀻"
            font.family:    Colors.iconFont
            font.pixelSize: Colors.iconSize + 1
            color:          launchBtn.hovered ? Colors.accent : Colors.textMuted

            Behavior on color { ColorAnimation { duration: Colors.animFast } }
        }

        MouseArea {
            id: pointer
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Svc.UI.toggleLauncher()
        }
    }
}
