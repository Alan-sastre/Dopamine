import QtQuick
import "../../Config"

// Campo de texto en píldora con icono, texto de ayuda y botón de limpiar.
Rectangle {
    id: root

    property alias text: input.text
    property alias font: input.font
    property alias echoMode: input.echoMode
    property string placeholder: ""
    property string icon: ""
    property string accessibleName: root.placeholder
    signal accepted()
    signal escaped()
    signal stepped(int delta)
    // Izquierda y derecha con el campo vacío, cuando no hay texto que recorrer.
    signal sideStepped(int delta)
    // Ctrl + Enter, retroceso con el campo vacío y, si se pide, Tab.
    signal alternateAccepted()
    signal erased()
    signal tabbed(int delta)
    property bool capturesTab: false
    // Izquierda y derecha mueven la selección también con texto escrito.
    property bool capturesSides: false

    function focusInput() { input.forceActiveFocus() }

    function handleEnter(event) {
        if (event.modifiers & Qt.ControlModifier) root.alternateAccepted()
        else event.accepted = false
    }

    implicitHeight: 40
    height: implicitHeight
    radius: input.activeFocus ? Math.min(Colors.shapeActive, height / 2) : Colors.pill(height)
    color: Colors.card
    border.width: input.activeFocus ? 2 : 0
    border.color: Colors.accent

    Behavior on radius {
        NumberAnimation {
            duration: Colors.animShape
            easing.type: Easing.OutBack
            easing.overshoot: Colors.overshoot
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.IBeamCursor
        onClicked: input.forceActiveFocus()
    }

    Text {
        id: glyph
        x: 15
        visible: root.icon !== ""
        width: visible ? 20 : 0
        anchors.verticalCenter: parent.verticalCenter
        text: root.icon
        color: input.activeFocus ? Colors.accent : Colors.textOnCard
        font.family: Colors.iconFont
        font.pixelSize: Math.round(input.font.pixelSize * 1.25)
    }

    TextInput {
        id: input
        anchors.left: glyph.right
        anchors.leftMargin: glyph.visible ? 9 : 1
        anchors.right: clear.left
        anchors.rightMargin: 6
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        verticalAlignment: TextInput.AlignVCenter
        color: Colors.textStrong
        selectionColor: Colors.accent
        selectedTextColor: Colors.inkOn(Colors.accent)
        selectByMouse: true
        clip: true
        activeFocusOnTab: true
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeSm
        Accessible.role: Accessible.EditableText
        Accessible.name: root.accessibleName

        onAccepted: root.accepted()
        Keys.onEscapePressed: root.escaped()
        Keys.onDownPressed: root.stepped(1)
        Keys.onUpPressed: root.stepped(-1)
        Keys.onReturnPressed: event => root.handleEnter(event)
        Keys.onEnterPressed: event => root.handleEnter(event)
        Keys.onTabPressed: event => {
            if (root.capturesTab) root.tabbed(1)
            else event.accepted = false
        }
        Keys.onBacktabPressed: event => {
            if (root.capturesTab) root.tabbed(-1)
            else event.accepted = false
        }
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Backspace && input.text === "" && !event.isAutoRepeat)
                root.erased()
        }
        Keys.onLeftPressed: event => {
            if (input.text === "" || root.capturesSides) root.sideStepped(-1)
            else event.accepted = false
        }
        Keys.onRightPressed: event => {
            if (input.text === "" || root.capturesSides) root.sideStepped(1)
            else event.accepted = false
        }

        Text {
            anchors.fill: parent
            verticalAlignment: Text.AlignVCenter
            visible: input.text.length === 0
            text: root.placeholder
            color: Colors.textOnCard
            font: input.font
            elide: Text.ElideRight
        }
    }

    ExpressiveButton {
        id: clear
        anchors.right: parent.right
        anchors.rightMargin: (root.height - height) / 2
        anchors.verticalCenter: parent.verticalCenter
        visible: input.text.length > 0
        implicitHeight: Math.min(30, root.height - 10)
        onCard: true
        icon: "󰅖"
        iconPixelSize: 11
        accessibleName: "Borrar texto"
        onClicked: {
            input.text = ""
            input.forceActiveFocus()
        }
    }
}
