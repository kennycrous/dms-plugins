import QtQuick
import qs.Common
import qs.Services
import qs.Widgets
import qs.Modules.Plugins

// Minimal bar widget plugin.
// Defines both horizontal and vertical pill variants for DankBar.
PluginComponent {
    id: root

    // Shown when DankBar is in horizontal mode (top/bottom)
    property Component horizontalBarPill: DankBarPill {
        pillContent: Text {
            text: "👋 Hello!"
            color: Theme.text
            font.pixelSize: 14
            font.family: Theme.fontFamily
        }
    }

    // Shown when DankBar is in vertical mode (left/right)
    property Component verticalBarPill: DankBarPill {
        pillContent: Text {
            text: "👋"
            color: Theme.text
            font.pixelSize: 16
            font.family: Theme.fontFamily
        }
    }
}
