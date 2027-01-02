<h1 align="center"> <img src="./assets/Dopamine.png" alt="Dopamine" width="37"> DOPAMINE 💊​ <font size="3">v0.14.0</font></h1>


<font size="3">**⚠️​Warning⚠️**: This version (0.14.0) is a work in progress and may not be fully functional.</font>

<p align="center">
  <a href="./assets/Video/Dopamine.mp4"><img src="./assets/Video/Dopamine.webp" alt="Demo: dock, launcher, workspaces, home panel, wallpapers and settings" width="900"></a><br>
  <a href="https://alan-sastre.github.io/Dopamine-web/"><b>Visit the website</b></a> | <a href="./assets/Video/Dopamine.mp4">Watch the full-quality video</a>
</p>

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
- Launcher sections for **files** (needs `fd`), **clipboard history** and **emojis** (uses the GTK 4 list): Tab, or `/`, `;` and `:`
- **Notification sound** (needs `sound-theme-freedesktop`): plays once per alert; mute it from the notifications panel, Settings › Isla or `ipc call notifications toggleSound`. Silent in Do Not Disturb and for muted apps
- **Screenshots** (`SUPER + P`): pick a region, a window or the whole screen, then move or stretch it, and add arrows, boxes, text or opaque blocks that hide private data. «Guardar» saves to `Capturas` in your pictures folder and copies; «Copiar» only copies. Keys: `Enter` saves, `Ctrl + C` copies, `Ctrl + Z` undoes a drawing, `Esc` goes back; each tool shows its own key
- **Screen recording** (needs `gpu-screen-recorder`): a region, a window area or the whole screen, with optional system sound and microphone, pause and a bar indicator. Videos go to `Grabaciones` in your videos folder. Shortcut: `qs -p . ipc call capture record`
- **Dock** (bottom, left or right) with pinned and open apps: icons grow under the pointer, right-click to pin, open a new window or close, drag to reorder. Size, spacing, background, corners, indicators, contents and auto-hide are set in Settings → Dock
- **Copy text from the screen** (needs `tesseract` and its language data, `tesseract-data-spa` and `tesseract-data-eng`): select a region, window or screen and its text goes to the clipboard. It runs locally and the image is deleted after reading
- **Images in the clipboard history**, with thumbnails: the last 15, up to 10 MB each. They are stored unencrypted in your state folder, readable only by you
- **Night light** (needs `hyprsunset`) with adjustable warmth and optional schedule
- **Administrator password prompt**: when an app needs permission, a window shows what it asks for. The password goes straight to polkit and is never stored. The shell steps aside if another polkit agent is already running. With the default Arch settings, cancelling counts as a failed attempt, and three within 15 minutes lock the account for 10 minutes
- Optional **screen off when idle** (off by default) and a **keep awake** switch
- **One home panel** behind the clock: calendar, quick toggles, volume, player, summary and session actions
- **Per-sound volume**: mute or adjust each video or app on its own, and pause every open player
- **Mouse battery** for Attack Shark mice (receiver `1d57`), with a low-battery warning. Needs read access to `/dev/hidraw*` through a udev rule; the shell only listens and never writes to the mouse
- **System tray** module: drag an icon to reorder it, or out of the tray to move the whole tray along the bar; right-click for the app's own menu plus open, move, close and force close
- **Microphone** module: mute, volume and which apps are using it. Shortcut: `qs -p . ipc call microphone toggleMute`
- **Updates** module (needs `pacman-contrib`): how many repository packages are pending, which ones, and a button that runs `sudo pacman -Syu` in your terminal. It checks every two hours, only while the module is in the bar. AUR packages are not counted
- Optional **weather** in the island (off by default): you pick the city and rounded coordinates are sent to [Open-Meteo](https://open-meteo.com/) (data under CC BY 4.0, free for non-commercial use)
- Three bar styles: **integrated**, **floating** and **capsule**, at the top or bottom, plus **autohide**, optional reserved space, full/bare surface and a soft drop shadow
- Full bar geometry control: outer horizontal/vertical margin, inner padding, height, opacity, border width and corner radius
- Anchored popovers for media, volume, notifications and battery, with a toggle to use the centre island instead
- Illustrated live previews and per-widget style pickers: collapsible volume, animated sound bars, CPU/RAM bars or pulse
- Motion, clock format and menu opacity controls
- Wallpaper gallery inside the island with animated transitions (awww)
- **Video wallpapers** (`.mp4`, `.webm`, `.mkv`) from the same gallery, with their own palette (needs `mpvpaper` and `ffmpeg`)
- **Workspace styles**: numbers, dots, bars or rings, with per-monitor active state
- **Chip styles**: icon or progress ring, with values always, on hover or never
- **Quick layout presets**: island, grouped, spread, minimal and bezel
- **Drag-and-drop module editor**: move launcher, workspaces, clock, date, CPU, RAM, battery, volume, media, notifications and settings between left, centre and right
- **Wallpaper-adaptive palette**: sample the active wallpaper (`awww`, `swww` or `hyprpaper`) with ImageMagick and tint the bar, overlays and accents
- **Dynamic island**: the centre capsule opens a dynamic panel with calendar, system gauges, battery, audio, MPRIS media and SwayNC notifications
- **Media and notification modules**: MPRIS playback controls in the island and SwayNC integration without replacing your notification daemon
- Optional **desktop widgets**: a large clock and a system card that can be dragged and scaled over the wallpaper
- Optional **rounded screen corners** for a softer bezel
- Based on the Quickshell framework

## Pending for v1

Dopamine is a personal beta. The following work is deliberately left for later; it is not implemented yet.

- **Packaging and installation:** PKGBUILD and AUR package, support for a system install path and an uninstaller.
- **Reliable state:** Pomodoro that survives restarts and suspend, editable notes with due dates and reminders, settings backup/import and per-section reset, and per-monitor layouts.
- **Notifications:** a native Quickshell notification server or full SwayNC history, actions and per-app rules.
- **Control center:** network and Bluetooth device lists, connect/disconnect, VPN, brightness and confirmation before suspending.
- **Tray and launcher:** tray icons in the bar with attention state and icon fallback; file/window/web search, history and frequency ranking in the launcher.
- **Clipboard and Pomodoro:** clipboard favourites; Pomodoro statistics, sounds, task linking, automatic DND and notification actions.
- **Accessibility and i18n:** Qt translations and a complete English UI, keyboard navigation with visible focus rings, screen-reader labels and high-contrast mode.
- **Session and system:** systemd user service or installer with restart, suspend/lock/monitor-hotplug handling, OSD for volume and brightness, media keys and idle inhibition while a Pomodoro runs.
- **`dopamine doctor`:** checks dependencies, Quickshell/Hyprland/Qt versions, blur rules, autostart and configuration.
- **Architecture and tests:** split the large QML components, document the service API, add automated tests, qmllint and CI across Arch/CachyOS/EndeavourOS/Manjaro and several Hyprland versions.
- **Security and privacy:** optional encryption for notes and clipboard, clear on logout, a documented opt-out for the YouTube artwork fallback and backups before editing terminal configs.
- **Product and community:** first-run onboarding, tooltips for hidden gestures, public roadmap, issue templates, CONTRIBUTING, screenshots/GIFs and a versioning policy.

**Top five before v1:** packaging + installer + doctor; durable state (Pomodoro, notes, settings, per-monitor); native notifications or full SwayNC integration; accessibility, keyboard and translations; tests/CI and component refactors.

**Not planned for v1:** CalDAV, plugin marketplace, own lock screen, mobile sync and AI features.

## Quickstart

### Install on Arch, CachyOS and derivatives

```sh
git clone https://github.com/Alan-sastre/Dopamine ~/Documentos/Dopamine
~/Documentos/Dopamine/install.sh
```

The installer (its messages are in Spanish) uses `pacman` for the packages, asks before the optional ones, and adds autostart, keybinds and blur to Hyprland through `~/.config/hypr/dopamine.lua`, with a backup of `hyprland.lua`. Its keybinds replace yours on the same keys. If your `hyprland.lua` already starts Dopamine, it is left untouched. Then log out and back in. Wallpapers go in `Wallpapers`, inside your pictures folder.

To undo it, delete the `require("dopamine")` line from `hyprland.lua` and the `dopamine.lua` file.

To move to another computer, also copy `~/.config/dopamine` (settings) and `~/.local/state/dopamine` (notes, notifications and clipboard history; private, do not publish it).

### Manual setup

Requirements: [Quickshell](https://quickshell.org) 0.3.2+, PipeWire, UPower and Hyprland. Wallpaper palette sync also needs ImageMagick (`magick` or `convert`) and a wallpaper daemon (`awww`, `swww` or `hyprpaper`). The media panel uses any MPRIS-compatible player. Dopamine is its own notification daemon: do not run SwayNC, mako or dunst alongside it.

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

- **Appearance**: theme, accent color, wallpaper palette sync, UI and monospace fonts, text scale and locale
- **Bar**: integrated/floating/capsule style, top/bottom position, height, bar and widget opacity, fixed colors for the bar, widgets, text, highlight, occupied workspaces and music waves, outer margin X/Y, inner padding, border width, radius, full/bare surface, autohide, reserved space, shadow, workspace count, workspace style, chip style/figure and separators
- **Modules**: drag modules between left, centre and right or click one to add it, reorder them, hide them or reset the layout; media and notifications are available as bar modules; enable and scale desktop widgets
- **Island**: enable the dynamic island, show/hide media and notifications, open the island, toggle SwayNC Do Not Disturb or open the SwayNC centre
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
qs -p ~/Documentos/Dopamine ipc call launcher section emojis  # files, clipboard, emojis
qs -p ~/Documentos/Dopamine ipc call nightlight toggle  # on, off, status, temperature 4000
qs -p ~/Documentos/Dopamine ipc call awake toggle  # on, off, status
qs -p ~/Documentos/Dopamine ipc call weather refresh  # status
qs -p ~/Documentos/Dopamine ipc call media toggle  # next, previous
qs -p ~/Documentos/Dopamine ipc call overview toggle

# Screenshots: selector, whole screen
qs -p ~/Documentos/Dopamine ipc call capture select
qs -p ~/Documentos/Dopamine ipc call capture screen
qs -p ~/Documentos/Dopamine ipc call capture record
qs -p ~/Documentos/Dopamine ipc call capture text

# Settings panel
qs -p ~/Documentos/Dopamine ipc call settings toggle
qs -p ~/Documentos/Dopamine ipc call settings setTheme catppuccin-mocha
qs -p ~/Documentos/Dopamine ipc call settings setAccent "#7aa2f7"
qs -p ~/Documentos/Dopamine ipc call settings setWallpaperSync true
qs -p ~/Documentos/Dopamine ipc call settings setDesktopWidgets true
qs -p ~/Documentos/Dopamine ipc call settings reset

# Dynamic island
qs -p ~/Documentos/Dopamine ipc call island toggle
qs -p ~/Documentos/Dopamine ipc call island openPanel media
qs -p ~/Documentos/Dopamine ipc call island panel clock

# SwayNC notifications
qs -p ~/Documentos/Dopamine ipc call notifications toggleDnd
qs -p ~/Documentos/Dopamine ipc call notifications open
qs -p ~/Documentos/Dopamine ipc call notifications clear

# Wallpaper palette
qs -p ~/Documentos/Dopamine ipc call wallpaper refresh

# Volume
qs -p ~/Documentos/Dopamine ipc call audio setVolume 40
```

Useful Hyprland keybind example:

```lua
hl.bind("SUPER + SPACE", hl.dsp.exec_cmd("qs -p ~/Documentos/Dopamine ipc call launcher toggle"))
hl.bind("SUPER + period", hl.dsp.exec_cmd("qs -p ~/Documentos/Dopamine ipc call launcher section emojis"))
hl.bind("SUPER + TAB", hl.dsp.exec_cmd("qs -p ~/Documentos/Dopamine ipc call overview toggle"))
hl.bind("SUPER + P", hl.dsp.exec_cmd("qs -p ~/Documentos/Dopamine ipc call capture select"))
hl.bind("Print", hl.dsp.exec_cmd("qs -p ~/Documentos/Dopamine ipc call capture screen"))
hl.bind("SUPER + SHIFT + P", hl.dsp.exec_cmd("qs -p ~/Documentos/Dopamine ipc call capture record"))
hl.bind("SUPER + SHIFT + T", hl.dsp.exec_cmd("qs -p ~/Documentos/Dopamine ipc call capture text"))
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("qs -p ~/Documentos/Dopamine ipc call media toggle"))
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("qs -p ~/Documentos/Dopamine ipc call media next"))
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("qs -p ~/Documentos/Dopamine ipc call media previous"))
hl.bind("SUPER + S", hl.dsp.exec_cmd("qs -p ~/Documentos/Dopamine ipc call settings toggle"))
```

## Repository Structure

```
dopamine/
  ├── install.sh                 # Installer for Arch and derivatives
  ├── shell.qml                  # Entry point
  ├── Config/
  │   ├── Colors.qml             # Reactive colors, fonts and geometry
  │   ├── Modules.qml            # Bar module catalogue and metadata
  │   ├── Settings.qml           # Persistent settings (JSON)
  │   ├── Themes.qml             # Built-in palettes and accent presets
  │   ├── Wallpaper.qml          # Active wallpaper palette extraction
  │   └── qmldir
  ├── Services/
  │   ├── Audio.qml              # Native PipeWire volume
  │   ├── Clock.qml              # Localized date and time
  │   ├── Hyprland.qml           # Hyprland workspaces / windows
  │   ├── Media.qml              # MPRIS player state and controls
  │   ├── Notifications.qml      # SwayNC count, DND and actions
  │   ├── SystemInfo.qml         # CPU, RAM, battery
  │   ├── UI.qml                 # Overlay state + launcher/settings/island IPC
  │   ├── Workspaces.qml         # Hyprland workspaces and windows
  │   ├── Capture.qml            # Screenshots: stages, saving and result card
  │   ├── Files.qml              # File name search
  │   ├── Emojis.qml             # Emojis and recently used ones
  │   ├── NightLight.qml         # Night light through hyprsunset
  │   ├── Idle.qml               # Screen off when idle and keep awake
  │   ├── Weather.qml            # Weather from Open-Meteo
  │   ├── ScriptQueue.qml        # Runs script actions one at a time
  │   ├── Launcher.qml           # Compatibility proxy for the launcher
  │   └── qmldir
  ├── Widgets/
  │   ├── Launcher.qml           # Application launcher overlay
  │   ├── SettingsPanel.qml      # Customization overlay
  │   ├── Dock.qml               # Dock (DockItem, DockMenu)
  │   ├── DynamicIsland.qml      # Dynamic island panels (home, clock, media…)
  │   ├── DesktopWidgets.qml     # Optional clock and system cards
  │   ├── AuthPrompt.qml         # Administrator password prompt (polkit)
  │   ├── ScreenCorners.qml      # Optional rounded screen corners
  │   ├── controls/              # Toggle, Slider, Segmented, ModuleEditor…
  │   ├── panels/                # Island and popover contents (home, media, notes…)
  │   ├── launcher/              # Launcher sections: files, clipboard and emojis
  │   ├── overview/              # Workspace overview: grid, cards and thumbnails
  │   ├── settings/              # Appearance, Bar, Modules, Island, Launcher, Advanced
  │   └── qmldir
  └── Modules/
      └── bar/
          ├── Bar.qml            # Main bar
          ├── BarModule.qml      # Renders a single configurable module
          ├── LeftSection.qml    # Left module row
          ├── CenterSection.qml  # Centre capsule / module row
          ├── RightSection.qml   # Right module row
          └── qmldir
