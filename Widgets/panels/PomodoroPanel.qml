import QtQuick
import QtQuick.Shapes
import "../../Config"
import "../../Services" as Svc
import "../controls"

// Temporizador Pomodoro y sus ajustes.
Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 12

    Segmented {
        width: parent.width
        stretch: true
        onCard: false
        options: [
            { value: "focus", label: "Enfoque" },
            { value: "short", label: "Corto" },
            { value: "long", label: "Largo" }
        ]
        current: Svc.Pomodoro.phase
        onSelected: value => Svc.Pomodoro.setPhase(value)
    }

    Item {
        width: parent.width
        height: 206

        Shape {
            anchors.centerIn: parent
            width: 196
            height: 196
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                fillColor: "transparent"
                strokeColor: Colors.card
                strokeWidth: 13

                PathAngleArc {
                    centerX: 98
                    centerY: 98
                    radiusX: 90
                    radiusY: 90
                    startAngle: -90
                    sweepAngle: 360
                }
            }

            ShapePath {
                fillColor: "transparent"
                strokeColor: Svc.Pomodoro.progress > 0 ? Colors.accent : "transparent"
                strokeWidth: 13
                capStyle: Settings.radius > 0 ? ShapePath.RoundCap : ShapePath.FlatCap

                PathAngleArc {
                    centerX: 98
                    centerY: 98
                    radiusX: 90
                    radiusY: 90
                    startAngle: -90
                    sweepAngle: 360 * Math.max(0, Math.min(1, Svc.Pomodoro.progress))
                }
            }
        }

        Column {
            anchors.centerIn: parent
            spacing: 1

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Svc.Pomodoro.timeText
                color: Colors.textStrong
                font.family: Colors.fontUi
                font.pixelSize: 42
                font.weight: Font.DemiBold
                font.features: { "tnum": 1 }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Svc.Pomodoro.completedFocus + (Svc.Pomodoro.completedFocus === 1
                    ? " completado" : " completados")
                color: Colors.textOnCard
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
            }
        }
    }

    Row {
        width: parent.width
        spacing: 8

        ExpressiveButton {
            id: reset
            implicitHeight: 48
            icon: "󰑓"
            iconPixelSize: 18
            accessibleName: "Reiniciar"
            onClicked: Svc.Pomodoro.reset()
        }

        ExpressiveButton {
            width: parent.width - reset.width - skip.width - parent.spacing * 2
            implicitHeight: 48
            tone: "accent"
            checked: Svc.Pomodoro.running
            icon: Svc.Pomodoro.running ? "󰏤" : "󰐊"
            iconPixelSize: 18
            text: Svc.Pomodoro.running ? "Pausar" : "Iniciar"
            onClicked: Svc.Pomodoro.toggle()
        }

        ExpressiveButton {
            id: skip
            implicitHeight: 48
            icon: "󰒭"
            iconPixelSize: 18
            accessibleName: "Saltar fase"
            onClicked: Svc.Pomodoro.skip()
        }
    }

    Column {
        width: parent.width
        spacing: 3

        Option {
            first: true
            label: "Enfoque"

            Stepper {
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                accessibleName: "enfoque"
                suffix: " min"
                from: 5
                to: 90
                value: Settings.pomodoroFocus
                onMoved: value => Settings.pomodoroFocus = value
            }
        }

        Option {
            label: "Descanso corto"

            Stepper {
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                accessibleName: "descanso corto"
                suffix: " min"
                from: 1
                to: 30
                value: Settings.pomodoroShort
                onMoved: value => Settings.pomodoroShort = value
            }
        }

        Option {
            label: "Descanso largo"

            Stepper {
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                accessibleName: "descanso largo"
                suffix: " min"
                from: 5
                to: 60
                value: Settings.pomodoroLong
                onMoved: value => Settings.pomodoroLong = value
            }
        }

        Option {
            label: "Descanso largo cada"

            Stepper {
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                accessibleName: "ciclos"
                suffix: "×"
                from: 2
                to: 8
                value: Settings.pomodoroInterval
                onMoved: value => Settings.pomodoroInterval = value
            }
        }

        Option {
            label: "Iniciar automáticamente"

            Toggle {
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                accessibleName: "Iniciar automáticamente"
                checked: Settings.pomodoroAutoStart
                onToggled: value => Settings.pomodoroAutoStart = value
            }
        }

        Option {
            last: true
            label: "Notificar al terminar"

            Toggle {
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                accessibleName: "Notificar al terminar"
                checked: Settings.pomodoroNotify
                onToggled: value => Settings.pomodoroNotify = value
            }
        }
    }

    component Option: GroupRow {
        id: option
        property string label: ""

        implicitHeight: 42
        interactive: false
        first: false
        last: false

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: option.label
            color: Colors.textStrong
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeXs
        }
    }
}
