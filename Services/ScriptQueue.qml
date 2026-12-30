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

    // El texto privado va en `input`, por la entrada estándar: en los
    // argumentos se vería en la lista de procesos.
    function run(args, input = "") {
        root._pending.push({ args: args, input: input })
        root._next()
    }

    function _next() {
        if (action.running || root._pending.length === 0)
            return
        const next = root._pending.shift()
        action.input = next.input
        action.stdinEnabled = true
        action.command = ["python3", root.script].concat(next.args)
        action.running = true
    }

    Process {
        id: action
        property string input: ""
        onStarted: {
            action.write(action.input)
            action.input = ""
            action.stdinEnabled = false
        }
        onExited: {
            root.finished()
            root._next()
        }
    }
}
