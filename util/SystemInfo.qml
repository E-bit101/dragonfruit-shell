pragma Singleton

import QtQuick
import Quickshell
import "../"

Singleton {
    readonly property var cfg: Properties.config
    readonly property string time: {
        return clock.date
        // Qt.formatDateTime(clock.date, "h:mm:ss AP\nddd, MMM d")
        
        if (cfg.showSeconds) { return Qt.formatDateTime(clock.date, "h:mm:ss AP\nM/d/yyyy") }
        Qt.formatDateTime(clock.date, "h:mm AP\nM/d/yyyy")
    }

    SystemClock {
        id: clock
        precision: cfg.showSeconds ? SystemClock.Seconds : SystemClock.Minutes
    }
}