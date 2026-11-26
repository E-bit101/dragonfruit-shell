pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
    property int dockPadding: config.dock.height < 30 ? config.dock.height / 6 : config.dock.height / 4

    property JsonAdapter config: config

    FileView {
        path: Qt.resolvedUrl("./config.json")
        watchChanges: true
        onFileChanged: reload()

        JsonAdapter {
            id: config

            property JsonObject light: JsonObject {
                property string accentColor: "#ff00ff"
                property string backgroundColor: "#ff00ff"
                property string borderColor: "#ff00ff"
                property string textColor: "#ff00ff"
                property string wallpaper: ""
            }

            property JsonObject dark: JsonObject {
                property string accentColor: "#ff00ff"
                property string backgroundColor: "#ff00ff"
                property string borderColor: "#ff00ff"
                property string textColor: "#ff00ff"
                property string wallpaper: ""
            }

            property JsonObject dock: JsonObject {
                property int floatDistance: 0
                property bool expandToEdge: true
                property int height: 42
                property string side: "bottom"
                property bool vertical: side === "left" || side === "right"
            }

            property bool darkTheme: true
            property string accentColor: darkTheme ? dark.accentColor : light.accentColor
            property string backgroundColor: darkTheme ? dark.backgroundColor : light.backgroundColor
            property string textColor: darkTheme ? dark.textColor : light.textColor
            property string wallpaper: darkTheme ? dark.wallpaper : light.wallpaper

            property string borderColor: darkTheme ? dark.borderColor : light.borderColor
            property real borderWidth: 0
            property real borderRadius: 0
            property real absBorderRadius: Math.abs(borderRadius)
            property bool showSeconds: false
        }
    }
}