```

## Changelog

### v0.14.0

- **Added** a trash for notes and tasks: deleting an item or clearing completed tasks keeps it recoverable, with restore, permanent delete and empty-trash actions.
- **Added** a VPN widget that shows whether a tunnel is connected, its name/type and IP, with a local-IP fallback.
- **Added** a GPU widget and GPU metrics in the system panel.
- **Added** a process list to the system panel with refresh, graceful close and force-kill actions.
- **Fixed** the Steam tray icon rendering as a magenta square by loading tray icons at 16px and showing a generic fallback when the icon fails.

### v0.13.2

- **Fixed** terminal applications opened from the launcher (nvim, vim, btop…) now start inside the configured terminal instead of silently doing nothing.
- **Improved** launcher handling of `Terminal=true` desktop entries and their `%f/%F/%u/%U` placeholders.

### v0.13.1

- **Fixed** the clipboard and control-centre popovers rendering empty even though the clipboard badge still showed saved entries.
- **Restored** the clipboard history list, copy feedback, per-entry delete and clear action in the bar popover.
- **Restored** the control centre with Wi-Fi, Bluetooth, Do Not Disturb, power profile, volume, session actions and optional tray row.

### v0.13.1

- **Corregido** que los paneles de portapapeles y centro de control aparecieran vacíos aunque el contador del portapapeles siguiera mostrando las entradas guardadas.
- **Restaurado** el historial del portapapeles con copiar, confirmación, borrar entrada y vaciar historial en el panel de la barra.
- **Restaurado** el centro de control con Wi-Fi, Bluetooth, No molestar, perfil de energía, volumen, acciones de sesión y fila opcional de bandeja.

### v0.13.0

- **Added** reusable notification cards with urgency accents, app icons, action buttons and compact mode for popups, the bell popover and the island.
- **Added** anchored island panels: system, GitHub, notes, Pomodoro and other detail panels open under their bar icon instead of the screen centre.
- **Improved** the island media panel to always show the album cover, with an album line and a clear fallback when the player does not report one.
- **Improved** the calendar month arrows so previous/next navigation is visible in both the home and clock panels.
- **Fixed** duplicate notification popups when opening the notification list.

### v0.12.0

- **Added** a native notification daemon (Quickshell NotificationServer) replacing SwayNC, with a real notification list in the bar popover and island, dismiss actions and temporary corner popups.
- **Added** month navigation to the island calendar, with previous/next controls and a Today shortcut.
- **Improved** the media panel: the album cover is always visible, the album line falls back to the player identity and the animated wave stays available.
- **Changed** the SwayNC autostart and notification keybind: SUPER+N now opens Dopamine's notification centre.

### v0.11.0

- **Added** a settings search box with accent-insensitive matching, page icons and quick navigation; press `/` to focus it and `Escape` to clear it.
- **Documented** the pending v1 roadmap: packaging/AUR, durable state, native notifications, accessibility/i18n, tests/CI, security and community work.

### v0.10.0

- **Added** a control centre popover with Wi-Fi, Bluetooth, Do Not Disturb, power profile, volume, lock/suspend and shortcuts.
- **Added** a system tray bar module with click, right-click DBusMenu and scroll support.
- **Added** calculator and quick commands to the launcher (`=8*3-4`, settings, notes, pomodoro, wallpaper, lock, suspend…).
- **Added** persistent notes and tasks with add, complete, delete and clear-done.
- **Added** a customizable Pomodoro with focus/short/long durations, interval, auto-start and notifications.
- **Added** IPC search for the launcher and quick documentation for the new modules.

### v0.9.0

- **Added** configurable wallpaper folders from Appearance, with a native folder picker and live scan.
- **Added** a larger island home with an embedded month calendar and every quick widget in one place.
- **Added** transport controls (previous, play/pause, next) to the music widget in the bar.
- **Added** song-aware wave animation: each track gets its own rhythm and the wave follows playback.
- **Added** a draggable settings scrollbar in a reserved gutter.
- **Added** a Terminal settings page with a live preview and managed Ghostty configuration (font, size, opacity and padding).
- **Added** launcher opacity and connected SUPER + A to the Dopamine launcher.
- **Changed** the clock module to open the island home instead of the calendar.
- **Improved** the island home layout and spacing.

### v0.8.0

- **Added** a wallpaper gallery inside the island with animated transitions through `awww`, plus a shortcut from the home panel.
- **Added** an anchored clipboard popover so the history opens next to its bar widget instead of the centre.
- **Added** media display styles: cover art, title only or animated sound waves, with a YouTube thumbnail fallback when the local cover is missing.
- **Added** illustrated pickers for bar style, position, workspaces and indicator shape, so every visual choice has a preview.
- **Added** a GitHub row and clipboard row in the island home panel, with visibility switches.
- **Added** a collapse chevron to the volume widget in every mode.
- **Fixed** reserved bar space being lost while the bar is auto-hidden.
- **Fixed** the settings scrollbar overlapping text and increased spacing across every page.

### v0.7.0

- **Added** illustrated live previews in Appearance and Bar, plus miniature style pickers for every widget in Modules.
- **Added** anchored popovers for media, volume, notifications and battery. They open next to their bar icon instead of the centre island and can be disabled.
- **Added** a global animations switch, a 12/24-hour clock format and independent opacity sliders for menus and large panels.
- **Added** collapsible volume modes: always expanded, expand on hover or compact with a pinned slider.
- **Added** an animated sound equalizer and selectable CPU/RAM visuals (default, bars or pulse).
- **Improved** the settings panel with wider spacing, larger rows and clearer sections.
- **Fixed** the volume island panel and popover controls so text buttons keep their full hit area.

### v0.6.0

- **Added** GitHub contribution widget: yearly total in the bar and a panel with the last 30 weeks, streak, today and personal record.
- **Added** clipboard history widget with a native `wl-paste` watcher, 40 deduplicated entries, previews, copy, delete and clear. Password-manager offers are ignored.
- **Added** content-sized island panels with a translucent material, soft shadow, rounded corners and an opening animation.
- **Added** a calendar shortcut in the home panel and made the centre capsule always toggle the home panel (left or middle click).
- **Added** exact drag insertion in the module editor with an accent insertion line.
- **Improved** the media cover with rounded corners and a graceful fallback when the artwork is missing.
- **Improved** the bar volume slider width and the overall bar spacing.
- **Removed** every meaningless AC/energy indicator on systems without a battery.
- **Fixed** the island height clipping the bottom buttons and the inconsistent centre-capsule hit targets.

### v0.5.0

- **Added** bar autohide with a thin reveal strip, optional reserved space, full/bare surface modes and a soft floating-bar shadow.
- **Added** workspace styles: numbers, dots, bars and rings, keeping per-monitor active detection and always-visible numbers.
- **Added** chip styles: icon or progress ring, with values shown always, on hover or never; CPU, RAM, battery and volume follow the same setting.
- **Added** quick layout presets: island, grouped, spread, minimal and bezel.
- **Added** optional rounded screen corners with a configurable radius.
- **Added** a dynamic island with dedicated home, calendar, system, battery, audio, media and notification panels, animated height and back/close navigation.
- **Added** MPRIS media support (`Services/Media.qml`): title, artist, album, cover, progress, play/pause, previous and next.
- **Added** SwayNC integration (`Services/Notifications.qml`): active count, Do Not Disturb, open/close and clear actions without replacing the notification daemon.
- **Added** media and notifications as bar modules.
- **Added** an Island page to the settings panel for island visibility, media, notifications and quick SwayNC actions.
- **Improved** volume display so the percentage can be hidden without losing the mute button or slider.
- **Fixed** the dynamic island notification card overlapping its buttons.

### v0.4.0

- **Added** wallpaper-adaptive palette (`Config/Wallpaper.qml`): reads the active `awww`, `swww` or `hyprpaper` wallpaper and extracts surfaces, text and accent colors with ImageMagick.
- **Added** live wallpaper sync toggle and manual palette extraction from the Appearance page.
- **Added** full bar geometry controls: outer horizontal/vertical margin, inner padding, opacity, border width, radius and capsule style.
- **Added** a bar module catalogue and configurable left/centre/right module layout.
- **Added** a drag-and-drop module editor with reordering, visibility controls, unplaced modules and layout reset.
- **Added** a dynamic island that expands from the centre capsule with clock, date, system stats, volume and quick actions.
- **Added** optional desktop clock and system widgets with draggable, persisted positions and scale.
- **Fixed** the workspace strip expanding with persistent high-numbered workspaces; it now follows the configured count plus occupied or active workspaces.
- **Improved** the bar background with independent margin, padding, border and radius handling for integrated, floating and capsule styles.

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

<p align="center">
  <a href="./assets/Video/Dopamine.mp4"><img src="./assets/Video/Dopamine.webp" alt="Demostración: dock, lanzador, escritorios, inicio, fondos y ajustes" width="900"></a><br>
  <a href="https://alan-sastre.github.io/Dopamine-web/"><b>Visita la web</b></a> | <a href="./assets/Video/Dopamine.mp4">Ver el vídeo en alta calidad</a>
</p>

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
- Secciones del launcher para **archivos** (necesita `fd`), **historial del portapapeles** y **emojis** (usa la lista de GTK 4): Tab, o `/`, `;` y `:`
- **Sonido de las notificaciones** (necesita `sound-theme-freedesktop`): suena una vez por aviso; se silencia desde el panel de notificaciones, en Ajustes › Isla o con `ipc call notifications toggleSound`. No suena en No molestar ni con las apps silenciadas
- **Capturas de pantalla** (`SUPER + P`): elige una zona, una ventana o la pantalla entera, muévela o estírala, y añade flechas, recuadros, texto o bloques opacos que tapan datos privados. «Guardar» la deja en `Capturas`, en tu carpeta de imágenes, y la copia; «Copiar» solo la copia. Teclas: `Enter` guarda, `Ctrl + C` copia, `Ctrl + Z` deshace un dibujo, `Esc` vuelve atrás; cada herramienta enseña la suya
- **Grabación de pantalla** (necesita `gpu-screen-recorder`): una región, la zona de una ventana o la pantalla entera, con sonido del equipo y micrófono opcionales, pausa e indicador en la barra. Los vídeos van a `Grabaciones`, en tu carpeta de vídeos. Atajo: `qs -p . ipc call capture record`
- **Dock** (abajo, a la izquierda o a la derecha) con las aplicaciones fijadas y abiertas: los iconos crecen bajo el puntero, clic derecho para fijar, abrir otra ventana o cerrar, y arrastrar para ordenar. Tamaño, separación, fondo, esquinas, marcas, contenido y cuándo se esconde se eligen en Ajustes → Dock
- **Copiar texto de la pantalla** (necesita `tesseract` y sus idiomas, `tesseract-data-spa` y `tesseract-data-eng`): marca una zona, una ventana o la pantalla y su texto va al portapapeles. Se lee en tu equipo y la imagen se borra después
- **Imágenes en el historial del portapapeles**, con miniatura: las 15 últimas, de hasta 10 MB cada una. Se guardan sin cifrar en tu carpeta de estado y solo tu usuario puede leerlas
- **Luz nocturna** (necesita `hyprsunset`) con calidez regulable y horario opcional
- **Ventana de contraseña de administrador**: cuando una app necesita permiso, una ventana enseña qué pide. La contraseña va directa a polkit y nunca se guarda. Si ya hay otro agente de polkit en marcha, se usa ese. Con la configuración de fábrica de Arch, cancelar cuenta como intento fallido, y tres en 15 minutos bloquean la cuenta durante 10
- **Apagado de pantalla sin uso** opcional (desactivado de fábrica) e interruptor de **mantener despierto**
- **Un solo panel de inicio** al pulsar la hora: calendario, interruptores, volumen, reproductor, resumen y acciones de sesión
- **Volumen por sonido**: silencia o ajusta cada vídeo o programa por separado, y pausa cada reproductor abierto
- **Batería del ratón** para los Attack Shark (receptor `1d57`), con aviso cuando queda poca. Necesita permiso de lectura sobre `/dev/hidraw*` con una regla udev; la shell solo escucha y nunca escribe en el ratón
- Módulo de **bandeja del sistema**: arrastra un icono para ordenarlo, o fuera de la bandeja para llevarla entera a otro punto de la barra; con clic derecho sale el menú de la aplicación y, además, abrir, mover, cerrar y forzar cierre
- Módulo de **micrófono**: silencio, volumen y qué programas lo usan. Atajo: `qs -p . ipc call microphone toggleMute`
- Módulo de **actualizaciones** (necesita `pacman-contrib`): cuántos paquetes de los repositorios hay pendientes, cuáles son y un botón que ejecuta `sudo pacman -Syu` en tu terminal. Comprueba cada dos horas, solo mientras el módulo está en la barra. Los paquetes de AUR no se cuentan
- **Clima** opcional en la isla (desactivado de fábrica): eliges la ciudad y se envían coordenadas redondeadas a [Open-Meteo](https://open-meteo.com/) (datos con licencia CC BY 4.0, gratis para uso no comercial)
- Tres estilos de barra: **integrada**, **flotante** y **cápsula**, arriba o abajo, más **autoocultar**, espacio reservado opcional, superficie completa/desnuda y sombra suave
- Control total de la geometría: margen exterior horizontal/vertical, padding interior, altura, opacidad, grosor del borde y radio de esquinas
- **Estilos de workspaces**: números, puntos, barras o anillos, con detección del activo por monitor
- **Estilos de indicadores**: icono o anillo de progreso, con cifras siempre, al pasar el puntero o nunca
- **Layouts rápidos**: isla, agrupada, extendida, minimal y bisel
- **Editor de módulos drag-and-drop**: mueve launcher, workspaces, reloj, fecha, CPU, RAM, batería, volumen, media, notificaciones y ajustes entre izquierda, centro y derecha
- **Fondos de vídeo** (`.mp4`, `.webm`, `.mkv`) desde la misma galería, con su propia paleta (necesita `mpvpaper` y `ffmpeg`)
- **Paleta adaptativa al wallpaper**: muestrea el fondo activo (`awww`, `swww` o `hyprpaper`) con ImageMagick y tiñe barra, overlays y acentos
- **Dynamic island**: la cápsula central abre un panel dinámico con calendario, sistema, batería, audio, media MPRIS y notificaciones de SwayNC
- **Módulos de media y notificaciones**: controles MPRIS en la isla e integración con SwayNC sin reemplazar tu daemon de notificaciones
- **Widgets de escritorio** opcionales: reloj grande y tarjeta de sistema que se pueden arrastrar y escalar sobre el fondo
- **Esquinas de pantalla redondeadas** opcionales para un bisel más suave
- Basado en el framework de Quickshell

## Pendiente para v1

Dopamine sigue siendo una beta personal. Esto queda apuntado para después; todavía no está implementado.

- **Empaquetado e instalación:** PKGBUILD y paquete AUR, ruta de instalación del sistema y desinstalador.
- **Estado fiable:** Pomodoro que sobreviva a reinicios y suspensión, notas editables con fechas y recordatorios, copia/importación de ajustes y reinicio por secciones, y layouts por monitor.
- **Notificaciones:** servidor nativo de Quickshell o historial, acciones y reglas por aplicación de SwayNC.
- **Centro de control:** listas de redes y dispositivos Bluetooth, conectar/desconectar, VPN, brillo y confirmación antes de suspender.
- **Bandeja y launcher:** iconos de bandeja en la barra con estado de atención y fallback de iconos; búsqueda de archivos/ventanas/web, historial y frecuencia en el launcher.
- **Portapapeles y Pomodoro:** favoritos en el portapapeles; estadísticas, sonidos, vínculo con tareas, DND automático y acciones en el Pomodoro.
- **Accesibilidad e i18n:** traducciones Qt e interfaz completa en inglés, navegación por teclado con foco visible, etiquetas para lectores de pantalla y modo de alto contraste.
- **Sesión y sistema:** servicio de usuario systemd o instalador con reinicio, manejo de suspensión/bloqueo/hotplug de monitores, OSD de volumen y brillo, teclas multimedia e inhibición de idle mientras corre un Pomodoro.
- **`dopamine doctor`:** comprueba dependencias, versiones de Quickshell/Hyprland/Qt, reglas de blur, autostart y configuración.
- **Arquitectura y pruebas:** dividir los componentes QML grandes, documentar la API de servicios, añadir pruebas automáticas, qmllint y CI en Arch/CachyOS/EndeavourOS/Manjaro y varias versiones de Hyprland.
- **Seguridad y privacidad:** cifrado opcional de notas y portapapeles, limpieza al cerrar sesión, opción documentada para desactivar la carátula de YouTube y copias de seguridad antes de tocar configuraciones de terminal.
- **Producto y comunidad:** onboarding inicial, tooltips para gestos ocultos, roadmap público, plantillas de issues, CONTRIBUTING, capturas/GIF y política de versiones.

**Top cinco antes de v1:** empaquetado + instalador + doctor; estado duradero (Pomodoro, notas, ajustes, multimonitor); notificaciones nativas o integración completa con SwayNC; accesibilidad, teclado y traducciones; pruebas/CI y refactor de componentes.

**No previsto para v1:** CalDAV, marketplace de plugins, pantalla de bloqueo propia, sincronización móvil e IA.

## Inicio rápido

### Instalar en Arch, CachyOS y derivadas

```sh
git clone https://github.com/Alan-sastre/Dopamine ~/Documentos/Dopamine
~/Documentos/Dopamine/install.sh
```

El instalador usa `pacman` para los paquetes, pregunta antes de poner los opcionales y añade a Hyprland el arranque, los atajos y el desenfoque mediante `~/.config/hypr/dopamine.lua`, con copia de seguridad de `hyprland.lua`. Sus atajos sustituyen a los que tengas en las mismas teclas. Si tu `hyprland.lua` ya arranca Dopamine, no lo toca. Después, cierra la sesión y vuelve a entrar. Los fondos van en `Wallpapers`, dentro de tu carpeta de imágenes.

Para deshacerlo, borra la línea `require("dopamine")` de `hyprland.lua` y el archivo `dopamine.lua`.

Para cambiar de equipo, copia también `~/.config/dopamine` (ajustes) y `~/.local/state/dopamine` (notas, notificaciones e historial del portapapeles; es privado, no lo publiques).

### A mano

Requisitos: [Quickshell](https://quickshell.org) 0.3.2+, PipeWire, UPower y Hyprland. La sincronización con el wallpaper también necesita ImageMagick (`magick` o `convert`) y un daemon de fondos (`awww`, `swww` o `hyprpaper`). El panel de media usa cualquier reproductor compatible con MPRIS. Dopamine gestiona las notificaciones: no ejecutes a la vez SwayNC, mako ni dunst.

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

- **Apariencia**: tema, color de acento, sincronización con el wallpaper, fuentes de interfaz y monoespaciada, escala de texto e idioma
- **Barra**: estilo integrado/flotante/cápsula, posición arriba/abajo, altura, opacidad de la barra y de los widgets, colores fijos para la barra, los widgets, el texto, lo destacado, los escritorios ocupados y las ondas de la música, margen exterior X/Y, padding interior, grosor del borde, radio, superficie completa/desnuda, autoocultar, espacio reservado, sombra, cantidad de workspaces, estilo de workspaces, estilo de indicadores y separadores
- **Módulos**: arrastra módulos entre izquierda, centro y derecha o pulsa uno para añadirlo, reordénalos, ocúltalos o restablece el layout; media y notificaciones están disponibles como módulos; activa y escala los widgets de escritorio
- **Isla**: activa la isla dinámica, muestra u oculta media y notificaciones, abre la isla, alterna No molestar de SwayNC o abre su centro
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
qs -p ~/Documentos/Dopamine ipc call launcher section emojis  # files, clipboard, emojis
qs -p ~/Documentos/Dopamine ipc call nightlight toggle  # on, off, status, temperature 4000
qs -p ~/Documentos/Dopamine ipc call awake toggle  # on, off, status
qs -p ~/Documentos/Dopamine ipc call weather refresh  # status
qs -p ~/Documentos/Dopamine ipc call media toggle  # next, previous
qs -p ~/Documentos/Dopamine ipc call overview toggle

# Capturas: selector, pantalla entera
qs -p ~/Documentos/Dopamine ipc call capture select
qs -p ~/Documentos/Dopamine ipc call capture screen
qs -p ~/Documentos/Dopamine ipc call capture record
qs -p ~/Documentos/Dopamine ipc call capture text

# Panel de ajustes
qs -p ~/Documentos/Dopamine ipc call settings toggle
qs -p ~/Documentos/Dopamine ipc call settings setTheme catppuccin-mocha
qs -p ~/Documentos/Dopamine ipc call settings setAccent "#7aa2f7"
qs -p ~/Documentos/Dopamine ipc call settings setWallpaperSync true
qs -p ~/Documentos/Dopamine ipc call settings setDesktopWidgets true
qs -p ~/Documentos/Dopamine ipc call settings reset

# Dynamic island
qs -p ~/Documentos/Dopamine ipc call island toggle
qs -p ~/Documentos/Dopamine ipc call island openPanel media
qs -p ~/Documentos/Dopamine ipc call island panel clock

# Notificaciones de SwayNC
qs -p ~/Documentos/Dopamine ipc call notifications toggleDnd
qs -p ~/Documentos/Dopamine ipc call notifications open
qs -p ~/Documentos/Dopamine ipc call notifications clear

# Paleta del wallpaper
qs -p ~/Documentos/Dopamine ipc call wallpaper refresh

# Volumen
qs -p ~/Documentos/Dopamine ipc call audio setVolume 40
```

