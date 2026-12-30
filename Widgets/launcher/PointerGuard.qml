import QtQuick

// Una fila que aparece bajo un ratón quieto también avisa de movimiento.
// `moved` recibe la posición en pantalla y dice si el puntero ha cambiado de
// sitio de verdad, para que ni el teclado ni una lista recién llegada pierdan
// su selección.
QtObject {
    property point last: Qt.point(-1, -1)

    function reset() { last = Qt.point(-1, -1) }

    function moved(position) {
        const changed = last.x >= 0 && (position.x !== last.x || position.y !== last.y)
        last = position
        return changed
    }
}
