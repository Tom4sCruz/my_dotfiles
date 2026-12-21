pragma Singleton
import QtQuick
import Quickshell

// Countdown timer for the clock popup's controls layer. Lives here (not in the
// popup) so it keeps running while the popup is closed; survives qs reloads.
//   idle -> start() -> running -> pause() -> paused -> start() -> running ...
//   reset() -> idle. At zero it sends a critical notification (shows even in focus mode).
Singleton {
    id: cd
    PersistentProperties {
        id: store
        reloadableId: "countdown"
        property int setSecs: 300            // duration picked in the panel (default 5 min)
        property string phase: "idle"        // idle | running | paused
        property real endsAt: 0              // ms timestamp while running
        property int pausedLeft: 0           // seconds remaining while paused
        property bool popupDismissed: false  // pill tucked away (the sidebar dot brings it back)
    }
    property alias setSecs: store.setSecs
    readonly property string phase: store.phase
    readonly property bool running: store.phase === "running"
    readonly property bool idle: store.phase === "idle"
    property int remaining: 0                // seconds remaining (running / paused)
    // top-of-screen pill (TimerPill) while a timer is on; tucked away -> yellow dot in the sidebar
    property alias popupDismissed: store.popupDismissed
    readonly property bool pillShown: !idle && !popupDismissed
    readonly property bool dotShown: !idle && popupDismissed

    function start() {
        if (store.phase === "running" || setSecs <= 0) return;
        const secs = store.phase === "paused" ? store.pausedLeft : setSecs;
        if (store.phase === "idle") store.popupDismissed = !Settings.timerPopup;   // a new timer follows the default
        store.endsAt = Date.now() + secs * 1000;
        store.phase = "running";
        tick();
    }
    function pause() {
        if (store.phase !== "running") return;
        tick();
        store.pausedLeft = remaining;
        store.phase = "paused";
    }
    function toggle() { running ? pause() : start(); }
    function reset() { store.phase = "idle"; remaining = 0; }

    // set one unit of the duration (typed in the panel): h 0-99, m/s 0-59
    function setUnit(unit, v) {
        const h = Math.floor(setSecs / 3600), m = Math.floor(setSecs / 60) % 60, s = setSecs % 60;
        v = Math.max(0, Math.min(unit === "h" ? 99 : 59, v | 0));
        setSecs = (unit === "h" ? v : h) * 3600 + (unit === "m" ? v : m) * 60 + (unit === "s" ? v : s);
    }

    function pad(n) { return (n < 10 ? "0" : "") + n; }
    function fmt(secs) {
        return pad(Math.floor(secs / 3600)) + ":" + pad(Math.floor(secs / 60) % 60) + ":" + pad(secs % 60);
    }

    function tick() {
        if (store.phase === "paused") { remaining = store.pausedLeft; return; }
        if (store.phase !== "running") return;
        remaining = Math.max(0, Math.ceil((store.endsAt - Date.now()) / 1000));
        if (remaining === 0) {
            store.phase = "idle";
            Quickshell.execDetached(["notify-send", "-u", "critical", "-a", "Timer",
                "Timer", "Time's up (" + fmt(setSecs) + ")"]);
        }
    }
    Timer {
        interval: 250
        repeat: true
        running: store.phase !== "idle"
        triggeredOnStart: true
        onTriggered: cd.tick()
    }
}