Ejemplo de atajos en Hyprland:

```lua
hl.bind("SUPER + SPACE", hl.dsp.exec_cmd("qs -p ~/Documentos/Dopamine ipc call launcher toggle"))
hl.bind("SUPER + period", hl.dsp.exec_cmd("qs -p ~/Documentos/Dopamine ipc call launcher section emojis"))
hl.bind("SUPER + TAB", hl.dsp.exec_cmd("qs -p ~/Documentos/Dopamine ipc call overview toggle"))
hl.bind("SUPER + P", hl.dsp.exec_cmd("qs -p ~/Documentos/Dopamine ipc call capture select"))
hl.bind("Print", hl.dsp.exec_cmd("qs -p ~/Documentos/Dopamine ipc call capture screen"))
hl.bind("SUPER + SHIFT + P", hl.dsp.exec_cmd("qs -p ~/Documentos/Dopamine ipc call capture record"))
hl.bind("SUPER + SHIFT + T", hl.dsp.exec_cmd("qs -p ~/Documentos/Dopamine ipc call capture text"))
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("qs -p ~/Documentos/Dopamine ipc call media toggle"))
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("qs -p ~/Documentos/Dopamine ipc call media next"))
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("qs -p ~/Documentos/Dopamine ipc call media previous"))
hl.bind("SUPER + S", hl.dsp.exec_cmd("qs -p ~/Documentos/Dopamine ipc call settings toggle"))
```

