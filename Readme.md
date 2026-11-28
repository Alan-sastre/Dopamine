<h1 align="center"> <img src="./assets/Dopamine.png" alt="Dopamine" width="37"> DOPAMINE 💊​ <font size="3">v0.3.0</font></h1>


<font size="3">**⚠️​Warning⚠️**: This version (0.3.0) is a work in progress and may not be fully functional.</font>

Dopamine is a modern Desktop shell for Quickshell. It is designed to be easy to customize and extend, while providing a clean and modern interface.

## Features

- Modern, minimalistic design with **10 built-in themes**
- **Live settings panel**: themes, accent color, fonts, text scale and language
- Persistent configuration in `~/.config/dopamine/settings.json`
- Workspace indicators for Hyprland, including **Lua-config** dispatchers
- Per-monitor active workspace detection
- Clock and localized date
- Native **PipeWire** volume control with an inline slider in the bar
- System indicators: CPU, RAM and battery (UPower)
- Application launcher with **fuzzy search**, keyboard navigation and empty state
- Integrated or floating bar, top or bottom, with adjustable height, opacity, margin and radius
- Toggle every bar module: launcher button, workspaces, clock, date, CPU, RAM, battery, volume and secondary time
- Based on the Quickshell framework

## Quickstart

Requirements: [Quickshell](https://quickshell.org) 0.3.2+, PipeWire, UPower and Hyprland.

Run Dopamine directly from the repository:

```sh
qs -p ~/Documentos/Dopamine
```

If you copied the project to your Quickshell configuration directory as `dopamine`, use:

```sh
qs -c dopamine
```

> If Quickshell reports that it was built against a different Qt version, rebuild the `quickshell` package first.

## Customization

Open the settings panel from the gear button at the right of the bar, or with IPC:

```sh
qs -p ~/Documentos/Dopamine ipc call settings toggle
```

The panel includes:

- **Appearance**: theme, accent color, UI and monospace fonts, text scale and locale
- **Bar**: integrated/floating style, top/bottom position, height, opacity, margin, radius, workspace count and separators
- **Modules**: show or hide every element of the bar
- **Launcher**: width, height, descriptions and fuzzy search
- **Advanced**: open the config file/folder and restore defaults

Settings are saved automatically to:

```
~/.config/dopamine/settings.json
```

## IPC

```sh
# Launcher
qs -p ~/Documentos/Dopamine ipc call launcher toggle

# Settings panel
qs -p ~/Documentos/Dopamine ipc call settings toggle
qs -p ~/Documentos/Dopamine ipc call settings setTheme catppuccin-mocha
qs -p ~/Documentos/Dopamine ipc call settings setAccent "#7aa2f7"
qs -p ~/Documentos/Dopamine ipc call settings reset

# Volume
qs -p ~/Documentos/Dopamine ipc call audio setVolume 40
```

Useful Hyprland keybind example:

```conf
bind = SUPER, SPACE, exec, qs -p ~/Documentos/Dopamine ipc call launcher toggle
bind = SUPER, S, exec, qs -p ~/Documentos/Dopamine ipc call settings toggle
```

## Repository Structure

```
dopamine/
  ├── shell.qml                  # Entry point
  ├── Config/
  │   ├── Colors.qml             # Reactive colors, fonts and geometry
  │   ├── Settings.qml           # Persistent settings (JSON)
  │   ├── Themes.qml             # Built-in palettes and accent presets
  │   └── qmldir
  ├── Services/
  │   ├── Audio.qml              # Native PipeWire volume
  │   ├── Clock.qml              # Localized date and time
  │   ├── Hyprland.qml           # Hyprland workspaces / windows
  │   ├── SystemInfo.qml         # CPU, RAM, battery
  │   ├── UI.qml                 # Overlay state + launcher/settings IPC
  │   ├── Launcher.qml           # Compatibility proxy for the launcher
  │   └── qmldir
  ├── Widgets/
  │   ├── Launcher.qml           # Application launcher overlay
  │   ├── SettingsPanel.qml      # Customization overlay
  │   ├── controls/              # Toggle, Slider, Segmented, ThemeCard…
  │   ├── settings/              # Appearance, Bar, Modules, Launcher, Advanced
  │   └── qmldir
  └── Modules/
      └── bar/
          ├── Bar.qml            # Main bar
          ├── LeftSection.qml    # Launcher button + workspaces
          ├── CenterSection.qml  # Clock + date
          ├── RightSection.qml   # System stats, volume, settings
          └── qmldir
```

## Changelog

### v0.3.0

- **Added** persistent settings (`Config/Settings.qml`) stored in `~/.config/dopamine/settings.json`.
- **Added** 10 themes and live accent color selection (`Config/Themes.qml`).
- **Added** a full settings panel with Appearance, Bar, Modules, Launcher and Advanced pages.
- **Added** integrated/floating bar styles, top/bottom position, and adjustable height, opacity, margin, radius and workspace count.
- **Added** per-module visibility toggles for every bar element.
- **Added** native PipeWire volume control and an always-visible draggable slider in the bar.
- **Added** fuzzy launcher search, keyboard scrolling, empty state, text elision and a settings shortcut.
- **Fixed** workspace numbers being replaced by dots when occupied; numbers are always visible.
- **Fixed** active workspace detection on multi-monitor setups.
- **Fixed** volume being stuck at 70% by replacing `pactl` polling with native PipeWire.
- **Fixed** layout jumps on hover in the clock/date and volume sections.
- **Fixed** clock centering relative to the screen instead of the free space between side sections.
- **Improved** muted-text contrast and hit target sizes.
- **Improved** localized Spanish/English dates and fonts.

### v0.2.0

- **Added** system info service (`SystemInfo.qml`): CPU, RAM and battery (UPower).
- **Added** CPU, RAM and battery indicators to the right section of the bar.
- **Added** application launcher (`Widgets/Launcher.qml`) with search, icons and IPC control.
- **Added** launcher button to the left section.
- **Fixed** compatibility with Quickshell 0.3.x (`Variants` requires `required property var modelData`; `PanelWindow` uses `implicitHeight`).
- **Fixed** workspace handling on Hyprland running in **Lua mode** (dispatchers now use `hl.dsp.focus(...)`).

### v0.1.0

- Initial release: color configuration, audio and clock services, and the main bar with application buttons.

## License

MIT License by Alan Sastre.<br>
Read the [LICENSE](./LICENSE) file for more information.<br>
<br>

# Español

Dopamine es un shell de escritorio moderno para Quickshell. Está diseñado para ser fácil de personalizar y extender, mientras proporciona una interfaz limpia y moderna.<br>
<br>

## Características

- Diseño moderno y minimalista con **10 temas incluidos**
- **Panel de ajustes en vivo**: temas, color de acento, fuentes, escala de texto e idioma
- Configuración persistente en `~/.config/dopamine/settings.json`
- Indicadores de workspaces para Hyprland, incluyendo dispatchers en modo **Lua**
- Detección del workspace activo por monitor
- Reloj con fecha localizada
- Control de volumen nativo con **PipeWire** y slider integrado en la barra
- Indicadores de sistema: CPU, RAM y batería (UPower)
- Launcher de aplicaciones con **búsqueda difusa**, navegación por teclado y estado vacío
- Barra integrada o flotante, arriba o abajo, con altura, opacidad, margen y radio ajustables
- Activa o desactiva cada módulo: botón del launcher, workspaces, reloj, fecha, CPU, RAM, batería, volumen y hora secundaria
- Basado en el framework de Quickshell

## Inicio rápido

Requisitos: [Quickshell](https://quickshell.org) 0.3.2+, PipeWire, UPower y Hyprland.

Ejecuta Dopamine directamente desde el repositorio:

```sh
qs -p ~/Documentos/Dopamine
```

Si copiaste el proyecto a tu directorio de configuración de Quickshell como `dopamine`:

```sh
qs -c dopamine
```

> Si Quickshell avisa que fue compilado contra otra versión de Qt, reconstruye el paquete `quickshell` primero.

## Personalización

Abre el panel de ajustes desde el engranaje a la derecha de la barra, o por IPC:

```sh
qs -p ~/Documentos/Dopamine ipc call settings toggle
```

El panel incluye:

- **Apariencia**: tema, color de acento, fuentes de interfaz y monoespaciada, escala de texto e idioma
- **Barra**: estilo integrado/flotante, posición arriba/abajo, altura, opacidad, margen, radio, cantidad de workspaces y separadores
- **Módulos**: muestra u oculta cada elemento de la barra
- **Launcher**: ancho, alto, descripciones y búsqueda difusa
- **Avanzado**: abrir el archivo/carpeta de configuración y restablecer valores

Los ajustes se guardan automáticamente en:

```
~/.config/dopamine/settings.json
```

## IPC

```sh
# Launcher
qs -p ~/Documentos/Dopamine ipc call launcher toggle

# Panel de ajustes
qs -p ~/Documentos/Dopamine ipc call settings toggle
qs -p ~/Documentos/Dopamine ipc call settings setTheme catppuccin-mocha
qs -p ~/Documentos/Dopamine ipc call settings setAccent "#7aa2f7"
qs -p ~/Documentos/Dopamine ipc call settings reset

# Volumen
qs -p ~/Documentos/Dopamine ipc call audio setVolume 40
```

Ejemplo de atajos en Hyprland:

```conf
bind = SUPER, SPACE, exec, qs -p ~/Documentos/Dopamine ipc call launcher toggle
bind = SUPER, S, exec, qs -p ~/Documentos/Dopamine ipc call settings toggle
```

## Estructura del repositorio

```
dopamine/
  ├── shell.qml                  # Entrada principal
  ├── Config/
  │   ├── Colors.qml             # Colores, fuentes y geometría reactivos
  │   ├── Settings.qml           # Ajustes persistentes (JSON)
  │   ├── Themes.qml             # Paletas incluidas y presets de acento
  │   └── qmldir
  ├── Services/
  │   ├── Audio.qml              # Volumen nativo con PipeWire
  │   ├── Clock.qml              # Fecha y hora localizadas
  │   ├── Hyprland.qml           # Workspaces / ventanas de Hyprland
  │   ├── SystemInfo.qml         # CPU, RAM, batería
  │   ├── UI.qml                 # Estado de overlays + IPC de launcher/ajustes
  │   ├── Launcher.qml           # Proxy de compatibilidad del launcher
  │   └── qmldir
  ├── Widgets/
  │   ├── Launcher.qml           # Overlay del launcher de aplicaciones
  │   ├── SettingsPanel.qml      # Overlay de personalización
  │   ├── controls/              # Toggle, Slider, Segmented, ThemeCard…
  │   ├── settings/              # Apariencia, Barra, Módulos, Launcher, Avanzado
  │   └── qmldir
  └── Modules/
      └── bar/
          ├── Bar.qml            # Barra principal
          ├── LeftSection.qml    # Botón launcher + workspaces
          ├── CenterSection.qml  # Reloj + fecha
          ├── RightSection.qml   # Indicadores, volumen y ajustes
          └── qmldir
```

## Changelog

### v0.3.0

- **Añadido** sistema de ajustes persistentes (`Config/Settings.qml`) en `~/.config/dopamine/settings.json`.
- **Añadidos** 10 temas y selección de color de acento en vivo (`Config/Themes.qml`).
- **Añadido** panel de ajustes completo con páginas de Apariencia, Barra, Módulos, Launcher y Avanzado.
- **Añadidos** estilos de barra integrada/flotante, posición arriba/abajo, y altura, opacidad, margen, radio y cantidad de workspaces ajustables.
- **Añadidos** toggles de visibilidad para cada elemento de la barra.
- **Añadido** control de volumen nativo con PipeWire y slider arrastrable siempre visible.
- **Añadida** búsqueda difusa en el launcher, desplazamiento por teclado, estado vacío, elisión de textos y acceso directo a ajustes.
- **Corregido** que los números de workspaces ocupados se reemplazaran por puntos; ahora siempre se muestran.
- **Corregida** la detección del workspace activo en configuraciones multimonitor.
- **Corregido** el volumen que se quedaba en 70% al reemplazar el polling de `pactl` por PipeWire nativo.
- **Corregidos** los saltos de layout al hacer hover en reloj/fecha y volumen.
- **Corregido** el centrado del reloj respecto a la pantalla y no al hueco entre secciones.
- **Mejorado** el contraste del texto atenuado y el tamaño de las áreas de click.
- **Mejoradas** las fechas localizadas en español/inglés y las fuentes.

### v0.2.0

- **Añadido** servicio de información del sistema (`SystemInfo.qml`): CPU, RAM y batería (UPower).
- **Añadidos** indicadores de CPU, RAM y batería en la sección derecha de la barra.
- **Añadido** launcher de aplicaciones (`Widgets/Launcher.qml`) con búsqueda, iconos y control por IPC.
- **Añadido** botón del launcher en la sección izquierda.
- **Corregida** compatibilidad con Quickshell 0.3.x (`Variants` requiere `required property var modelData`; `PanelWindow` usa `implicitHeight`).
- **Corregido** manejo de workspaces en Hyprland en **modo Lua** (los dispatchers ahora usan `hl.dsp.focus(...)`).

### v0.1.0

- Versión inicial: configuración de colores, servicios de audio y reloj, y la barra principal con los botones de aplicaciones.

## Licencia

Licencia MIT por Alan Sastre.<br>
Lee el archivo [LICENSE](./LICENSE) para más información.
