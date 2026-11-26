import Quickshell
import QtQuick
import "../../util"

MaterialIcon {
    icon: {
        if (BatteryInfo.isCharging) { return "battery_android_bolt" }
        return "battery_android_full"
    }
    iconColor: "grey"

    Item {
        width: parent.width * 0.6
        height: parent.height
        clip: true

        MaterialIcon {
            icon: "battery_android_full"
            iconSize: parent.parent.iconSize
            iconColor: "gray"
        }
    }

    Item {
        width: parent.width * Math.max(BatteryInfo.percentage - 0.05, 0.15)
        height: parent.height
        clip: true

        MaterialIcon {
            property double c_opacity: 0.5
            icon: "battery_android_full"
            iconSize: parent.parent.iconSize
            iconColor: BatteryInfo.isCharging ? "#ccffcc" : BatteryInfo.percentage < 0.2 ? Generic.mixColors("#ff8888", cfg.textColor, Math.abs(c_opacity)) : cfg.textColor

            NumberAnimation on c_opacity {
                loops: Animation.Infinite
                easing: Easing.InOutSine
                from: -1.0
                to: 1.0
                duration: 5000
            }
        }
    }
    
    Text {
        text: Math.round(BatteryInfo.percentage * 100)
        font.pixelSize: parent.iconSize / 8 * 3 - 1
        font.weight: 1000
        anchors.centerIn: parent
        color: cfg.backgroundColor
        transform: Translate {
            x: {
                if (BatteryInfo.isCharging && BatteryInfo.percentage < 0.7) { return -3.5 }
                if (BatteryInfo.isCharging && BatteryInfo.percentage < 0.85) { return -2 }
                return -1.5
            }
            y: 0.75
        }
    }

    transform: Translate {
        x: 2
    }
}
