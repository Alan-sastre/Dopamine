import QtQuick
import "../../Config"

// Ilustración en vivo de la barra y la isla. Refleja estilo, posición,
// dimensiones, opacidad, radio, tema y opacidad de los menús.
Item {
    id: root

    implicitHeight: 190
    width: parent ? parent.width : 0

    Rectangle {
        anchors.fill: parent
        radius: Colors.radius
        color: Colors.overlay
        border.width: 1
        border.color: Colors.border
        opacity: 0.9
    }

    Text {
        id: caption
        x: 16
        y: 12
        text: "VISTA PREVIA EN VIVO"
        color: Colors.textMuted
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
        font.weight: Font.DemiBold
        font.letterSpacing: 1.2
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: caption.verticalCenter
        text: Settings.barStyle === "integrated" ? "Integrada"
            : Settings.barStyle === "capsule" ? "Cápsula" : "Flotante"
        color: Colors.textSubtle
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
    }

    Rectangle {
        id: stage
        anchors {
            top: caption.bottom
            topMargin: 10
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            leftMargin: 14
            rightMargin: 14
            bottomMargin: 14
        }
        radius: Math.max(8, Colors.radiusSm)
        color: Colors.bgAlt
        clip: true

        // Fondo simulado para que se aprecie la transparencia real.
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(Colors.accent.r, Colors.accent.g, Colors.accent.b, 0.16) }
                GradientStop { position: 0.55; color: Colors.bgAlt }
                GradientStop { position: 1.0; color: Qt.rgba(Colors.accentAlt.r, Colors.accentAlt.g, Colors.accentAlt.b, 0.12) }
            }
        }

        readonly property bool atTop: Settings.barPosition !== "bottom"
        readonly property bool integrated: Settings.barStyle === "integrated"
        readonly property bool capsule: Settings.barStyle === "capsule"
        readonly property int barHeight: Math.max(16, Math.min(34, Settings.barHeight * 0.62))
        readonly property int sideMargin: integrated ? 0 : Math.max(8, Math.min(28, Settings.effectiveBarMarginX + 10))
        readonly property int barRadius: integrated ? 0
            : capsule ? barHeight / 2
            : Math.max(2, Math.min(14, Math.round(Settings.barRadius * 0.7)))

        Rectangle {
            id: miniBar
            x: stage.sideMargin
            y: stage.atTop ? Math.max(6, Settings.effectiveBarMarginY + 4)
                : stage.height - height - Math.max(6, Settings.effectiveBarMarginY + 4)
            width: stage.width - stage.sideMargin * 2
            height: stage.barHeight
            radius: stage.barRadius
            color: Qt.rgba(Colors.bg.r, Colors.bg.g, Colors.bg.b,
                Math.max(0.35, Math.min(1, Settings.barOpacity + 0.25)))
            border.width: Settings.barBorderWidth > 0 ? 1 : 0
            border.color: Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.7)
        }

        // Módulos simulados dentro de la barra.
        Row {
            x: miniBar.x + 10
            anchors.verticalCenter: miniBar.verticalCenter
            spacing: 4

            Repeater {
                model: 3

                Rectangle {
                    width: 5
                    height: 5
                    radius: 2.5
                    color: index === 0 ? Colors.accent : Colors.textSubtle
                }
            }

            Rectangle {
                width: 12
                height: 4
                radius: 2
                color: Colors.textSubtle
            }
        }

        Rectangle {
            width: Math.max(50, miniBar.width * 0.20)
            height: Math.max(10, miniBar.height - 8)
            radius: height / 2
            color: Colors.surface
            anchors.centerIn: miniBar

            Text {
                anchors.centerIn: parent
                text: root.clockText
                color: Colors.text
                font.family: Colors.fontFamily
                font.pixelSize: Math.max(6, Math.min(11, height - 3))
            }
        }

        Row {
            x: miniBar.x + miniBar.width - width - 10
            anchors.verticalCenter: miniBar.verticalCenter
            spacing: 5

            Rectangle {
                width: 14
                height: 3
                radius: 1.5
                color: Colors.accent
            }

            Rectangle {
                width: 7
                height: 7
                radius: 1
                color: Colors.textMuted
            }
        }

        // Mini isla / menú, para previsualizar radio y opacidad.
        Rectangle {
            id: miniIsland
            visible: Settings.islandEnabled
            width: Math.min(150, stage.width * 0.44)
            height: 58
            radius: Math.max(10, Math.min(18, Colors.radiusLg * 0.65))
            color: Colors.menuSurface
            border.width: 1
            border.color: Qt.rgba(Colors.border.r, Colors.border.g, Colors.border.b, 0.5)
            anchors.horizontalCenter: parent.horizontalCenter
            y: stage.atTop ? miniBar.y + miniBar.height + 6
                : miniBar.y - height - 6

            Column {
                anchors.centerIn: parent
                spacing: 4

                Rectangle { width: 70; height: 5; radius: 2; color: Colors.text }
                Rectangle { width: 96; height: 4; radius: 2; color: Colors.textMuted }
                Rectangle { width: 54; height: 12; radius: 4; color: Colors.accent; opacity: 0.8 }
            }
        }
    }

    property string clockText: ""

    function refreshClock() {
        const d = new Date()
        if (Settings.clock24h) {
            root.clockText = ("0" + d.getHours()).slice(-2) + ":" + ("0" + d.getMinutes()).slice(-2)
        } else {
            let h = d.getHours() % 12
            if (h === 0) h = 12
            root.clockText = h + ":" + ("0" + d.getMinutes()).slice(-2)
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: root.refreshClock()
    }

    Component.onCompleted: root.refreshClock()
}
