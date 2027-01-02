import QtQuick
import "../Config"
import "../Services" as Svc

// Barras del selector de capturas: qué se captura y, con una foto marcada, las
// herramientas para dibujar encima. El selector las pega al borde de la zona.
Item {
    id: root

    readonly property bool video: Svc.Capture.video
    readonly property bool editing: Svc.Capture.editing
    readonly property string scope: Svc.Capture.scope
    readonly property bool ready: Svc.Capture.chosen !== null
    readonly property real gap: 6
    // Las barras tapan la zona: se ofrece cambiarlas de lado.
    property bool covering: false
    // Pegadas arriba: el rótulo va por debajo.
    property bool atTop: false
    property bool paletteOpen: false
    signal flipRequested()

    readonly property var tools: [
        { tool: "adjust", key: "A", icon: "󰆾", label: "Mover o estirar la zona" },
        { tool: "arrow", key: "F", icon: "󰁜", label: "Flecha" },
        { tool: "box", key: "R", icon: "󰝣", label: "Recuadro" },
        { tool: "text", key: "T", icon: "󰊄", label: "Texto: haz clic, escribe y pulsa Enter" },
        { tool: "hide", key: "O", icon: "󰈉", label: "Ocultar datos con un bloque opaco" }
    ]

    readonly property string instruction: {
        if (root.ready) return ""
        if (root.video && !Svc.Recording.available)
            return "Para grabar, instala gpu-screen-recorder"
        if (Svc.Capture.mode === "text" && !Svc.Capture.readerAvailable)
            return "Para copiar texto, instala tesseract"
        const verb = root.video ? "grabarla" : Svc.Capture.mode === "text" ? "copiar su texto"
            : "capturarla"
        return root.scope === "window" ? "Haz clic en una ventana para " + verb
            : "Arrastra sobre una zona para " + verb
    }

    // Botón bajo el ratón: su nombre sale en el rótulo.
    readonly property var hoveredButton: {
        const buttons = [...toolRow.children, ...optionRow.children]
        return buttons.find(item => item.visible && item.hovered === true) ?? null
    }

    // Atajos de una letra, solo con una foto marcada. Devuelve si la usó.
    function press(letter) {
        if (!root.editing) return false
        const match = root.tools.find(item => item.key === letter)
        if (match) Svc.Capture.tool = match.tool
        else if (letter === "C") root.paletteOpen = !root.paletteOpen
        else if (letter === "Z") Svc.Capture.undoMark()
        else return false
        return true
    }

    width: Math.max(toolBar.visible ? toolBar.width : 0, optionBar.width)
    height: optionBar.height + (toolBar.visible ? toolBar.height + root.gap : 0)

    Connections {
        target: Svc.Capture
        function onToolChanged() { root.paletteOpen = false }
        function onChosenChanged() { if (Svc.Capture.chosen === null) root.paletteOpen = false }
    }

    component Bar: Rectangle {
        anchors.right: parent.right
        height: 44
        radius: Colors.shapeActive
        color: Qt.rgba(Colors.sheet.r, Colors.sheet.g, Colors.sheet.b, 1)
        border.width: 1
        border.color: Colors.control

        // Un clic entre dos botones no debe elegir lo que hay debajo.
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
        }
    }

    component Divider: Rectangle {
        anchors.verticalCenter: parent?.verticalCenter
        width: 1
        height: 20
        color: Colors.control
    }

    // ── Dibujar y terminar ───────────────────────────────────────
    Bar {
        id: toolBar
        visible: root.editing
        width: toolRow.implicitWidth + 10

        Row {
            id: toolRow
            anchors.centerIn: parent
            spacing: 2

            CaptureButton {
                key: "C"
                icon: "󰏘"
                label: "Color de los dibujos"

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 2
                    width: parent.width - 16
                    height: 3
                    radius: 1.5
                    color: Svc.Capture.ink
                }
                onClicked: root.paletteOpen = !root.paletteOpen
            }

            Repeater {
                model: root.tools
                delegate: CaptureButton {
                    required property var modelData
                    key: modelData.key
                    icon: modelData.icon
                    label: modelData.label
                    checked: Svc.Capture.tool === modelData.tool
                    onClicked: Svc.Capture.tool = modelData.tool
                }
            }

            CaptureButton {
                key: "Z"
                icon: "󰕌"
                label: "Deshacer el último dibujo"
                available: Svc.Capture.marks.length > 0
                onClicked: Svc.Capture.undoMark()
            }
            Divider {}
            CaptureButton {
                icon: "󰅖"
                label: "Cancelar"
                onClicked: Svc.Capture.cancel()
            }
            CaptureButton {
                icon: "󰆏"
                label: "Copiar sin guardar (Ctrl + C)"
                onClicked: Svc.Capture.finishPhoto("copy")
            }
            CaptureButton {
                icon: "󰄬"
                tone: "accent"
                label: "Guardar y copiar (Enter)"
                onClicked: Svc.Capture.finishPhoto("store")
            }
        }
    }

    // ── Qué se captura ───────────────────────────────────────────
    Bar {
        id: optionBar
        anchors.bottom: parent.bottom
        width: optionRow.implicitWidth + 10

        Row {
            id: optionRow
            anchors.centerIn: parent
            spacing: 2

            Repeater {
                model: [
                    { mode: "photo", icon: "󰄀", label: "Foto" },
                    { mode: "video", icon: "󰕧", label: "Vídeo" },
                    { mode: "text", icon: "󱄽", label: "Copiar el texto de la imagen" }
                ].filter(item => Svc.Capture.modes.includes(item.mode))
                delegate: CaptureButton {
                    required property var modelData
                    icon: modelData.icon
                    label: modelData.label
                    checked: Svc.Capture.mode === modelData.mode
                    onClicked: if (!checked) Svc.Capture.setMode(modelData.mode)
                }
            }
            Divider {}
            CaptureButton {
                icon: "󰩬"
                label: root.ready ? "Marcar otra zona" : "Marcar una zona"
                checked: root.scope === "region"
                onClicked: Svc.Capture.setScope("region")
            }
            CaptureButton {
                icon: "󰖯"
                label: "Elegir una ventana"
                checked: root.scope === "window"
                onClicked: Svc.Capture.setScope("window")
            }
            CaptureButton {
                icon: "󰍹"
                label: root.ready ? "Pantalla entera" : "Pantalla entera (Enter)"
                checked: root.scope === "screen"
                onClicked: Svc.Capture.setScope("screen")
            }

            Divider { visible: root.video }
            CaptureButton {
                visible: root.video
                icon: Settings.recordAudio ? "󰕾" : "󰖁"
                label: Settings.recordAudio ? "Sonido del equipo: sí" : "Sonido del equipo: no"
                onClicked: Settings.recordAudio = !Settings.recordAudio
            }
            CaptureButton {
                visible: root.video
                icon: Settings.recordMicrophone ? "󰍬" : "󰍭"
                label: Settings.recordMicrophone ? "Micrófono: sí" : "Micrófono: no"
                onClicked: Settings.recordMicrophone = !Settings.recordMicrophone
            }
            CaptureButton {
                visible: root.video
                icon: "󰑊"
                tone: "danger"
                available: root.ready && Svc.Recording.available
                label: !Svc.Recording.available ? "Para grabar, instala gpu-screen-recorder"
                    : root.ready ? "Empezar a grabar (Enter)" : "Elige antes qué grabar"
                onClicked: Svc.Capture.record()
            }

            Divider { visible: root.covering || !root.editing }
            CaptureButton {
                visible: root.covering
                icon: root.atTop ? "󰁅" : "󰁝"
                label: root.atTop ? "Bajar las barras" : "Subir las barras"
                onClicked: root.flipRequested()
            }
            CaptureButton {
                visible: !root.editing
                icon: "󰅖"
                label: "Cancelar (Esc)"
                onClicked: Svc.Capture.cancel()
            }
        }
    }

    // ── Rótulo o paleta ─────────────────────────────────────────
    Rectangle {
        id: note
        readonly property string text: root.hoveredButton?.label ?? root.instruction
        readonly property Item subject: root.hoveredButton
        readonly property real center: {
            if (!note.subject) return root.width / 2
            const row = note.subject.parent
            return (row === toolRow ? toolBar.x : optionBar.x) + row.x
                + note.subject.x + note.subject.width / 2
        }

        visible: root.paletteOpen || note.text !== ""
        width: (root.paletteOpen ? palette.implicitWidth : noteText.implicitWidth) + 24
        height: root.paletteOpen ? optionBar.height : 30
        // La paleta cabe junto a la barra de abajo, al pie de su botón; el rótulo
        // va fuera, sin salirse por los lados de la pantalla.
        x: root.paletteOpen ? 0 : Math.max(8 - root.x, Math.min((root.parent?.width ?? 0) - root.x - width - 8,
            note.center - width / 2))
        y: root.paletteOpen ? optionBar.y : root.atTop ? root.height + 8 : -height - 8
        radius: Colors.shapePressed
        color: Qt.rgba(Colors.sheet.r, Colors.sheet.g, Colors.sheet.b, 1)
        border.width: 1
        border.color: Colors.control

        MouseArea {
            anchors.fill: parent
            enabled: root.paletteOpen
            hoverEnabled: true
        }

        Text {
            id: noteText
            visible: !root.paletteOpen
            anchors.centerIn: parent
            text: note.text
            color: Colors.textStrong
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeSm
        }

        Row {
            id: palette
            visible: root.paletteOpen
            anchors.centerIn: parent
            spacing: 6

            Repeater {
                model: Svc.Capture.inks
                delegate: Rectangle {
                    id: swatch
                    required property var modelData

                    width: 28
                    height: 28
                    radius: 14
                    color: "transparent"
                    border.width: Svc.Capture.ink === modelData.value ? 2 : 0
                    border.color: Colors.textStrong

                    Accessible.role: Accessible.RadioButton
                    Accessible.name: modelData.name
                    Accessible.checked: Svc.Capture.ink === modelData.value
                    Accessible.onPressAction: swatch.choose()

                    function choose() {
                        Svc.Capture.ink = swatch.modelData.value
                        root.paletteOpen = false
                    }

                    Rectangle {
                        anchors.centerIn: parent
                        width: 20
                        height: 20
                        radius: 10
                        color: swatch.modelData.value
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: swatch.choose()
                    }
                }
            }
        }
    }
}
