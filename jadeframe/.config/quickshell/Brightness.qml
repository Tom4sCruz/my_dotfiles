pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Screen brightness, shared by the OSD and the slider in the controls layer.
// Uses brightnessctl's perceptual scale (-e4), like the hyprland brightness keys.
//   refresh(): re-read (the keys call `qs ipc call osd brightness` -> here)
//   set(v):    v in 0..1, throttled while dragging
Singleton {
    id: br
    property real value: 0               // 0..1
    signal refreshed()                   // after a refresh() read (the OSD shows itself on this)

    function refresh() { reader.running = true; }

    property int pending: -1
    function set(v) {
        value = v;
        pending = Math.max(1, Math.round(v * 100));
        if (!throttle.running) throttle.start();
    }
    function flush() { throttle.stop(); throttle.triggered(); }

    Process {
        id: reader
        running: true
        command: ["brightnessctl", "-e4", "-m", "info"]
        stdout: StdioCollector {
            onStreamFinished: {
                const f = text.trim().split(",");
                if (f.length < 4) return;
                br.value = parseInt(f[3]) / 100;
                br.refreshed();
            }
        }
    }
    Timer {
        id: throttle
        interval: 50
        onTriggered: {
            if (br.pending < 0) return;
            Quickshell.execDetached(["brightnessctl", "-q", "-e4", "set", br.pending + "%"]);
            br.pending = -1;
        }
    }
}
