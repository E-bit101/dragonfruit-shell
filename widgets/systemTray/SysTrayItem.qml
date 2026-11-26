import Quickshell
import QtQuick
import Quickshell.Services.SystemTray
import "../../util"
import "../"

BasicWidget {
    required property SystemTrayItem trayItem
    required property QtObject parentWindow

    width: cfg.dock.height * 0.75 - 8
    height: cfg.dock.height * 0.75 - 8
    radius: cfg.absBorderRadius / 1.5

    Image {
        id: appIcon
        anchors.centerIn: parent
        height: parent.height - 6
        width: parent.width - 6

        source: trayItem.icon
    }

    onClicked: {
        trayItem.activate()
    }
    onRightClicked: {
        trayMenu.open()
    }
    onMiddleClicked: {
        trayItem.secondaryActivate()
    }

    QsMenuAnchor {
        id: trayMenu

        menu: trayItem.menu

        anchor.item: parent

        // Center horizontally, align vertically to top
        anchor.edges: 
            cfg.dock.side === "left" ? Edges.Right :
            cfg.dock.side === "right" ? Edges.Left :
            cfg.dock.side === "top" ? Edges.Bottom :
            Edges.Top

        // Expand upwards
        anchor.gravity: anchor.edges
        anchor.margins {
            top: cfg.dock.side === "bottom" ? -8 : 0
            bottom: cfg.dock.side === "top" ? -8 : 0
            left: cfg.dock.side === "right" ? -8 : 0
            right: cfg.dock.side === "left" ? -8 : 0
        }

        // Slide to fit the screen without flipping down
        anchor.adjustment: PopupAdjustment.SlideX | PopupAdjustment.SlideY
    }
}