import QtQuick
import Quickshell
import Quickshell.Io

// Run:  qs -p <this folder>
// Opens one normal window. It has no notification server and no layer surfaces,
// so it can run next to your current shell.
ShellRoot {
    FloatingWindow {
        title: "Tauframe motion demo"
        implicitWidth: 1180
        implicitHeight: 720
        color: "#000000"
        Demo {
            id: demo
            anchors.fill: parent
            fakeLoad: false
        }
    }

    // real CPU load for the load lines
    property var prev: null
    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            const v = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number);
            const idle = v[3] + v[4], total = v.reduce((a, b) => a + b, 0);
            if (prev && total > prev.total) demo.load.push(1 - (idle - prev.idle) / (total - prev.total));
            prev = { idle: idle, total: total };
        }
    }
    Timer { interval: 2000; repeat: true; running: true; onTriggered: stat.reload() }
}
