import QtQuick
import qs.Common
import qs.Widgets
import qs.Modules.Plugins

// Minimal launcher plugin.
// Triggered by typing "!" in Spotlight search.
// Provides static items — replace with your own logic.
PluginComponent {
    id: root

    // Return items matching the user's query.
    // Called each time the search text changes after the trigger prefix.
    function getItems(query) {
        var items = [
            { title: "Say Hello",       description: "Prints hello to the console",  icon: "waving_hand" },
            { title: "Open Terminal",    description: "Launch the default terminal",  icon: "terminal" },
            { title: "Take Screenshot",  description: "Capture the screen",           icon: "screenshot_monitor" }
        ];

        if (query.length === 0) return items;

        var lower = query.toLowerCase();
        return items.filter(function(item) {
            return item.title.toLowerCase().includes(lower) ||
                   item.description.toLowerCase().includes(lower);
        });
    }

    // Called when the user selects an item.
    // `item` is the object from getItems().
    function executeItem(item) {
        switch (item.title) {
        case "Say Hello":
            console.log("Hello from ExampleLauncher plugin!");
            break;
        case "Open Terminal":
            Qt.openUrlExternally("x-terminal-emulator:");
            break;
        case "Take Screenshot":
            ProcessHelper.exec("dms screenshot");
            break;
        }
    }
}
