pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Blue-light filter via hyprsunset. Shared by the battery widget toggle and
// the night-light slider in the clock popup.
//   hyprsunset running = warm screen; killing it restores the colors.
Singleton {
    id: nl
    readonly property int offTemp: 6500           // slider at the top = no tint
    readonly property int minTemp: 2500           // slider at the bottom = strongest tint
    property bool available: false
    property bool on: false
    property int temp: offTemp                    // current temperature (offTemp when off)
    property int lastTemp: 4000                   // used when toggled back on (offTemp = slider dragged to the top)
    readonly property int defaultTemp: 4000

    function setTemp(t) {
        t = Math.round(t);
        if (t >= offTemp - 100) { lastTemp = offTemp; stop(); return; }   // slider at the top
        temp = t;
        lastTemp = t;
        if (on) {
            Quickshell.execDetached(["hyprctl", "hyprsunset", "temperature", String(t)]);
        } else {
            Quickshell.execDetached(["hyprsunset", "-t", String(t)]);
            on = true;
            settle.restart();                      // values sent before its socket is up get re-sent
        }
    }
    function stop() {
        Quickshell.execDetached(["pkill", "-x", "hyprsunset"]);
        on = false;
        temp = offTemp;
        recheck.restart();
    }
    function toggle() { on ? stop() : setTemp(lastTemp < offTemp - 100 ? lastTemp : defaultTemp); }

    // after starting: make sure the latest temperature is applied, then re-check the state
    Timer {
        id: settle
        interval: 500
        onTriggered: {
            if (nl.on) Quickshell.execDetached(["hyprctl", "hyprsunset", "temperature", String(nl.temp)]);
            recheck.restart();
        }
    }
    Timer { id: recheck; interval: 600; onTriggered: check.running = true }

    // exit 2 = not installed, 1 = not running, 0 = running (prints the temperature if it can)
    Process {
        id: check
        running: true
        command: ["sh", "-c", "command -v hyprsunset >/dev/null || exit 2; pgrep -x hyprsunset >/dev/null || exit 1; hyprctl hyprsunset temperature 2>/dev/null; exit 0"]
        stdout: StdioCollector {
            onStreamFinished: {
                const t = parseInt(text);
                if (nl.on && t > 0 && t < nl.offTemp) { nl.temp = t; nl.lastTemp = t; }
            }
        }
        onExited: (exitCode, exitStatus) => {
            nl.available = exitCode !== 2;
            nl.on = exitCode === 0;
            if (!nl.on) nl.temp = nl.offTemp;
            else if (nl.temp >= nl.offTemp) nl.temp = nl.lastTemp;
        }
    }
}
