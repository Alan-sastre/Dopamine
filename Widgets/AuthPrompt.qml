import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Polkit
import Quickshell.Wayland
import "../Config"
import "../Services" as Svc
import "controls"

// Ventana que pide la contraseña cuando una app necesita permisos de
// administrador. La contraseña va directa a polkit: no se guarda ni se registra.
PanelWindow {
    id: root

    readonly property var flow: agent.flow
    // Entre que se envía la contraseña y llega la respuesta.
    readonly property bool checking: root.flow !== null && !root.flow.isResponseRequired
    // Los avisos de PAM (cuenta bloqueada, por ejemplo) explican más que el genérico.
    readonly property string errorText: root.flow === null || root.checking ? ""
        : root.flow.supplementaryMessage !== "" ? root.flow.supplementaryMessage
        : root.flow.failed ? "Contraseña incorrecta. Inténtalo de nuevo." : ""

    // Se queda donde apareció: al cambiar de monitor se perdería lo escrito.
    property var openedOn: null
    readonly property var focusedScreen: {
        const fm = Hyprland.focusedMonitor
        if (fm)
            for (const s of Quickshell.screens)
                if (Hyprland.monitorFor(s) === fm) return s
        return Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
    }

    function submit() {
        if (root.checking || password.text === "") return
        const value = password.text
        password.text = ""
        root.flow.submit(value)
    }

    function cancel() {
        password.text = ""
        root.flow?.cancelAuthenticationRequest()
    }

    PolkitAgent {
        id: agent

        onAuthenticationRequestStarted: {
            // Los otros paneles también se quedan con el teclado.
            Svc.UI.closeAll()
            if (root.openedOn === null)
                root.openedOn = root.focusedScreen
            password.text = ""
        }
        onIsActiveChanged: if (!agent.isActive) root.openedOn = null
    }

    // Al desconectar su monitor la ventana se cierra, pero la petición sigue viva:
    // se vuelve a abrir en otro.
    Connections {
        target: Quickshell
        enabled: agent.isActive
        function onScreensChanged() {
            if (Quickshell.screens.includes(root.openedOn)) return
            root.openedOn = null
            reopen.restart()
        }
    }

    Timer {
        id: reopen
        interval: 300
        onTriggered: root.openedOn = root.focusedScreen
    }

    // Nada se abre encima: la contraseña acabaría escrita en otro campo.
    Connections {
        target: Svc.UI
        enabled: agent.isActive
        function onLauncherOpenChanged() { if (Svc.UI.launcherOpen) Svc.UI.closeAll() }
        function onSettingsOpenChanged() { if (Svc.UI.settingsOpen) Svc.UI.closeAll() }
        function onIslandOpenChanged() { if (Svc.UI.islandOpen) Svc.UI.closeAll() }
    }

    Connections {
        target: root.flow
        function onIsResponseRequiredChanged() {
            if (!root.checking) password.focusInput()
        }
    }

    screen: Quickshell.screens.includes(root.openedOn) ? root.openedOn : root.focusedScreen
    visible: agent.isActive && !reopen.running
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "dopamine-auth"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    onVisibleChanged: {
        password.text = ""
        if (root.visible) {
            openAnimation.restart()
            password.focusInput()
        }
    }

    // Un clic fuera no cancela: se perdería la petición sin querer.
    Rectangle {
        anchors.fill: parent
        color: Colors.overlayDim
        MouseArea { anchors.fill: parent }
    }

    RectangularShadow {
        anchors.fill: panel
        radius: panel.radius
        blur: 40
        color: Colors.shadow
        offset.y: 10
        opacity: panel.opacity
    }

    Rectangle {
        id: panel
        anchors.centerIn: parent
        width: Math.min(420, parent.width - 48)
        height: content.implicitHeight + 48
        radius: Colors.shapeSheet
        color: Colors.bgAlt

        Accessible.role: Accessible.Dialog
        Accessible.name: title.text
        Keys.onEscapePressed: root.cancel()

        ParallelAnimation {
            id: openAnimation
            NumberAnimation {
                target: panel; property: "opacity"
                from: 0; to: 1; duration: Colors.animFast
            }
            NumberAnimation {
                target: panel; property: "scale"
                from: 0.96; to: 1; duration: Colors.animShape
                easing.type: Easing.OutBack; easing.overshoot: Colors.overshoot
            }
        }

        Column {
            id: content
            x: 24
            y: 24
            width: parent.width - 48
            spacing: 12

            Text {
                id: title
                width: parent.width
                text: "Se necesita permiso de administrador"
                color: Colors.textStrong
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXl
                font.weight: Font.Bold
                wrapMode: Text.WordWrap
            }

            Text {
                width: parent.width
                text: root.flow?.message ?? ""
                textFormat: Text.PlainText
                color: Colors.textStrong
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeMd
                wrapMode: Text.Wrap
                maximumLineCount: 6
                elide: Text.ElideRight
            }

            // Qué permiso se concede exactamente, diga lo que diga el mensaje.
            Text {
                width: parent.width
                text: root.flow?.actionId ?? ""
                textFormat: Text.PlainText
                color: Colors.textOnCard
                font.family: Colors.fontFamily
                font.pixelSize: Colors.fontSizeXs
                wrapMode: Text.WrapAnywhere
            }

            TextBox {
                id: password
                width: parent.width
                implicitHeight: 44
                icon: "󰌾"
                echoMode: root.flow?.responseVisible ? TextInput.Normal : TextInput.Password
                placeholder: {
                    const who = root.flow?.selectedIdentity?.displayName ?? ""
                    return who !== "" ? "Contraseña de " + who : "Contraseña"
                }
                onAccepted: root.submit()
                onEscaped: root.cancel()
            }

            Text {
                width: parent.width
                visible: text !== ""
                text: root.errorText
                textFormat: Text.PlainText
                color: root.flow?.failed || root.flow?.supplementaryIsError
                    ? Colors.readable(Colors.red, Colors.bgAlt) : Colors.textOnCard
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeSm
                wrapMode: Text.Wrap
                Accessible.role: Accessible.AlertMessage
                Accessible.name: text
            }

            Row {
                anchors.right: parent.right
                topPadding: 4
                spacing: 8

                ExpressiveButton {
                    onCard: true
                    text: "Cancelar"
                    onClicked: root.cancel()
                }

                ExpressiveButton {
                    tone: "accent"
                    text: root.checking ? "Comprobando…" : "Autorizar"
                    busy: root.checking
                    enabled: root.checking || password.text !== ""
                    onClicked: root.submit()
                }
            }
        }
    }
}
