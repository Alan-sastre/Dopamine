import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import "../Config"
import "../Services" as Svc

// Selector de capturas de un monitor: congela la imagen y deja elegir una zona,
// una ventana o la pantalla. El texto se copia al elegir; la foto y el vídeo quedan
// marcados para ajustarlos, y en la foto además se puede dibujar encima.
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
        pointer.reset()
        typing.visible = false
        bars.flipped = false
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
    // La zona marcada está en este monitor.
    readonly property bool chosenHere: Svc.Capture.chosen !== null
        && Svc.Capture.chosen.screen === root.monitor?.name
    readonly property bool drawing: root.chosenHere && Svc.Capture.editing
        && Svc.Capture.tool !== "adjust"

    function choose(area) {
        if (Svc.Capture.mode === "text") root.capture(area)
        else root.mark(area)
    }

    function mark(area) {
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
    }

    // Qué bordes de la zona marcada se agarran en ese punto; en el interior,
    // todos, que es moverla. Con la pantalla entera el interior no se agarra.
    function gripAt(x, y) {
        if (!root.chosenHere || Svc.Capture.tool !== "adjust") return null
        const area = root.target
        const reach = 12
        if (x < area.x - reach || x > area.x + area.width + reach
                || y < area.y - reach || y > area.y + area.height + reach) return null
        const near = (value, start, length) => {
            const first = Math.abs(value - start), last = Math.abs(value - start - length)
            return Math.min(first, last) > reach ? 0 : first <= last ? -1 : 1
        }
        const h = near(x, area.x, area.width)
        const v = near(y, area.y, area.height)
        if (h === 0 && v === 0)
            return area.width >= root.width && area.height >= root.height ? null
                : { h: 0, v: 0, move: true }
        return { h: h, v: v, move: false }
    }

    function dragGrip(grip, from, dx, dy) {
        if (grip.move) {
            const x = Math.max(0, Math.min(root.width - from.width, from.x + dx))
            const y = Math.max(0, Math.min(root.height - from.height, from.y + dy))
            root.mark(root.clamp(x, y, x + from.width, y + from.height))
            return
        }
        const least = 16
        let x0 = from.x, y0 = from.y, x1 = x0 + from.width, y1 = y0 + from.height
        if (grip.h < 0) x0 = Math.min(x0 + dx, x1 - least)
        if (grip.h > 0) x1 = Math.max(x1 + dx, x0 + least)
        if (grip.v < 0) y0 = Math.min(y0 + dy, y1 - least)
        if (grip.v > 0) y1 = Math.max(y1 + dy, y0 + least)
        root.mark(root.clamp(x0, y0, x1, y1))
    }

    function startText(x, y) {
        root.commitText()
        typing.x = x
        typing.y = y - typing.height / 2
        typing.text = ""
        typing.visible = true
        typing.forceActiveFocus()
    }

    function commitText() {
        if (!typing.visible) return
        typing.visible = false
        overlay.forceActiveFocus()
        if (typing.text.trim() !== "")
            Svc.Capture.addMark({ kind: "text", text: typing.text.trim(), color: typing.color,
                x0: typing.x, y0: typing.y, x1: typing.x, y1: typing.y })
    }

    function capture(area) {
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
        function onPhotoRequested() {
            if (!root.chosenHere) return
            root.commitText()
            root.capture(Qt.rect(root.target.x, root.target.y,
                root.target.width, root.target.height))
        }
        function onToolChanged() { root.commitText() }
        // Con la zona se van también los textos a medias.
        function onChosenChanged() { if (!root.chosenHere) typing.visible = false }
    }

    // ── Imagen congelada ─────────────────────────────────────────
    // Con los dibujos encima: de aquí sale el recorte.
    Item {
        id: scene
        anchors.fill: parent
        opacity: root.selecting ? 1 : 0

        ScreencopyView {
            id: shot
            anchors.fill: parent
            captureSource: Svc.Capture.selectorNeeded ? root.screen : null
            live: false
            onHasContentChanged: if (shot.hasContent) Svc.Capture.frozen()
        }

        Repeater {
            model: root.chosenHere ? Svc.Capture.marks : []
            delegate: CaptureMark {
                required property var modelData
                mark: modelData
            }
        }

        CaptureMark {
            visible: pointer.draft !== null
            mark: pointer.draft
        }
    }

    // Copia exacta de la zona elegida; de aquí sale el archivo.
    Item {
        id: crop

        ShaderEffectSource {
            anchors.fill: parent
            sourceItem: crop.width > 0 ? scene : null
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
        Keys.onTabPressed: if (!Svc.Capture.editing) Svc.Capture.nextMode()
        Keys.onPressed: event => {
            if (!Svc.Capture.editing) return
            if (!(event.modifiers & Qt.ControlModifier)) {
                event.accepted = bars.press(event.text.toUpperCase())
                return
            }
            if (event.key === Qt.Key_Z) Svc.Capture.undoMark()
            else if (event.key === Qt.Key_C) Svc.Capture.finishPhoto("copy")
            else return
            event.accepted = true
        }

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

        // Tiradores para estirar la zona marcada.
        Repeater {
            model: root.chosenHere && Svc.Capture.tool === "adjust" ? [
                [0, 0], [0.5, 0], [1, 0], [0, 0.5], [1, 0.5], [0, 1], [0.5, 1], [1, 1]] : []

            delegate: Rectangle {
                required property var modelData
                x: Math.max(0, Math.min(overlay.width - width,
                    root.target.x + root.target.width * modelData[0] - width / 2))
                y: Math.max(0, Math.min(overlay.height - height,
                    root.target.y + root.target.height * modelData[1] - height / 2))
                width: 14
                height: 14
                radius: 7
                color: Svc.Capture.video ? Colors.red : Colors.accent
                border.width: 2
                border.color: Colors.inkOn(color)
            }
        }

        Rectangle {
            id: sizeTag
            readonly property real above: root.target.y - height - 8
            visible: root.hasTarget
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
            // Se está marcando una zona nueva.
            property bool dragging: false
            // Bordes que se arrastran y zona de la que se partió.
            property var grip: null
            property rect origin
            // Dibujo a medias.
            property var draft: null
            readonly property bool busy: dragging || draft !== null || pressed && grip !== null

            function reset() {
                dragging = false
                grip = null
                draft = null
            }

            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: {
                if (root.drawing)
                    return Svc.Capture.tool === "text" ? Qt.IBeamCursor : Qt.CrossCursor
                const hold = pointer.pressed ? pointer.grip
                    : root.gripAt(pointer.mouseX, pointer.mouseY)
                if (hold)
                    return hold.move ? Qt.SizeAllCursor
                        : hold.h === 0 ? Qt.SizeVerCursor
                        : hold.v === 0 ? Qt.SizeHorCursor
                        : hold.h === hold.v ? Qt.SizeFDiagCursor : Qt.SizeBDiagCursor
                return Svc.Capture.scope === "window" ? Qt.PointingHandCursor : Qt.CrossCursor
            }

            onEntered: Svc.Capture.hoveredScreen = root.monitor?.name ?? ""
            onPressed: mouse => {
                if (mouse.button === Qt.RightButton) {
                    Svc.Capture.back()
                    return
                }
                pointer.startX = mouse.x
                pointer.startY = mouse.y
                if (root.drawing) {
                    if (Svc.Capture.tool === "text") root.startText(mouse.x, mouse.y)
                    return
                }
                pointer.grip = root.gripAt(mouse.x, mouse.y)
                pointer.origin = Qt.rect(root.target.x, root.target.y,
                    root.target.width, root.target.height)
            }
            onPositionChanged: mouse => {
                if (!(mouse.buttons & Qt.LeftButton)) return
                const dx = mouse.x - pointer.startX, dy = mouse.y - pointer.startY
                // Unos pocos píxeles siguen siendo un clic.
                const moved = Math.max(Math.abs(dx), Math.abs(dy)) >= 6
                if (root.drawing) {
                    if (Svc.Capture.tool !== "text" && (moved || pointer.draft !== null))
                        pointer.draft = { kind: Svc.Capture.tool, color: Svc.Capture.ink,
                            x0: pointer.startX, y0: pointer.startY, x1: mouse.x, y1: mouse.y }
                } else if (pointer.grip !== null) {
                    root.dragGrip(pointer.grip, pointer.origin, dx, dy)
                } else if (moved) {
                    pointer.dragging = true
                }
            }
            onReleased: mouse => {
                if (mouse.button !== Qt.LeftButton || !root.selecting)
                    return
                // Arrastrar siempre elige una zona; el clic, según el modo.
                if (root.drawing || pointer.draft !== null) {
                    if (pointer.draft !== null) Svc.Capture.addMark(pointer.draft)
                    pointer.draft = null
                } else if (pointer.grip !== null) {
                    pointer.grip = null
                } else if (pointer.dragging) {
                    // Copia: root.target cambia en cuanto termina el arrastre.
                    const area = Qt.rect(root.target.x, root.target.y,
                        root.target.width, root.target.height)
                    pointer.dragging = false
                    Svc.Capture.scope = "region"
                    root.choose(area)
                } else if (Svc.Capture.scope === "window") {
                    const area = root.windowAt(mouse.x, mouse.y)
                    if (area !== null) root.choose(area)
                } else if (Svc.Capture.scope === "screen") {
                    Svc.Capture.markScreen(root.monitor.name)
                }
            }
            onCanceled: pointer.reset()
        }

        // Texto que se está escribiendo; al acabar pasa a ser un dibujo más.
        TextInput {
            id: typing
            visible: false
            color: Svc.Capture.ink
            font.family: Colors.fontUi
            font.pixelSize: 24
            font.weight: Font.Bold
            Accessible.role: Accessible.EditableText
            Accessible.name: "Texto sobre la captura"
            // Aquí y no en onAccepted: el mismo Enter guardaría la foto.
            Keys.onReturnPressed: root.commitText()
            Keys.onEnterPressed: root.commitText()
            Keys.onEscapePressed: {
                typing.text = ""
                root.commitText()
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: -6
                anchors.rightMargin: -14
                z: -1
                radius: 6
                color: Qt.rgba(0, 0, 0, 0.55)
                border.width: 1
                border.color: typing.color
            }
        }

        // Por encima de la zona de arrastre, para que reciba sus clics.
        CaptureBar {
            id: bars
            property bool flipped: false
            readonly property real below: root.target.y + root.target.height + 12
            // Por encima hay que dejar sitio a la etiqueta del tamaño.
            readonly property real above: root.target.y - height - 48
            readonly property bool fitsBelow: below + height <= overlay.height - 12
            readonly property bool fitsAbove: above >= 12

            // Con algo marcado, solo en su monitor y pegadas a la zona.
            visible: Svc.Capture.chosen === null || root.chosenHere
            covering: root.chosenHere && !fitsBelow && !fitsAbove
            atTop: covering ? flipped : root.chosenHere && fitsBelow
            x: root.chosenHere && !covering
                ? Math.max(12, Math.min(overlay.width - width - 12,
                    root.target.x + root.target.width - width))
                : Math.round((overlay.width - width) / 2)
            y: root.chosenHere && !covering ? (fitsBelow ? below : above)
                : covering && flipped ? 48 : overlay.height - height - 40
            onFlipRequested: flipped = !flipped
            opacity: pointer.busy ? 0 : 1
            Behavior on opacity { NumberAnimation { duration: Colors.animFast } }
        }
    }
}
