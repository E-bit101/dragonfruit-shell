import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Shapes
import QtQuick.Layouts
import Quickshell.Services.SystemTray
import "../../util"
import "../"

BasicWidget {
    id: w
    readonly property int hHeight: cfg.dock.height - dockPadding
    readonly property bool simplifiedVertical: cfg.dock.height <= 40 && cfg.dock.vertical

    implicitWidth: cfg.dock.vertical ? cfg.dock.height : clock.width + radius + 5
    implicitHeight: cfg.dock.vertical ? clock.height + radius + 5 : hHeight
    radius: cfg.dock.vertical ? 0 : cfg.absBorderRadius / 1.5

    Text {
        anchors.centerIn: parent
        id: clock

        color: cfg.textColor

        text: {
            if (simplifiedVertical) {
                if (cfg.showSeconds) { return Qt.formatDateTime(SystemInfo.time, "h܅mm܅ss AP").split('').join('\n') }
                return Qt.formatDateTime(SystemInfo.time, "h܅mm AP").split('').join('\n')
            }
            if (!cfg.dock.vertical && hHeight < 20) {
                if (cfg.showSeconds) { return Qt.formatDateTime(SystemInfo.time, "h:mm:ss AP M/d/yyyy") }
                return Qt.formatDateTime(SystemInfo.time, "h:mm AP M/d/yyyy")
            }
            if (cfg.showSeconds) { return Qt.formatDateTime(SystemInfo.time, "h:mm:ss AP\nM/d/yyyy") }
            Qt.formatDateTime(SystemInfo.time, "h:mm AP\nM/d/yyyy")
        }
        horizontalAlignment: cfg.dock.vertical ? Text.AlignHCenter : Text.AlignRight
        font.pixelSize: simplifiedVertical ? cfg.dock.height / 3 : cfg.dock.vertical
            ? (cfg.dock.height - 2) / 20 * 3
            : hHeight < 20 ? hHeight / 2 : hHeight / 3
        lineHeight: simplifiedVertical ? 0.75 : 1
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
                // TODO: Contents
            }
        }

        visible: false

        BackgroundEffect.blurRegion: Region { 
            item: popup.contentItem
            radius: cfg.absBorderRadius
        }
    }

    onClicked: {
        popup.visible = !popup.visible
    }
}
