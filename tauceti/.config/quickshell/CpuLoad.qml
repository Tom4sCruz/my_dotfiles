pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// CPU load, one sample (0..1) every 2 s, for the load lines in the bar.
Singleton {
    id: load
    readonly property int keep: 26
    property var samples: []
    property var prev: null

    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            const v = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number);
            const idle = v[3] + v[4], total = v.reduce((a, b) => a + b, 0);
            const p = load.prev;
            if (p && total > p.total)
                load.samples = load.samples.concat([1 - (idle - p.idle) / (total - p.total)]).slice(-load.keep);
            load.prev = { idle: idle, total: total };
        }
    }
    Timer { interval: 2000; repeat: true; running: true; onTriggered: stat.reload() }
}