## Estructura del repositorio

```
dopamine/
  ├── install.sh                 # Instalador para Arch y derivadas
  ├── shell.qml                  # Entrada principal
  ├── Config/
  │   ├── Colors.qml             # Colores, fuentes y geometría reactivos
  │   ├── Modules.qml            # Catálogo y metadatos de módulos de barra
  │   ├── Settings.qml           # Ajustes persistentes (JSON)
  │   ├── Themes.qml             # Paletas incluidas y presets de acento
  │   ├── Wallpaper.qml          # Extracción de la paleta del wallpaper activo
  │   └── qmldir
  ├── Services/
  │   ├── Audio.qml              # Volumen nativo con PipeWire
  │   ├── Clock.qml              # Fecha y hora localizadas
  │   ├── Hyprland.qml           # Workspaces / ventanas de Hyprland
  │   ├── Media.qml              # Estado y controles MPRIS
  │   ├── Notifications.qml      # Contador, DND y acciones de SwayNC
  │   ├── SystemInfo.qml         # CPU, RAM, batería
  │   ├── UI.qml                 # Estado de overlays + IPC de launcher/ajustes/isla
  │   ├── Workspaces.qml         # Escritorios y ventanas de Hyprland
  │   ├── Capture.qml            # Capturas de pantalla: pasos, guardado y tarjeta
  │   ├── Files.qml              # Búsqueda de archivos por nombre
  │   ├── Emojis.qml             # Emojis y últimos usados
  │   ├── NightLight.qml         # Luz nocturna con hyprsunset
  │   ├── Idle.qml               # Apagado de pantalla y mantener despierto
  │   ├── Weather.qml            # Clima de Open-Meteo
  │   ├── ScriptQueue.qml        # Cola de acciones de los scripts
  │   ├── Launcher.qml           # Proxy de compatibilidad del launcher
  │   └── qmldir
  ├── Widgets/
  │   ├── Launcher.qml           # Overlay del launcher de aplicaciones
  │   ├── SettingsPanel.qml      # Overlay de personalización
  │   ├── Dock.qml               # Dock (DockItem, DockMenu)
  │   ├── DynamicIsland.qml      # Paneles de la isla (inicio, reloj, media…)
  │   ├── DesktopWidgets.qml     # Reloj y sistema opcionales sobre el fondo
  │   ├── AuthPrompt.qml         # Contraseña de administrador (polkit)
  │   ├── ScreenCorners.qml      # Esquinas de pantalla redondeadas opcionales
  │   ├── controls/              # Toggle, Slider, Segmented, ModuleEditor…
  │   ├── panels/                # Contenido de la isla y los popovers (inicio, música, notas…)
  │   ├── launcher/              # Secciones del launcher: archivos, portapapeles y emojis
  │   ├── overview/              # Vista de escritorios: rejilla, tarjetas y miniaturas
  │   ├── settings/              # Apariencia, Barra, Módulos, Isla, Launcher, Avanzado
  │   └── qmldir
  └── Modules/
      └── bar/
          ├── Bar.qml            # Barra principal
          ├── BarModule.qml      # Renderiza un módulo configurable
          ├── LeftSection.qml    # Fila de módulos izquierda
          ├── CenterSection.qml  # Cápsula central / fila de módulos
          ├── RightSection.qml   # Fila de módulos derecha
          └── qmldir
```

