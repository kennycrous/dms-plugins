# dms-widgets

Personal collection of [Dank Material Shell](https://github.com/AvengeMedia/DankMaterialShell) plugins.

## What is a DMS Plugin?

DMS plugins are **QML components** that extend the desktop shell. Each plugin lives in its own directory with a `plugin.json` manifest and one or more `.qml` files. Plugins are installed to `~/.config/DankMaterialShell/plugins/`.

## Plugin Types

| Type | Capability | Purpose |
|------|-----------|---------|
| `widget` | `dankbar-widget` | Appears in DankBar (top/side bar) |
| `widget` | `control-center` | Appears in the Control Center quick settings |
| `desktop` | `desktop-widget` | Rendered on the desktop background layer |
| `launcher` | `launcher` | Extends Spotlight search with custom items |
| `daemon` | `daemon`, `watch-events` | Background service, no UI |
| `composite` | *(multiple)* | Combines several of the above in one plugin |

## Repo Structure

```
dms-widgets/
├── plugins/
│   ├── hello-bar/           # Example bar widget
│   │   ├── plugin.json
│   │   └── HelloBar.qml
│   └── example-launcher/    # Example launcher plugin
│       ├── plugin.json
│       └── ExampleLauncher.qml
├── scripts/
│   └── validate-plugins.sh  # Validate all plugin.json files
├── .editorconfig
├── .gitignore
└── README.md
```

## Quick Start: Creating a New Plugin

### 1. Create the directory

```bash
mkdir -p plugins/my-cool-widget
```

### 2. Create `plugin.json`

Every plugin needs a manifest. Here's a minimal bar widget example:

```json
{
  "id": "myCoolWidget",
  "name": "My Cool Widget",
  "description": "Does something cool in the bar",
  "version": "1.0.0",
  "author": "kenny",
  "icon": "widgets",
  "type": "widget",
  "component": "./MyCoolWidget.qml",
  "capabilities": ["dankbar-widget"],
  "permissions": []
}
```

**Key fields:**

- **`id`** — Unique camelCase identifier (used by IPC and settings)
- **`name`** — Human-readable display name
- **`type`** — One of: `widget`, `launcher`, `daemon`, `desktop`, `composite`
- **`component`** — Path to the main QML file (relative to plugin dir)
- **`settings`** — *(optional)* Path to a settings QML panel
- **`capabilities`** — What surfaces the plugin uses
- **`permissions`** — e.g. `["settings_read", "settings_write"]`
- **`icon`** — Material Symbols icon name (see [fonts.google.com/icons](https://fonts.google.com/icons))

### 3. Create the QML component

```qml
import QtQuick
import qs.Common
import qs.Services
import qs.Widgets
import qs.Modules.Plugins

PluginComponent {
    id: root

    // Bar widget surfaces — define both for horizontal and vertical bars
    property Component horizontalBarPill: DankBarPill {
        pillContent: Text {
            text: "Hello!"
            color: Theme.text
            font.pixelSize: 14
        }
    }

    property Component verticalBarPill: DankBarPill {
        pillContent: Text {
            text: "Hi!"
            color: Theme.text
            font.pixelSize: 14
        }
    }
}
```

### 4. Install for testing

Symlink your plugin into the DMS plugins directory:

```bash
ln -sf "$(pwd)/plugins/my-cool-widget" \
       ~/.config/DankMaterialShell/plugins/my-cool-widget
```

Then enable it:
1. Open **Settings → Plugins**
2. Click **Scan for Plugins**
3. Toggle the plugin on
4. Restart shell: `dms restart`

## Development Workflow

### Live Reload

Reload a plugin at runtime without restarting the shell:

```bash
dms ipc call plugins reload myCoolWidget
```

### Check Plugin Status

```bash
dms ipc call plugins list
```

### View Logs

Run the shell from a terminal to see QML errors and `console.log()` output:

```bash
dms kill && dms run
```

### Validate Manifests

```bash
./scripts/validate-plugins.sh
```

## Plugin Type Templates

### Launcher Plugin

```json
{
  "id": "myLauncher",
  "name": "My Launcher",
  "type": "launcher",
  "component": "./MyLauncher.qml",
  "trigger": "#",
  "capabilities": ["launcher"]
}
```

The `trigger` field is the prefix character that activates your launcher in Spotlight (e.g. `"#"`, `"!"`, or `""` for always-visible).

### Daemon Plugin

```json
{
  "id": "myDaemon",
  "name": "My Daemon",
  "type": "daemon",
  "component": "./MyDaemon.qml",
  "capabilities": ["daemon", "watch-events"]
}
```

### Desktop Widget

```json
{
  "id": "myDesktopWidget",
  "name": "My Desktop Widget",
  "type": "desktop",
  "component": "./MyDesktopWidget.qml",
  "capabilities": ["desktop-widget"]
}
```

### Composite Plugin (DMS ≥ 1.5)

```json
{
  "id": "myComposite",
  "name": "My Composite Plugin",
  "type": "composite",
  "components": {
    "daemon": "./MyDaemon.qml",
    "widget": "./MyBarWidget.qml",
    "desktop": "./MyDesktopWidget.qml"
  },
  "capabilities": ["daemon", "dankbar-widget", "desktop-widget"]
}
```

Note: composite plugins use `"components"` (plural) with a map, not `"component"`.

## IDE Setup

For QML autocompletion, clone the DMS repo and develop against it:

```bash
git clone https://github.com/AvengeMedia/DankMaterialShell.git ~/repos/DankMaterialShell
cd ~/repos/DankMaterialShell/quickshell
touch .qmlls.ini
qs -p .    # Press Ctrl+C after it starts — generates QML language server config
```

### VSCode

Install the [QML Extension](https://marketplace.visualstudio.com/items?itemName=TheQtCompany.qt-qml) and add to settings:

```json
{
  "qt-qml.doNotAskForQmllsDownload": true,
  "qt-qml.qmlls.customExePath": "/usr/lib/qt6/bin/qmlls"
}
```

## Useful Resources

- **Official Docs:** [danklinux.com/docs/dankmaterialshell/plugins-overview](https://danklinux.com/docs/dankmaterialshell/plugins-overview)
- **Dev Guide:** [danklinux.com/docs/dankmaterialshell/plugin-development](https://danklinux.com/docs/dankmaterialshell/plugin-development)
- **Example Plugins:** [github.com/AvengeMedia/DankMaterialShell/tree/master/quickshell/PLUGINS](https://github.com/AvengeMedia/DankMaterialShell/tree/master/quickshell/PLUGINS)
- **Official Plugins:** [github.com/AvengeMedia/dms-plugins](https://github.com/AvengeMedia/dms-plugins)
- **Plugin Registry:** [plugins.danklinux.com](https://plugins.danklinux.com)
- **Registry Source:** [github.com/AvengeMedia/dms-plugin-registry](https://github.com/AvengeMedia/dms-plugin-registry)
- **Quickshell Docs:** [quickshell.org](https://quickshell.org/)
- **Material Icons:** [fonts.google.com/icons](https://fonts.google.com/icons)

## Publishing to the Plugin Registry

1. Create a public GitHub repository for your plugin
2. Include `plugin.json`, a README, and screenshots
3. Validate your manifest against `plugin-schema.json`
4. Submit a PR to [dms-plugin-registry](https://github.com/AvengeMedia/dms-plugin-registry)
5. The site rebuilds automatically on merge

## License

MIT
