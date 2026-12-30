import QtQuick
import Quickshell
import Quickshell.Io

// Ejecuta un script de estado de uno en uno: un Process en marcha ignora
// las órdenes nuevas, así que las seguidas esperan su turno.
Scope {
    id: root

    required property string script
    property var _pending: []

    signal finished()

    function run(args) {
        root._pending.push(args)
        root._next()
    }

    function _next() {
        if (action.running || root._pending.length === 0)
            return
        action.command = ["python3", root.script].concat(root._pending.shift())
        action.running = true
    }

    Process {
        id: action
        onExited: {
            root.finished()
            root._next()
        }
    }
}
