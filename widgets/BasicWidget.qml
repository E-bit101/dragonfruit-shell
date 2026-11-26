import Quickshell
import QtQuick
import "../"

Rectangle { 
    readonly property var cfg: Properties.config
    readonly property int dockPadding: Properties.dockPadding 
    color: mouseArea.containsMouse ? '#10ffffff' : "#00000000"

    signal clicked()
    signal rightClicked()
    signal middleClicked()

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true

        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

        onClicked: (mouse) => {
            if (mouse.button === Qt.LeftButton)
                parent.clicked()
            else if (mouse.button === Qt.RightButton)
                parent.rightClicked()
            else if (mouse.button === Qt.MiddleButton)
                parent.middleClicked()
        }

        onPressAndHold: {
            parent.rightClicked()
        }
    }
}