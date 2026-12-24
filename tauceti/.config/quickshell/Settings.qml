pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// User settings that survive restarts (not just reloads), saved as JSON in
// ~/.local/state/quickshell/settings.json whenever one changes.
//   timerPopup: a new timer shows its pill at the top of the screen (off: only the sidebar dot)
Singleton {
    property alias timerPopup: adapter.timerPopup

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", Quickshell.stateDir])

    FileView {
        path: Quickshell.statePath("settings.json")
        blockLoading: true
        onAdapterUpdated: writeAdapter()
        // first run: create the file with the defaults
        onLoadFailed: err => { if (err === FileViewError.FileNotFound) writeAdapter(); }

        JsonAdapter {
            id: adapter
            property bool timerPopup: true
        }
    }
}
