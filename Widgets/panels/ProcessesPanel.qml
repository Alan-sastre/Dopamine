import QtQuick
import QtQuick.Controls
import "../../Config"
import "../../Services" as Svc
import "../controls"

// Administrador de procesos: buscar, ordenar y finalizar.
Column {
    id: procRoot

    width: parent ? parent.width : 0
    spacing: 12

    property string query: ""
    property string sortKey: "cpu"
    property bool sortDesc: true
    property int selectedPid: -1

    readonly property var selected: {
        if (procRoot.selectedPid <= 0)
            return null
        for (const item of Svc.Processes.items) {
            if (item.pid === procRoot.selectedPid)
                return item
        }
        return null
    }

    readonly property var rows: {
        const q = procRoot.query.trim().toLowerCase()
        let list = Svc.Processes.items.slice()
        if (q.length > 0) {
            list = list.filter(item =>
                item.name.toLowerCase().includes(q)
                || String(item.pid).includes(q)
                || item.user.toLowerCase().includes(q))
        }
        const key = procRoot.sortKey
        const direction = procRoot.sortDesc ? -1 : 1
        list.sort((a, b) => {
            if (key === "name")
                return a.name.localeCompare(b.name) * direction
            if (key === "pid")
                return (a.pid - b.pid) * direction
            if (key === "user")
                return a.user.localeCompare(b.user) * direction
            if (key === "mem")
                return (a.memMb - b.memMb) * direction
            return (a.cpu - b.cpu) * direction
        })
        return list
    }

    onRowsChanged: {
        if (procRoot.selectedPid > 0 && procRoot.selected === null)
            procRoot.selectedPid = -1
    }

    function sortBy(key) {
        if (procRoot.sortKey === key) {
            procRoot.sortDesc = !procRoot.sortDesc
        } else {
            procRoot.sortKey = key
            procRoot.sortDesc = key !== "name" && key !== "user"
        }
        procList.positionViewAtBeginning()
    }

    function formatMemory(mb) {
        if (!isFinite(mb))
            return "0 MB"
        return mb >= 1024 ? (mb / 1024).toFixed(1) + " GB"
            : Math.max(1, Math.round(mb)) + " MB"
    }

    function selectRow(pid) {
        procRoot.selectedPid = procRoot.selectedPid === pid ? -1 : pid
        Svc.Processes.actionMessage = ""
    }

    Component.onCompleted: procSearch.focusInput()

    Row {
        id: stats
        readonly property real tileWidth: (width - spacing * 2) / 3
        width: parent.width
        spacing: 8

        StatTile {
            width: stats.tileWidth
            icon: "󰒓"
            label: "Procesos"
            value: String(Svc.Processes.items.length)
        }

        StatTile {
            width: stats.tileWidth
            icon: "󰻠"
            label: "CPU"
            value: Math.round(Svc.SystemInfo.cpuUsage) + "%"
        }

        StatTile {
            width: stats.tileWidth
            icon: "󰍛"
            label: "RAM"
            value: Math.round(Svc.SystemInfo.memUsage) + "%"
        }
    }

    TextBox {
        id: procSearch
        width: parent.width
        implicitHeight: 42
        icon: "󰍉"
        placeholder: "Buscar proceso, PID o usuario…"
        onTextChanged: {
            procRoot.query = text
            procList.positionViewAtBeginning()
        }
        onEscaped: {
            if (text.length > 0) text = ""
            else Svc.UI.closeIsland()
        }
    }

    Row {
        id: header
        x: 14
        width: parent.width - 28
        height: 24
        spacing: 8

        Repeater {
            model: [
                { key: "name", title: "Nombre", width: header.width - 346, align: Text.AlignLeft },
                { key: "pid", title: "PID", width: 66, align: Text.AlignLeft },
                { key: "user", title: "Usuario", width: 80, align: Text.AlignLeft },
                { key: "cpu", title: "CPU", width: 74, align: Text.AlignRight },
                { key: "mem", title: "Memoria", width: 94, align: Text.AlignRight }
            ]

            delegate: Text {
                id: column
                required property var modelData
                readonly property bool sorted: procRoot.sortKey === modelData.key

                width: modelData.width
                height: header.height
                text: modelData.title + (sorted ? (procRoot.sortDesc ? " ▾" : " ▴") : "")
                color: sorted || columnMouse.containsMouse ? Colors.accent : Colors.textOnCard
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                font.weight: Font.DemiBold
                horizontalAlignment: modelData.align
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight

                MouseArea {
                    id: columnMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: procRoot.sortBy(column.modelData.key)
                }
            }
        }
    }

    Item {
        width: parent.width
        height: 366

        ListView {
            id: procList
            anchors.fill: parent
            clip: true
            spacing: 3
            boundsBehavior: Flickable.StopAtBounds
            model: procRoot.rows

            ScrollBar.vertical: ThinScrollBar {}

            delegate: GroupRow {
                id: row
                required property var modelData
                required property int index

                width: procList.width
                implicitHeight: 38
                first: index === 0
                last: index === procList.count - 1
                selected: procRoot.selectedPid === modelData.pid
                accessibleName: modelData.name + ", PID " + modelData.pid
                onClicked: procRoot.selectRow(modelData.pid)

                Row {
                    anchors.fill: parent
                    anchors.rightMargin: 5
                    spacing: 8

                    Cell {
                        width: parent.width - 346
                        text: row.modelData.name
                        color: row.ink
                        font.weight: Font.Medium
                    }

                    Cell {
                        width: 66
                        text: row.modelData.pid
                        color: row.softInk
                    }

                    Cell {
                        width: 80
                        text: row.modelData.user
                        color: row.softInk
                    }

                    Cell {
                        width: 74
                        text: row.modelData.cpu.toFixed(1) + "%"
                        color: row.ink
                        font.weight: row.modelData.cpu >= 50 ? Font.Bold : Font.Normal
                        horizontalAlignment: Text.AlignRight
                    }

                    Cell {
                        width: 94
                        text: procRoot.formatMemory(row.modelData.memMb)
                        color: row.softInk
                        horizontalAlignment: Text.AlignRight
                    }
                }
            }
        }

        Text {
            anchors.centerIn: parent
            visible: procRoot.rows.length === 0
            text: Svc.Processes.ready ? "Sin resultados" : "Cargando procesos…"
            color: Colors.textOnCard
            font.family: Colors.fontUi
            font.pixelSize: Colors.fontSizeSm
        }
    }

    Rectangle {
        id: detail
        readonly property bool available: procRoot.selected !== null
            && Svc.Processes.canKill(procRoot.selected.pid)

        width: parent.width
        height: 64
        radius: Colors.shapeCard
        color: Colors.card

        Column {
            anchors.left: parent.left
            anchors.leftMargin: 18
            anchors.right: actions.left
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Text {
                width: parent.width
                text: procRoot.selected ? procRoot.selected.name : "Selecciona un proceso"
                color: Colors.textStrong
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeSm
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            Text {
                width: parent.width
                text: !procRoot.selected ? "Haz clic en una fila para gestionarla"
                    : "PID " + procRoot.selected.pid + " · " + procRoot.selected.user
                        + (detail.available ? "" : " · protegido")
                color: Colors.textOnCard
                font.family: Colors.fontUi
                font.pixelSize: Colors.fontSizeXs
                elide: Text.ElideRight
            }
        }

        Row {
            id: actions
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            ExpressiveButton {
                implicitHeight: 40
                onCard: true
                enabled: detail.available
                icon: "󰅖"
                text: "Finalizar"
                onClicked: Svc.Processes.terminate(procRoot.selected.pid)
            }

            ExpressiveButton {
                implicitHeight: 40
                tone: "danger"
                enabled: detail.available
                icon: "󰚃"
                text: "Forzar cierre"
                onClicked: Svc.Processes.forceKill(procRoot.selected.pid)
            }
        }
    }

    component Cell: Text {
        anchors.verticalCenter: parent.verticalCenter
        font.family: Colors.fontUi
        font.pixelSize: Colors.fontSizeXs
        font.features: { "tnum": 1 }
        elide: Text.ElideRight
    }
}
