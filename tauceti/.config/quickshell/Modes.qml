pragma Singleton
import QtQuick
import Quickshell

// Global modes toggled from the controls layer of the center widget.
//   focus: notification popups hidden (critical ones still show) and the
//          sidebar clock replaced by a plain white shape
// Kept across quickshell reloads.
Singleton {
    PersistentProperties {
        id: store
        reloadableId: "modes"
        property bool focus: false
    }
    property alias focus: store.focus
    readonly property bool silenced: focus
}
