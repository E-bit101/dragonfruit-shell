import Quickshell
import QtQuick
import QtQuick.Effects
import "../util"

BasicWidget {
    required property string iconName
    property int active: 0

    implicitHeight: cfg.dock.height - dockPadding
    implicitWidth: cfg.dock.height - dockPadding
    radius: cfg.absBorderRadius / 1.5

    Rectangle {
        visible: active > 0
        width: cfg.dock.vertical ? 2 : 10
        height: cfg.dock.vertical ? 10 : 2
        color: Generic.mixColors(cfg.textColor, "#88888888", 0.3)
        anchors.centerIn: parent
        transform: Translate {
            x: cfg.dock.side == "right" ? appIcon.width / 2 + 3 : cfg.dock.side == "left" ? appIcon.width / -2 - 3 : 0
            y: cfg.dock.side == "bottom" ? appIcon.height / 2 + 3 : cfg.dock.side == "top" ? appIcon.height / -2 - 3 : 0
        }
        radius: 100
    }

    Image {
        id: appIcon
        anchors.centerIn: parent
        height: parent.height - 6
        width: parent.width - 6

        visible: false

        source: {
            const entry = DesktopEntries.heuristicLookup(iconName)
            return entry ? Quickshell.iconPath(entry.icon, "") : ""
        }

        Component.onCompleted: {
            Qt.callLater(() => {
                appIcon.source = Qt.binding(() => {
                    const entry = DesktopEntries.heuristicLookup(iconName)
                    return entry ? Quickshell.iconPath(entry.icon, "") : ""
                })
            })
        }
    }

    Item {
        id: mask
        anchors.fill: appIcon
        layer.enabled: true
        visible: false

        Rectangle {
            anchors.fill: parent
            // radius: cfg.absBorderRadius / 1.5
            color: "white"
        }
    }

    MultiEffect {
        source: appIcon
        anchors.fill: appIcon
        maskEnabled: true
        maskSource: mask
    }
}