## Changelog

### v0.14.0

- **Añadida** una papelera para notas y tareas: al borrar un elemento o limpiar las completadas se puede recuperar, con restaurar, borrado permanente y vaciar papelera.
- **Añadido** un widget de VPN que muestra si hay un túnel conectado, su nombre/tipo e IP, con la IP local como alternativa.
- **Añadido** un widget de GPU y métricas de GPU en el panel de sistema.
- **Añadida** una lista de procesos en el panel de sistema con actualizar, cerrar ordenadamente y forzar cierre.
- **Corregido** el icono de la bandeja de Steam que se veía como un cuadrado magenta, cargando los iconos a 16px y mostrando un sustituto genérico si fallan.

### v0.13.0

- **Added** reusable notification cards with urgency accents, app icons, action buttons and compact mode for popups, the bell popover and the island.
- **Added** anchored island panels: system, GitHub, notes, Pomodoro and other detail panels open under their bar icon instead of the screen centre.
- **Improved** the island media panel to always show the album cover, with an album line and a clear fallback when the player does not report one.
- **Improved** the calendar month arrows so previous/next navigation is visible in both the home and clock panels.
- **Fixed** duplicate notification popups when opening the notification list.

### v0.12.0

- **Added** a native notification daemon (Quickshell NotificationServer) replacing SwayNC, with a real notification list in the bar popover and island, dismiss actions and temporary corner popups.
- **Added** month navigation to the island calendar, with previous/next controls and a Today shortcut.
- **Improved** the media panel: the album cover is always visible, the album line falls back to the player identity and the animated wave stays available.
- **Changed** the SwayNC autostart and notification keybind: SUPER+N now opens Dopamine's notification centre.

