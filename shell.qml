//@ pragma IconTheme Adwaita
import QtQuick
import Quickshell
import "./Modules/bar"
import "./Widgets"

// Dopamine Shell — entrada principal
// Instancia una Bar por cada monitor conectado
ShellRoot {
    id: root

    // Variants crea una instancia de Bar por cada pantalla disponible.
    // `modelData` (la pantalla) se inyecta solo si el delegate lo declara
    // como `required property` (requisito de Variants en Quickshell 0.3.x).
    Variants {
        model: Quickshell.screens

        Bar {
            // Cada instancia recibe su pantalla correspondiente
            required property var modelData
            screen: modelData
        }
    }

    // Esquinas redondeadas de la pantalla
    Variants {
        model: Quickshell.screens

        ScreenCorners {
            required property var modelData
            screen: modelData
        }
    }

    // Widgets de escritorio, una instancia por monitor
    Variants {
        model: Quickshell.screens

        DesktopWidgets {
            required property var modelData
            screen: modelData
        }
    }

    // Dock, uno por monitor
    Variants {
        model: Quickshell.screens

        Dock {
            required property var modelData
            screen: modelData
        }
    }

    // Launcher de aplicaciones (una sola instancia, sobre el monitor enfocado)
    Launcher {}

    // Panel de personalización (una sola instancia, sobre el monitor enfocado)
    SettingsPanel {}

    // Isla central expandida (información y acciones rápidas)
    DynamicIsland {}

    // Panel flotante junto a los módulos de la barra (media, volumen…)
    BarPopover {}

    // Avisos temporales de notificaciones
    NotificationPopup {}

    // OSD de volumen y brillo
    Osd {}

    // Capturas: un selector por monitor y la tarjeta con el resultado
    Variants {
        model: Quickshell.screens

        CaptureSelector {
            required property var modelData
            screen: modelData
        }
    }
    CapturePopup {}

    // Contraseña de administrador cuando una app pide permisos. Se carga aparte:
    // si a Quickshell le falta el módulo de polkit, el resto arranca igual.
    LazyLoader {
        active: true
        source: Qt.resolvedUrl("Widgets/AuthPrompt.qml")
    }

    // Tooltips de módulos de la barra y toasts de acciones
    TooltipPopup {}
    ToastPopup {}
}
