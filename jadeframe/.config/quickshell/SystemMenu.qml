import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

// Overlay next to the battery item:
//   [          battery           ]     (batH tall)
//   [ cpu ][   ram    ][ temp ]       (cellH tall; ram is widest)
//                                      (toggleGap)
//   [saver][focus][night][power]       (toggleH tall; icons only, one cell wide each)
Item {
    id: menu
    readonly property int cellW: 72      // wide enough that RAM/STORAGE dots clear the "12.1/15G" text
    readonly property int cellH: 52
    readonly property int gap: 5
    readonly property int batH: 80
    function spanW(n) { return n * cellW + (n - 1) * gap; }
    function spanH(n) { return n * cellH + (n - 1) * gap; }
    function cellX(i) { return (i % 4) * (cellW + gap); }
    // rows 0-1 are the battery box; grid rows start under it
    function cellY(i) {
        const row = Math.floor(i / 4);
        return row < 2 ? 0 : batH + gap + (row - 2) * (cellH + gap);
    }

    readonly property int toggleH: 34
    readonly property int toggleGap: 14              // space between the stats and the buttons
    readonly property int statsY: batH + gap
    // stats row: cpu | ram | temp. RAM is widest so "12GB / 15GB" fits beside its label.
    readonly property int cpuW: 88
    readonly property int tempW: 77
    readonly property int ramW: spanW(4) - cpuW - tempW - 2 * gap
    readonly property int toggleY: statsY + cellH + toggleGap
    implicitWidth: spanW(4)
    implicitHeight: toggleY + toggleH
    width: implicitWidth
    height: implicitHeight

    // ---- stats (refreshed every 2 s while the overlay is open) ----
    property real cpu: -1
    property var lastCpu: null          // [busy, total]
    property real memUsed: 0            // bytes
    property real memTotal: 0
    property real temp: -1              // deg C

    Process {
        id: stats
        command: ["sh", "-c",
            "head -1 /proc/stat;" +
            "grep -E '^(MemTotal|MemAvailable):' /proc/meminfo;" +
            "for h in /sys/class/hwmon/hwmon*; do [ \"$(cat $h/name)\" = coretemp ] && echo temp $(cat $h/temp1_input); done"]
        stdout: StdioCollector {
            onStreamFinished: {
                let memAvail = 0;
                for (const line of text.trim().split("\n")) {
                    const f = line.trim().split(/\s+/);
                    if (f[0] === "cpu") {
                        const v = f.slice(1).map(Number);
                        const idle = v[3] + (v[4] || 0);
                        const total = v.reduce((a, b) => a + b, 0);
                        const busy = total - idle;
                        if (menu.lastCpu && total > menu.lastCpu[1])
                            menu.cpu = 100 * (busy - menu.lastCpu[0]) / (total - menu.lastCpu[1]);
                        menu.lastCpu = [busy, total];
                    } else if (f[0] === "MemTotal:") {
                        menu.memTotal = Number(f[1]) * 1024;
                    } else if (f[0] === "MemAvailable:") {
                        memAvail = Number(f[1]) * 1024;
                    } else if (f[0] === "temp") {
                        menu.temp = Number(f[1]) / 1000;
                    }
                }
                menu.memUsed = menu.memTotal - memAvail;
            }
        }
    }

    Timer {
        interval: 2000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: stats.running = true
    }
    // second sample shortly after opening so CPU % shows up fast
    Timer {
        interval: 300
        running: true
        onTriggered: stats.running = true
    }

    // ---- section box ----
    component Section: Rectangle {
        property int cell: 0
        property int cols: 2
        property int rows: 1
        property string label: ""
        property string value: ""
        property string sub: ""
        property real pct: -1               // >= 0: dot bar instead of the value
        property string alt: ""             // if set, clicking swaps the percentage for this text
        property bool showAlt: false
        x: menu.cellX(cell)
        y: menu.cellY(cell)
        width: menu.spanW(cols)
        height: menu.spanH(rows)
        radius: Theme.radiusSmall
        color: Theme.panel

        StyledText {
            id: secLabel
            x: 10; y: 8
            text: parent.label
            color: Theme.dim
            font.pixelSize: 11
            font.letterSpacing: 1.5
        }
        DotBar {
            x: 10
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 11
            visible: parent.pct >= 0
            pct: parent.pct
        }
        StyledText {
            x: 10
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 6
            visible: parent.pct < 0
            text: parent.value
            font.pixelSize: 19
            font.weight: Font.Bold
        }
        // percentage (or alt text), on the same line as the label
        StyledText {
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.baseline: secLabel.baseline
            visible: parent.pct >= 0
            text: parent.showAlt && parent.alt !== "" ? parent.alt : Math.round(parent.pct) + "%"
            font.pixelSize: parent.showAlt && parent.alt !== "" ? 11 : 14
            font.weight: Font.Bold
        }
        MouseArea {
            anchors.fill: parent
            enabled: parent.alt !== ""
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: parent.showAlt = !parent.showAlt
        }
        StyledText {
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 9
            text: parent.sub
            color: Theme.dim
            font.pixelSize: 11
        }
    }

    // ---- battery (cells 0-7) ----
    Section {
        id: batBox
        cell: 0; cols: 4
        height: menu.batH
        label: "BATTERY"

        StyledText {
            anchors.right: parent.right
            anchors.rightMargin: 10
            y: 8
            color: Theme.dim
            font.pixelSize: 11
            text: (Battery.charging ? "charging" : Battery.plugged ? "plugged" : "discharging")
                + (Battery.timeLeft !== "" ? " · " + Battery.timeLeft + (Battery.charging ? " to full" : " left") : "")
        }

        // percentage on the left, vertically centered on the dot grid
        StyledText {
            x: 10
            anchors.verticalCenter: dots.verticalCenter
            text: Battery.pct + "%"
            color: Battery.color
            font.pixelSize: 26
            font.weight: Font.Bold
        }

        // 4 x 25 dots, 1 dot = 1 %. Empties right -> left, each column top -> bottom.
        Grid {
            id: dots
            readonly property int dot: 5
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 12
            rows: 4
            columns: 25
            flow: Grid.TopToBottom
            spacing: 3
            Repeater {
                model: 100
                Rectangle {
                    required property int index
                    readonly property int c: Math.floor(index / 4)
                    readonly property int r: index % 4
                    readonly property bool empty: (24 - c) * 4 + r < 100 - Battery.pct
                    width: dots.dot
                    height: dots.dot
                    radius: dots.dot / 2
                    color: empty ? Theme.dim : Theme.fg
                    opacity: empty ? 0.3 : 1
                }
            }
        }
    }

    // ---- cpu | ram | temp, one row of thirds ----
    Section {
        x: 0; y: menu.statsY; width: menu.cpuW
        label: "CPU"
        pct: Math.max(0, menu.cpu)
    }
    Section {
        x: menu.cpuW + menu.gap; y: menu.statsY; width: menu.ramW
        label: "RAM"
        pct: menu.memTotal ? 100 * menu.memUsed / menu.memTotal : 0
        // click: percentage <-> "12GB / 15GB"
        alt: menu.memTotal ? Math.round(menu.memUsed / 1073741824) + "GB / " + Math.round(menu.memTotal / 1073741824) + "GB" : ""
    }
    Section {
        x: menu.cpuW + menu.ramW + 2 * menu.gap; y: menu.statsY; width: menu.tempW
        label: "TEMP"
        value: menu.temp < 0 ? "--" : Math.round(menu.temp) + "°C"
    }

    // ---- toggle row: power saver | night light ----
    // power-profiles-daemon: on = power-saver, off = balanced
    property bool ppdAvailable: false
    Process {
        running: true
        command: ["busctl", "--system", "status", "net.hadess.PowerProfiles"]
        onExited: (exitCode, exitStatus) => menu.ppdAvailable = exitCode === 0
    }

    // icon-only pills, one grid cell wide each, filling the row
    ToggleButton {
        x: menu.cellX(0)
        y: menu.toggleY
        width: menu.cellW
        height: menu.toggleH
        icon: Theme.g(0xf032a)   // leaf
        available: menu.ppdAvailable
        on: menu.ppdAvailable && PowerProfiles.profile === PowerProfile.PowerSaver
        onColor: Theme.green
        onToggled: PowerProfiles.profile = on ? PowerProfile.Balanced : PowerProfile.PowerSaver
    }
    // focus mode (shared with the controls layer)
    ToggleButton {
        x: menu.cellX(1)
        y: menu.toggleY
        width: menu.cellW
        height: menu.toggleH
        icon: Theme.g(0xf0208)   // eye
        on: Modes.focus
        onColor: Theme.purple
        onToggled: Modes.focus = !Modes.focus
    }
    // night light: shared state in NightLight.qml (also driven by the clock popup's slider)
    ToggleButton {
        x: menu.cellX(2)
        y: menu.toggleY
        width: menu.cellW
        height: menu.toggleH
        icon: Theme.g(0xf0594)   // weather-night
        available: NightLight.available
        on: NightLight.on
        onColor: Theme.nightLight
        onToggled: NightLight.toggle()
    }
    // power menu: always red
    ToggleButton {
        id: powerBtn
        x: menu.cellX(3)
        y: menu.toggleY
        width: menu.cellW
        height: menu.toggleH
        icon: Theme.g(0xf0425)   // power
        on: true
        onColor: powerHover.hovered ? Qt.lighter(Theme.red, 1.2) : Theme.red
        onFg: Theme.fg
        HoverHandler { id: powerHover }
        onToggled: {
            PopupState.closeAll();
            Quickshell.execDetached(["qs", "ipc", "call", "power", "toggle"]);
        }
    }
}