### v0.11.0

- **Added** a settings search box with accent-insensitive matching, page icons and quick navigation; press `/` to focus it and `Escape` to clear it.
- **Documented** the pending v1 roadmap: packaging/AUR, durable state, native notifications, accessibility/i18n, tests/CI, security and community work.

### v0.10.0

- **Added** a control centre popover with Wi-Fi, Bluetooth, Do Not Disturb, power profile, volume, lock/suspend and shortcuts.
- **Added** a system tray bar module with click, right-click DBusMenu and scroll support.
- **Added** calculator and quick commands to the launcher (`=8*3-4`, settings, notes, pomodoro, wallpaper, lock, suspend…).
- **Added** persistent notes and tasks with add, complete, delete and clear-done.
- **Added** a customizable Pomodoro with focus/short/long durations, interval, auto-start and notifications.
- **Added** IPC search for the launcher and quick documentation for the new modules.

### v0.9.0

- **Added** configurable wallpaper folders from Appearance, with a native folder picker and live scan.
- **Added** a larger island home with an embedded month calendar and every quick widget in one place.
- **Added** transport controls (previous, play/pause, next) to the music widget in the bar.
- **Added** song-aware wave animation: each track gets its own rhythm and the wave follows playback.
- **Added** a draggable settings scrollbar in a reserved gutter.
- **Added** a Terminal settings page with a live preview and managed Ghostty configuration (font, size, opacity and padding).
- **Added** launcher opacity and connected SUPER + A to the Dopamine launcher.
- **Changed** the clock module to open the island home instead of the calendar.
- **Improved** the island home layout and spacing.

