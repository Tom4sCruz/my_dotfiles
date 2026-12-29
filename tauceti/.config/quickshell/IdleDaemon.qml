pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// hypridle on/off (~/.config/hypr/hypridle.conf: screen off, lock, suspend when idle).
// Off = the screens stay on. Hyprland starts it again at the next login.
Singleton {
    id: idle
    property bool available: false
    property bool on: false

    function toggle() {
        if (on) Quickshell.execDetached(["pkill", "-x", "hypridle"]);
        else Quickshell.execDetached(["sh", "-c", "pgrep -x hypridle >/dev/null || exec hypridle"]);
        on = !on;
        recheck.restart();
    }
    // it can also be started or stopped from outside
    function refresh() { check.running = true; }

    Timer { id: recheck; interval: 600; onTriggered: idle.refresh() }

    // exit 2 = not installed, 1 = not running, 0 = running
    Process {
        id: check
        running: true
        command: ["sh", "-c", "command -v hypridle >/dev/null || exit 2; pgrep -x hypridle >/dev/null || exit 1; exit 0"]
        onExited: (exitCode, exitStatus) => {
            idle.available = exitCode !== 2;
            idle.on = exitCode === 0;
        }
    }
}
