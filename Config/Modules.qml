pragma Singleton
import QtQuick

// Catálogo de módulos que pueden vivir en la barra. El orden y el lado
// se guardan en Settings.leftModules / centerModules / rightModules.
QtObject {
    id: root

    readonly property var list: [
        { id: "launcher",   label: "Launcher",   icon: "󰀻", description: "Abre la búsqueda de aplicaciones." },
        { id: "workspaces", label: "Workspaces", icon: "󰕰", description: "Escritorios de Hyprland." },
        { id: "clock",      label: "Reloj",      icon: "󰥔", description: "Hora principal." },
        { id: "date",       label: "Fecha",      icon: "󰃭", description: "Fecha corta del día." },
        { id: "time",       label: "Hora compacta", icon: "󰥔", description: "Hora secundaria opcional." },
        { id: "cpu",        label: "CPU",        icon: "󰻠", description: "Uso del procesador." },
        { id: "ram",        label: "RAM",        icon: "󰍛", description: "Uso de memoria." },
        { id: "gpu",        label: "GPU",        icon: "󰢮", description: "Uso y memoria de la tarjeta gráfica." },
        { id: "battery",    label: "Batería",    icon: "󰁹", description: "Estado de la batería." },
        { id: "mouse",      label: "Batería del ratón", icon: "󰍽", description: "Carga del ratón (Attack Shark) y aviso cuando queda poca." },
        { id: "volume",     label: "Volumen",    icon: "󰕾", description: "Volumen y silencio de PipeWire." },
        { id: "microphone", label: "Micrófono",  icon: "󰍬", description: "Silencio, volumen y programas que lo usan." },
        { id: "updates",    label: "Actualizaciones", icon: "󰚰", description: "Paquetes pendientes de actualizar. Necesita pacman-contrib." },
        { id: "media",      label: "Media",      icon: "󰝚", description: "Reproductor MPRIS y carátula." },
        { id: "github",     label: "GitHub",     icon: "󰊤", description: "Actividad de contribuciones del perfil." },
        { id: "weather",    label: "Clima",      icon: "󰖕", description: "Temperatura actual. Se configura en la página Isla." },
        { id: "clipboard",  label: "Portapapeles", icon: "󰅍", description: "Historial de lo último que copiaste." },
        { id: "notifications", label: "Notificaciones", icon: "󰂚", description: "Centro de notificaciones y No molestar." },
        { id: "vpn",        label: "VPN",        icon: "󰖂", description: "Estado de la conexión VPN y su IP." },
        { id: "control",    label: "Centro de control", icon: "󰕮", description: "Abre el inicio: calendario, controles y sesión." },
        { id: "tray",       label: "Bandeja del sistema", icon: "󰍜", description: "Iconos de las aplicaciones en segundo plano." },
        { id: "notes",      label: "Notas y tareas", icon: "󰠮", description: "Notas rápidas y tareas pendientes." },
        { id: "pomodoro",   label: "Pomodoro", icon: "󰔛", description: "Temporizador de enfoque y descansos." },
        { id: "settings",   label: "Ajustes",    icon: "󰒓", description: "Abre este panel." }
    ]

    function info(id) {
        for (const item of root.list)
            if (item.id === id) return item
        return null
    }

    function label(id) {
        const item = root.info(id)
        return item ? item.label : id
    }

    function icon(id) {
        const item = root.info(id)
        return item ? item.icon : "󰘳"
    }

    function exists(id) {
        return root.info(id) !== null
    }
}