### v0.8.0

- **Added** a wallpaper gallery inside the island with animated transitions through `awww`, plus a shortcut from the home panel.
- **Added** an anchored clipboard popover so the history opens next to its bar widget instead of the centre.
- **Added** media display styles: cover art, title only or animated sound waves, with a YouTube thumbnail fallback when the local cover is missing.
- **Added** illustrated pickers for bar style, position, workspaces and indicator shape, so every visual choice has a preview.
- **Added** a GitHub row and clipboard row in the island home panel, with visibility switches.
- **Added** a collapse chevron to the volume widget in every mode.
- **Fixed** reserved bar space being lost while the bar is auto-hidden.
- **Fixed** the settings scrollbar overlapping text and increased spacing across every page.

### v0.7.0

- **Added** illustrated live previews in Appearance and Bar, plus miniature style pickers for every widget in Modules.
- **Added** anchored popovers for media, volume, notifications and battery. They open next to their bar icon instead of the centre island and can be disabled.
- **Added** a global animations switch, a 12/24-hour clock format and independent opacity sliders for menus and large panels.
- **Added** collapsible volume modes: always expanded, expand on hover or compact with a pinned slider.
- **Added** an animated sound equalizer and selectable CPU/RAM visuals (default, bars or pulse).
- **Improved** the settings panel with wider spacing, larger rows and clearer sections.
- **Fixed** the volume island panel and popover controls so text buttons keep their full hit area.

