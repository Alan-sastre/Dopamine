import QtQuick
import "../../Config"

// Tarjeta de ajustes. Las que van seguidas en una página se unen solas:
// esquinas grandes en los extremos del grupo y pequeñas entre ellas.
Rectangle {
    id: root

    readonly property bool groupable: true
    readonly property real topCorner: root.joined(-1) ? Colors.shapeInner : Colors.shapeCard
    readonly property real bottomCorner: root.joined(1) ? Colors.shapeInner : Colors.shapeCard

    function joined(delta) {
        const siblings = root.parent ? root.parent.children : []
        for (let i = 0; i < siblings.length; i++) {
            if (siblings[i] === root) {
                const other = siblings[i + delta]
                return other !== undefined && other.groupable === true
            }
        }
        return false
    }

    width: parent ? parent.width : 0
    color: Colors.card
    topLeftRadius: root.topCorner
    topRightRadius: root.topCorner
    bottomLeftRadius: root.bottomCorner
    bottomRightRadius: root.bottomCorner
}
