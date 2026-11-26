pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Scope {
    readonly property string compositor: {
        if (Quickshell.env("NIRI_SOCKET"))
            return "niri"
        if (Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE"))
            return "hyprland"
        if (Quickshell.env("MANGO_INSTANCE_SIGNATURE"))
            return "mango"
        return "unknown"
    }

    readonly property var windows: {
        if (compositor === "niri")
            return Niri.windows
        if (compositor === "hyprland")
            return []
        if (compositor === "mango")
            return []
    }

    signal focusWindowRequested(var windowId)
    onFocusWindowRequested: function(windowId) {
        if (compositor === "niri")
            Niri.focusWindowRequested(windowId)
        if (compositor === "hyprland")
            return []
        if (compositor === "mango")
            return []
    }

    function launchApp(appId) {
        const entry = DesktopEntries.heuristicLookup(appId)

        if (entry) {
            console.log("Launching", entry.id, entry.name)
            entry.execute()
        } else {
            console.warn("No desktop entry found for:", appId)
        }
    }

    function closeApp(windowId) {
        if (compositor === "niri") {
            Niri.focusWindowRequested(windowId)
            Niri.closeWindowRequested()
        } if (compositor === "hyprland")
            return []
        if (compositor === "mango")
            return []
    }
}
