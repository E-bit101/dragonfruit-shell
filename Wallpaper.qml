import Quickshell 
import Quickshell.Io
import QtQuick

Scope {
    id: root
    property string time

    Variants {
        model: Quickshell.screens;
        
        delegate: Component {

            PanelWindow {
                color: "#111111"
                required property var modelData
                screen: modelData
                
                aboveWindows: false
                exclusionMode: ExclusionMode.Ignore

                anchors {
                    bottom: true
                    left: true
                    right: true
                    top: true
                }

                Image {
                    width: parent.width
                    height: parent.height
                    source: Properties.config.wallpaper
                    fillMode: Image.PreserveAspectCrop
                }
            }

        }
    }
}