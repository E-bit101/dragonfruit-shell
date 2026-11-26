import QtQuick

Item {
    id: root

    property string icon: "home"
    property int iconSize: 24
    property color iconColor: "white"

    implicitWidth: iconSize
    implicitHeight: iconSize

    FontLoader {
        id: materialFont
        source: Qt.resolvedUrl("../fonts/MaterialSymbolsRounded.ttf")
    }

    Text {
        id: txt
        text: root.icon
        font.family: materialFont.name
        font.pixelSize: root.iconSize
        color: root.iconColor

        transform: Translate {
            y: -2
        }
    }
}