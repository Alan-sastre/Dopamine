import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import "../Config"
import "../Services" as Svc
import "controls"

// Tarjeta con la miniatura de la última captura o grabación, abajo a la derecha.
PanelWindow {
    id: root

    readonly property var focusedScreen: {
        const fm = Hyprland.focusedMonitor
        if (fm)
            for (const s of Quickshell.screens)
                if (Hyprland.monitorFor(s) === fm) return s
        return Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
    }

    readonly property int barTotal: Colors.barHeight
        + (Settings.barStyle !== "integrated" ? Settings.effectiveBarMarginY * 2 : 0)

    screen: root.focusedScreen
    visible: Svc.Capture.cardOpen
    implicitWidth: card.width + 40
    implicitHeight: card.height + 40
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "dopamine-capture-card"

    anchors {
        bottom: true
        right: true
    }
    margins {
        bottom: Settings.barPosition === "bottom" ? root.barTotal : 0
        right: 0
    }

    // El margen de la sombra no captura clics.
    mask: Region { item: card }

    Binding {
        target: Svc.Capture
        property: "cardSpace"
        value: root.visible ? card.height + 12 : 0
    }

    onVisibleChanged: if (root.visible && Colors.animations) enter.restart()

    Item {
        id: content
        anchors.fill: parent
        // Al empezar otra captura desaparece al momento, sin fundido.
        visible: Svc.Capture.stage === "idle"

        transform: Translate { id: shift }

        ParallelAnimation {
            id: enter
            NumberAnimation {
                target: shift
                property: "y"
                from: 28
                to: 0
                duration: Colors.animShape
                easing.type: Easing.OutBack
                easing.overshoot: Colors.overshoot
            }
            NumberAnimation {
                target: content
                property: "opacity"
                from: 0
                to: 1
                duration: Colors.animNormal
            }
        }

        RectangularShadow {
            anchors.fill: card
            radius: card.radius
            blur: 24
            color: Colors.shadow
            offset.y: 4
        }

        Rectangle {
            id: card
            x: 20
            y: 16
            width: 300
            height: column.implicitHeight + 24
            radius: Colors.shapeSheet
            color: Colors.sheet

            HoverHandler {
                onHoveredChanged: Svc.Capture.cardHovered = hovered
            }

            Column {
                id: column
                x: 12
                y: 12
                width: parent.width - 24
                spacing: 10

                ClippingRectangle {
                    width: parent.width
                    height: 156
                    radius: Colors.shapeCard
                    color: Colors.card

                    Image {
                        id: preview
                        // Margen suficiente para que las esquinas no la recorten.
                        readonly property real inset: Math.max(6, Colors.shapeCard * 0.3)
                        readonly property real maxWidth: parent.width - inset * 2
                        readonly property real maxHeight: parent.height - inset * 2
                        anchors.centerIn: parent
                        // Una captura pequeña se enseña a su tamaño, sin ampliar.
                        width: Math.min(implicitWidth, maxWidth)
                        height: Math.min(implicitHeight, maxHeight)
                        source: root.visible && Svc.Capture.preview !== "" ? "file://"
                            + Svc.Capture.preview.split("/").map(encodeURIComponent).join("/") : ""
                        sourceSize: Qt.size(maxWidth * Screen.devicePixelRatio,
                            maxHeight * Screen.devicePixelRatio)
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                        cache: false
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: preview.status !== Image.Ready
                        text: "󰄀"
                        color: Colors.textOnCard
                        font.family: Colors.iconFont
                        font.pixelSize: 28
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Svc.Capture.openFile()
                    }
                }

                Item {
                    width: parent.width
                    height: Math.max(26, title.implicitHeight)

                    Text {
                        id: title
                        anchors.left: parent.left
                        anchors.leftMargin: 4
                        anchors.right: closeButton.left
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        text: Svc.Capture.cardTitle
                        color: Colors.textStrong
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeMd
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                    }

                    ExpressiveButton {
                        id: closeButton
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        implicitHeight: 26
                        icon: "󰅖"
                        iconPixelSize: 11
                        color: closeHover.hovered ? Colors.card : "transparent"
                        accessibleName: "Cerrar"
                        onClicked: Svc.Capture.closeCard()

                        HoverHandler { id: closeHover }
                    }
                }

                Row {
                    width: parent.width
                    spacing: 8

                    ExpressiveButton {
                        width: (parent.width - parent.spacing) / 2
                        tone: "accent"
                        icon: "󰏌"
                        text: "Abrir"
                        onClicked: Svc.Capture.openFile()
                    }

                    ExpressiveButton {
                        width: (parent.width - parent.spacing) / 2
                        icon: "󰉋"
                        text: "Carpeta"
                        onClicked: Svc.Capture.openFolder()
                    }
                }
            }
        }
    }
}
