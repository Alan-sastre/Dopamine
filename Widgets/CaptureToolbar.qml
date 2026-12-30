import QtQuick
import "../Config"
import "../Services" as Svc
import "controls"

// Panel del selector de capturas: dice qué hacer ahora y reúne las opciones.
Rectangle {
    id: root

    readonly property bool video: Svc.Capture.video
    readonly property string scope: Svc.Capture.scope
    readonly property bool ready: Svc.Capture.chosen !== null
    readonly property string instruction: {
        if (root.video && !Svc.Recording.available)
            return "Para grabar, instala gpu-screen-recorder"
        if (root.ready)
            return "Listo para grabar " + Svc.Capture.chosen.label
        if (Svc.Capture.mode === "text") {
            return !Svc.Capture.readerAvailable ? "Para copiar texto, instala tesseract"
                : root.scope === "window" ? "Haz clic en la ventana para copiar su texto"
                : "Arrastra sobre el texto que quieres copiar"
        }
        const verb = root.video ? "grabar" : "capturar"
        return root.scope === "window" ? "Haz clic en la ventana que quieres " + verb
            : "Arrastra para marcar la zona que quieres " + verb
    }

    width: column.implicitWidth + 32
    height: column.implicitHeight + 28
    radius: Colors.shapeSheet
    color: Qt.rgba(Colors.sheet.r, Colors.sheet.g, Colors.sheet.b, 1)

    // Un clic entre dos botones no debe elegir lo que hay debajo.
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
    }

    component Divider: Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 1
        height: 22
        color: Colors.border
    }

    component Option: ExpressiveButton {
        anchors.verticalCenter: parent.verticalCenter
        implicitHeight: 40
        activeFocusOnTab: false
    }

    Column {
        id: column
        anchors.centerIn: parent
        spacing: 12

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.instruction
            color: Colors.textStrong
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeLg
            font.weight: Font.Medium
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 10

            Segmented {
                anchors.verticalCenter: parent.verticalCenter
                options: [
                    { value: "photo", label: "Foto" },
                    { value: "video", label: "Vídeo" },
                    { value: "text", label: "Texto" }
                ].filter(option => Svc.Capture.modes.includes(option.value))
                current: Svc.Capture.mode
                onSelected: value => Svc.Capture.setMode(value)
            }

            Divider {}

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6

                Option {
                    icon: "󰩬"
                    text: "Zona"
                    checked: root.scope === "region"
                    onClicked: Svc.Capture.setScope("region")
                }
                Option {
                    icon: "󰖯"
                    text: "Ventana"
                    checked: root.scope === "window"
                    onClicked: Svc.Capture.setScope("window")
                }
                Option {
                    icon: "󰍹"
                    text: "Pantalla"
                    checked: root.scope === "screen"
                    onClicked: Svc.Capture.setScope("screen")
                }
            }

            Divider { visible: root.video }

            Row {
                visible: root.video
                anchors.verticalCenter: parent.verticalCenter
                spacing: 14

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Sonido"
                        color: Colors.textOnCard
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                    }
                    Toggle {
                        anchors.verticalCenter: parent.verticalCenter
                        activeFocusOnTab: false
                        accessibleName: "Grabar el sonido del equipo"
                        checked: Settings.recordAudio
                        onToggled: value => Settings.recordAudio = value
                    }
                }

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Micrófono"
                        color: Colors.textOnCard
                        font.family: Colors.fontUi
                        font.pixelSize: Colors.fontSizeXs
                    }
                    Toggle {
                        anchors.verticalCenter: parent.verticalCenter
                        activeFocusOnTab: false
                        accessibleName: "Grabar el micrófono"
                        checked: Settings.recordMicrophone
                        onToggled: value => Settings.recordMicrophone = value
                    }
                }
            }

            Divider {}

            Option {
                visible: root.video
                enabled: root.ready && Svc.Recording.available
                tone: enabled ? "danger" : "neutral"
                icon: "󰑊"
                text: "Grabar"
                onClicked: Svc.Capture.record()
            }

            Option {
                text: "Cancelar"
                onClicked: Svc.Capture.cancel()
            }
        }
    }
}
