import Quickshell
import QtQuick
import QtQuick.Effects

BasicWidget {
    implicitHeight: cfg.dock.height - dockPadding
    implicitWidth: cfg.dock.height - dockPadding
    radius: cfg.borderRadius / 1.5

    Image {
        id: appIcon
        anchors.centerIn: parent
        height: parent.height - 6
        width: parent.width - 6

        visible: true

        source: "../assets/icon.svg"
    }
}