### v0.6.0

- **Añadido** widget de actividad de GitHub: total anual en la barra y panel con las últimas 30 semanas, racha, hoy y récord personal.
- **Añadido** widget de historial de portapapeles con un watcher nativo de `wl-paste`, 40 entradas sin duplicados, vista previa, copiar, borrar y vaciar. Se ignoran las ofertas de gestores de contraseñas.
- **Añadidos** paneles de isla con altura según el contenido, material translúcido, sombra suave, esquinas redondeadas y animación de apertura.
- **Añadido** acceso al calendario desde el panel de inicio y la cápsula central ahora siempre abre el panel de inicio (clic izquierdo o central).
- **Añadida** inserción exacta al arrastrar módulos, con una línea de acento que marca la posición.
- **Mejorada** la carátula de media con esquinas redondeadas y un sustituto cuando falta la imagen.
- **Mejorado** el ancho del slider de volumen y el espaciado general de la barra.
- **Eliminados** los indicadores de energía/AC sin sentido en equipos sin batería.
- **Corregido** el recorte de los botones inferiores de la isla y los objetivos de clic inconsistentes de la cápsula central.

### v0.5.0

- **Añadido** autoocultar de la barra con una franja fina para revelarla, espacio reservado opcional, superficie completa/desnuda y sombra suave en barras flotantes.
- **Añadidos** estilos de workspaces: números, puntos, barras y anillos, manteniendo la detección del activo por monitor y los números siempre visibles.
- **Añadidos** estilos de indicadores: icono o anillo de progreso, con cifras siempre, al pasar el puntero o nunca; CPU, RAM, batería y volumen siguen el mismo ajuste.
- **Añadidos** layouts rápidos: isla, agrupada, extendida, minimal y bisel.
- **Añadidas** esquinas de pantalla redondeadas opcionales con radio configurable.
- **Añadida** una isla dinámica con paneles de inicio, calendario, sistema, batería, audio, media y notificaciones, altura animada y navegación atrás/cerrar.
- **Añadido** soporte MPRIS (`Services/Media.qml`): título, artista, álbum, carátula, progreso, play/pausa, anterior y siguiente.
- **Añadida** integración con SwayNC (`Services/Notifications.qml`): contador activo, No molestar, abrir/cerrar y limpiar sin reemplazar el daemon de notificaciones.
- **Añadidos** media y notificaciones como módulos de la barra.
- **Añadida** una página Isla en el panel de ajustes para visibilidad, media, notificaciones y acciones rápidas de SwayNC.
- **Mejorado** el volumen para poder ocultar el porcentaje sin perder el botón de mute ni el slider.
- **Corregido** el solapamiento de la tarjeta de notificaciones de la isla con sus botones.

### v0.4.0

- **Añadida** paleta adaptativa al wallpaper (`Config/Wallpaper.qml`): lee el fondo activo de `awww`, `swww` o `hyprpaper` y extrae superficies, texto y acentos con ImageMagick.
- **Añadido** toggle de sincronización en vivo y extracción manual de la paleta desde la página Apariencia.
- **Añadidos** controles completos de geometría de la barra: margen exterior horizontal/vertical, padding interior, opacidad, grosor del borde, radio y estilo cápsula.
- **Añadido** catálogo de módulos y layout configurable izquierda/centro/derecha.
- **Añadido** editor de módulos drag-and-drop con reordenación, visibilidad, módulos sin colocar y reinicio del layout.
- **Añadido** dynamic island que se expande desde la cápsula central con hora, fecha, sistema, volumen y atajos.
- **Añadidos** widgets de escritorio opcionales: reloj y tarjeta de sistema con posición arrastrable, persistente y escala.
- **Corregido** que la tira de workspaces creciera con workspaces persistentes altos; ahora sigue la cantidad configurada más los ocupados o activos.
- **Mejorado** el fondo de la barra con margen, padding, borde y radio independientes para estilos integrado, flotante y cápsula.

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
