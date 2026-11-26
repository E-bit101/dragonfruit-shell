import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Shapes
import QtQuick.Layouts
import Quickshell.Services.SystemTray
import "../"
import "../../util"

BasicWidget {
    id: w

    implicitWidth: cfg.dock.vertical ? cfg.dock.height : content.width + radius + 5
    implicitHeight: cfg.dock.vertical ? content.height + radius + 5 : cfg.dock.height - dockPadding
    radius: cfg.dock.vertical ? 0 : cfg.absBorderRadius / 1.5

    component RectRegion: Region {
        property rect g
        x: g.x
        y: g.y
        width: g.width
        height: g.height
    }

    PopupWindow {
        property int floatDist: 5
        id: popup
        anchor.window: win
        anchor.rect.x: w.parent.x + w.x + w.width / 2 - width / 2
            + (cfg.dock.side === "left" ? width / -2 + cfg.dock.height + floatDist : 0)
            - (cfg.dock.side === "right" ? width / -2 + cfg.dock.height + floatDist : 0)
        anchor.rect.y: w.parent.y + w.y - height / 2 + w.height / 2
            + (cfg.dock.side === "top" ? height / 2 + cfg.dock.height / 2 + floatDist : 0)
            - (cfg.dock.side === "bottom" ? height / 2 + cfg.dock.height / 2 + floatDist : 0)
        implicitWidth: popupBackground.implicitWidth
        implicitHeight: popupBackground.implicitHeight
        color: "transparent"
        Rectangle {
            id: popupBackground
            color: cfg.backgroundColor
            anchors.fill: parent
            radius: cfg.absBorderRadius
            border.color: cfg.borderColor
            border.width: 1
            implicitWidth: innerContent.width + 10
            implicitHeight: innerContent.height + 10

            GridLayout {
                id: innerContent
                flow: cfg.dock.vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
                rowSpacing: 4
                columnSpacing: 4
                anchors.centerIn: parent
                columns: 4
                rows: 4
                // TODO: Contents
            }
        }
        visible: false

        BackgroundEffect.blurRegion: Region { 
            item: popup.contentItem
            radius: cfg.absBorderRadius
        }
    }

    GridLayout {
        id: content
        flow: cfg.dock.vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
        rowSpacing: 4
        columnSpacing: 4
        anchors.centerIn: parent

        Wifi { iconSize: cfg.dock.height / 5 * 3 }
        Battery { iconSize: cfg.dock.height / 5 * 3 }
        Audio { iconSize: cfg.dock.height / 5 * 3 }
    }

    onClicked: {
        popup.visible = !popup.visible
    }
}