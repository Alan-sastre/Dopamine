import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import "../Config"
import "../Services" as Svc

// Selector de capturas de un monitor: congela la imagen y deja elegir una zona,
// una ventana o la pantalla. La foto se guarda y el texto se copia al elegir; el
// vídeo espera a que se pulse «Grabar».
PanelWindow {
    id: root

    readonly property var monitor: Hyprland.monitorFor(root.screen)
    readonly property real ratio: root.monitor?.scale ?? 1
    readonly property bool selecting: Svc.Capture.stage === "selecting" && shot.hasContent
    readonly property bool focusedHere: Hyprland.focusedMonitor === root.monitor

    visible: Svc.Capture.selectorNeeded
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    // Sin foco hasta tener la imagen, para no cerrar antes un menú abierto.
    WlrLayershell.keyboardFocus: root.selecting && root.focusedHere
        ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.namespace: "dopamine-capture"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    onVisibleChanged: {
        pointer.dragging = false
        crop.width = 0
    }

    // ── Ventanas a la vista, de arriba abajo ─────────────────────
    readonly property var windows: {
        const info = root.monitor?.lastIpcObject
        const special = info?.specialWorkspace?.name ?? ""
        const normal = root.monitor?.activeWorkspace?.name ?? ""
        const level = data => (data.workspace.name === special ? 8 : 0)
            + (data.pinned ? 4 : 0) + (data.fullscreen ? 2 : 0) + (data.floating ? 1 : 0)
        return Hyprland.toplevels.values
            .map(window => window.lastIpcObject)
            .filter(data => data?.at && !data.hidden && data.monitor === root.monitor?.id
                && (data.pinned || data.workspace.name === normal
                    || data.workspace.name === special))
            .sort((a, b) => level(b) - level(a) || a.focusHistoryID - b.focusHistoryID)
            .map(data => root.clamp(data.at[0] - root.monitor.x, data.at[1] - root.monitor.y,
                data.at[0] - root.monitor.x + data.size[0],
                data.at[1] - root.monitor.y + data.size[1]))
            .filter(rect => rect.width > 0 && rect.height > 0)
    }

    function windowAt(x, y) {
        return root.windows.find(rect => x >= rect.x && y >= rect.y
            && x < rect.x + rect.width && y < rect.y + rect.height) ?? null
    }

    // Rectángulo alineado a píxeles reales y dentro del monitor. El tamaño en
    // unidades lógicas es entero: con escalas como 1,5 evita remuestrear.
    function clamp(x0, y0, x1, y1) {
        const span = (from, to, limit) => {
            const start = Math.max(0, Math.min(limit, from))
            const length = Math.round(Math.max(0, Math.min(limit, to) - start))
            const pixels = Math.round(length * root.ratio)
            const first = Math.min(Math.floor(start * root.ratio + 0.001),
                Math.round(limit * root.ratio) - pixels)
            return { start: first / root.ratio, length: pixels / root.ratio }
        }
        const h = span(x0, x1, root.width)
        const v = span(y0, y1, root.height)
        return Qt.rect(h.start, v.start, h.length, v.length)
    }

    readonly property rect target: {
        const chosen = Svc.Capture.chosen
        if (chosen !== null && !pointer.dragging) {
            return chosen.screen !== root.monitor?.name ? Qt.rect(0, 0, 0, 0)
                : chosen.area ?? Qt.rect(0, 0, root.width, root.height)
        }
        if (pointer.dragging) {
            // El punto que hay bajo el puntero también entra.
            return root.clamp(Math.min(pointer.startX, pointer.mouseX),
                Math.min(pointer.startY, pointer.mouseY),
                Math.max(pointer.startX, pointer.mouseX) + 1,
                Math.max(pointer.startY, pointer.mouseY) + 1)
        }
        return pointer.containsMouse && Svc.Capture.scope === "window"
            ? root.windowAt(pointer.mouseX, pointer.mouseY) ?? Qt.rect(0, 0, 0, 0)
            : Qt.rect(0, 0, 0, 0)
    }
    readonly property bool hasTarget: root.target.width > 0 && root.target.height > 0

    function capture(area) {
        if (Svc.Capture.video) {
            Svc.Capture.chosen = {
                screen: root.monitor.name,
                // El grabador usa las coordenadas globales del escritorio.
                target: Math.round(area.width) + "x" + Math.round(area.height)
                    + "+" + Math.round(root.monitor.x + area.x)
                    + "+" + Math.round(root.monitor.y + area.y),
                label: Math.round(area.width * root.ratio) + " × "
                    + Math.round(area.height * root.ratio),
                area: area
            }
            return
        }
        crop.x = area.x
        crop.y = area.y
        crop.width = area.width
        crop.height = area.height
        Svc.Capture.beginCrop()
        // Qt multiplica este tamaño por la escala del monitor.
        const size = Qt.size(Math.round(area.width), Math.round(area.height))
        const started = crop.grabToImage(result => {
            const path = Svc.Capture.temporaryPath()
            if (Svc.Capture.stage !== "saving")
                return
            if (result.saveToFile(path)) Svc.Capture.store(path)
            else Svc.Capture.fail("No se pudo guardar la captura")
        }, size)
        if (!started)
            Svc.Capture.fail("No se pudo capturar la pantalla")
    }

    Connections {
        target: Svc.Capture
        enabled: root.visible

        function onScreenChosen(name) {
            if (name === root.monitor?.name)
                root.capture(Qt.rect(0, 0, root.width, root.height))
        }
    }

    // ── Imagen congelada ─────────────────────────────────────────
    ScreencopyView {
        id: shot
        anchors.fill: parent
        captureSource: Svc.Capture.selectorNeeded ? root.screen : null
        live: false
        opacity: root.selecting ? 1 : 0
        onHasContentChanged: if (shot.hasContent) Svc.Capture.frozen()
    }

    // Copia exacta de la zona elegida; de aquí sale el archivo.
    Item {
        id: crop

        ShaderEffectSource {
            anchors.fill: parent
            sourceItem: crop.width > 0 ? shot : null
            sourceRect: Qt.rect(crop.x, crop.y, crop.width, crop.height)
            textureSize: Qt.size(Math.round(crop.width * root.ratio),
                Math.round(crop.height * root.ratio))
            smooth: false
        }
    }

    // ── Selección ────────────────────────────────────────────────
    Item {
        id: overlay
        anchors.fill: parent
        visible: root.selecting
        focus: true

        Keys.onEscapePressed: Svc.Capture.back()
        Keys.onReturnPressed: Svc.Capture.accept()
        Keys.onEnterPressed: Svc.Capture.accept()
        Keys.onTabPressed: Svc.Capture.nextMode()

        // Oscurece todo menos la zona elegida.
        Rectangle {
            width: parent.width
            height: root.hasTarget ? root.target.y : parent.height
            color: Colors.overlayDim
        }
        Rectangle {
            y: root.target.y + root.target.height
            width: parent.width
            height: root.hasTarget ? parent.height - y : 0
            color: Colors.overlayDim
        }
        Rectangle {
            y: root.target.y
            width: root.target.x
            height: root.target.height
            color: Colors.overlayDim
        }
        Rectangle {
            x: root.target.x + root.target.width
            y: root.target.y
            width: parent.width - x
            height: root.target.height
            color: Colors.overlayDim
        }

        Rectangle {
            visible: root.hasTarget
            x: Math.max(0, root.target.x - 2)
            y: Math.max(0, root.target.y - 2)
            width: Math.min(parent.width, root.target.x + root.target.width + 2) - x
            height: Math.min(parent.height, root.target.y + root.target.height + 2) - y
            color: "transparent"
            border.width: 2
            border.color: Svc.Capture.video ? Colors.red : Colors.accent
        }

        Rectangle {
            id: sizeTag
            readonly property real above: root.target.y - height - 8
            visible: root.hasTarget && Svc.Capture.chosen === null
            width: sizeText.implicitWidth + 20
            height: sizeText.implicitHeight + 10
            x: Math.max(8, Math.min(parent.width - width - 8,
                root.target.x + root.target.width - width))
            // Encima de la zona; si no cabe, dentro de ella.
            y: above >= 8 ? above : root.target.y + 10
            radius: Colors.pill(height)
            color: Colors.accent

            Text {
                id: sizeText
                anchors.centerIn: parent
                text: Math.round(root.target.width * root.ratio) + " × "
                    + Math.round(root.target.height * root.ratio)
                color: Colors.inkOn(Colors.accent)
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeSm
                font.weight: Font.Medium
            }
        }

        MouseArea {
            id: pointer
            property real startX: 0
            property real startY: 0
            property bool dragging: false

            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Svc.Capture.scope === "region" ? Qt.CrossCursor : Qt.PointingHandCursor

            onEntered: Svc.Capture.hoveredScreen = root.monitor?.name ?? ""
            onPressed: mouse => {
                if (mouse.button === Qt.RightButton) {
                    Svc.Capture.back()
                    return
                }
                pointer.startX = mouse.x
                pointer.startY = mouse.y
            }
            onPositionChanged: mouse => {
                // Unos pocos píxeles siguen siendo un clic.
                if ((mouse.buttons & Qt.LeftButton) && !pointer.dragging)
                    pointer.dragging = Math.max(Math.abs(mouse.x - pointer.startX),
                        Math.abs(mouse.y - pointer.startY)) >= 6
            }
            onReleased: mouse => {
                if (mouse.button !== Qt.LeftButton || !root.selecting)
                    return
                // Arrastrar siempre elige una zona; el clic, según el modo.
                if (pointer.dragging) {
                    // Copia: root.target cambia en cuanto termina el arrastre.
                    const area = Qt.rect(root.target.x, root.target.y,
                        root.target.width, root.target.height)
                    pointer.dragging = false
                    Svc.Capture.scope = "region"
                    root.capture(area)
                } else if (Svc.Capture.scope === "window") {
                    const area = root.windowAt(mouse.x, mouse.y)
                    if (area !== null) root.capture(area)
                } else if (Svc.Capture.scope === "screen") {
                    Svc.Capture.markScreen(root.monitor.name)
                }
            }
            onCanceled: pointer.dragging = false
        }

        // Por encima de la zona de arrastre, para que reciba sus clics.
        CaptureToolbar {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 40
            opacity: pointer.dragging ? 0 : 1
            Behavior on opacity { NumberAnimation { duration: Colors.animFast } }
        }
    }
}
