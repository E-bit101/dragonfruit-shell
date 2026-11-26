pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Scope {
    property var windows: []
    signal focusWindowRequested(var windowId)
    signal closeWindowRequested()

    Process {
        id: niriEvents
        command: ["niri", "msg", "--json", "event-stream"]
        running: true

        stdout: SplitParser {
            onRead: function(line) {
                let event
                try {
                    event = JSON.parse(line)
                } catch (e) {
                    console.warn("Invalid niri event:", line)
                    return
                }

                if (event.WindowsChanged)
                    windows = event.WindowsChanged.windows
                else if (event.WindowOpenedOrChanged) {
                    // Optional: update immediately for this one window.
                    const updated = event.WindowOpenedOrChanged.window
                    const next = windows.filter(w => w.id !== updated.id)
                    next.push(updated)
                    windows = next
                } else if (event.WindowClosed) {
                    // Optional: remove the closed window immediately.
                    const id = event.WindowClosed.id
                    windows = windows.filter(w => w.id !== id)
                }
            }
        }

        // Restart if the event-stream process exits.
        onExited: {
            restartTimer.start()
        }
    }

    Timer {
        id: restartTimer
        interval: 1000
        onTriggered: niriEvents.running = true
    }

    Process {
        id: niriProcess
        running: false
    }

    onFocusWindowRequested: function(windowId) {
        niriProcess.command = [
            "niri", "msg", "action", "focus-window",
            "--id", String(windowId)
        ]
        niriProcess.running = true
    }

    onCloseWindowRequested: function() {
        niriProcess.command = [
            "niri", "msg", "action", "close-window"
        ]
        niriProcess.running = true
    }

    onWindowsChanged: function() {
        windows = windows.sort((a, b) => a.id - b.id)
    }
}