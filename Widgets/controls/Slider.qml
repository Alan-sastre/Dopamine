import QtQuick
import "../../Config"

// Slider de ajustes: convierte un rango con pasos al slider grueso común.
// El valor se mantiene enlazado desde fuera; al arrastrar se emite `moved`.
ThickSlider {
    id: root

    property real from: 0
    property real to: 100
    property real current: 0
    property real step: 1
    property int decimals: 0
    property string suffix: ""
    readonly property bool stretchInRow: true
    signal changed(real value)

    readonly property real span: Math.max(0.0001, root.to - root.from)

    implicitWidth: 240
    implicitHeight: 34
    track: Colors.control
    value: (root.current - root.from) / root.span
    valueText: root.current.toFixed(root.decimals) + root.suffix
    keyStep: Math.max(0.05, root.step / root.span)

    onMoved: ratio => {
        let next = root.from + ratio * root.span
        if (root.step > 0)
            next = Math.round(next / root.step) * root.step
        next = Math.max(root.from, Math.min(root.to, next))
        root.changed(Math.round(next * 1000) / 1000)
    }
}
