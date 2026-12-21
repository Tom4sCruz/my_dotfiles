pragma Singleton
import QtQuick
import Quickshell

// Lets `qs ipc call popups toggle <name>` reach the bar on the focused monitor.
Singleton {
    signal toggleRequested(string name, string monitor)
    signal closeAll()
    property bool suppressOsd: false   // true while a slider in a popup is being dragged
    property real osdDepth: 0          // how far the volume/brightness OSD is out below the border (pushes the timer pill)
}
