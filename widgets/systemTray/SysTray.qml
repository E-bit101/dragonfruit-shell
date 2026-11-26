import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Shapes
import QtQuick.Layouts
import Quickshell.Services.SystemTray
import "../"
import "../../util"
import "../controlPanel"

BasicWidget {
    id: w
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
            implicitWidth: content.width + 10
            implicitHeight: content.height + 10

            GridLayout {
                id: content
                flow: cfg.dock.vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
                rowSpacing: 4
                columnSpacing: 4
                anchors.centerIn: parent
                columns: 4
                rows: 4
                Repeater {
                    model: SystemTray.items

                    SysTrayItem {
                        required property var modelData
                        trayItem: modelData
                        parentWindow: popup
                    }
                }
            }
        }
        visible: false

        BackgroundEffect.blurRegion: Region { 
            item: popup.contentItem
            radius: cfg.absBorderRadius
        }
    }

    implicitHeight: cfg.dock.height - dockPadding
    implicitWidth: cfg.dock.vertical ? cfg.dock.height : cfg.dock.height - dockPadding
    radius: cfg.dock.vertical ? 0 : cfg.absBorderRadius / 1.5

    MaterialIcon {
        iconColor: cfg.textColor
        anchors.centerIn: parent
        icon: cfg.dock.side === "left" 
            ? "keyboard_arrow_right" 
            : cfg.dock.side === "right" 
            ? "keyboard_arrow_left" 
            : cfg.dock.side === "top" 
            ? "keyboard_arrow_down" 
            : "keyboard_arrow_up"
        iconSize: cfg.dock.height / 5 * 3
    }

    onClicked: {
        popup.visible = !popup.visible
    }
}