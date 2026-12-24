pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.UPower

// Battery state + icon, shared by the bar and the lock screen.
Singleton {
    readonly property var dev: UPower.displayDevice
    readonly property bool available: dev.ready && dev.isLaptopBattery
    readonly property int pct: Math.round(dev.percentage * 100)
    readonly property bool charging: dev.state === UPowerDeviceState.Charging
    readonly property bool plugged: !UPower.onBattery
    readonly property bool critical: !plugged && pct <= 10
    readonly property bool low: !plugged && pct <= 20
    readonly property bool full: plugged && pct >= 90     // time to unplug

    readonly property string icon: charging || plugged ? "batPlug"      // names in icons.js
        : critical ? "bat0"
        : ["bat1", "bat2", "bat3"][Math.min(2, Math.floor(pct / 33.34))]
    readonly property color color: charging || plugged ? Theme.cyan : low ? Theme.redText : Theme.fg

    function fmtTime(secs) {
        if (!secs || secs <= 0) return "";
        const h = Math.floor(secs / 3600), m = Math.floor((secs % 3600) / 60);
        return (h > 0 ? h + "h " : "") + m + "min";
    }
    readonly property string timeLeft: charging ? fmtTime(dev.timeToFull) : fmtTime(dev.timeToEmpty)

    // at 10% on battery: one critical notification (shows over fullscreen and in
    // focus mode). Re-armed by plugging in, so a 10% <-> 11% wobble doesn't repeat it.
    property bool warned: false
    readonly property bool alert: available && critical
    function checkAlert() {
        if (!alert || warned) return;
        warned = true;
        Quickshell.execDetached(["notify-send", "-u", "critical", "-a", "Battery", "Battery low",
            pct + "% left" + (timeLeft ? " (" + timeLeft + ")" : "") + ". Plug in the charger."]);
    }
    onAlertChanged: checkAlert()
    onPluggedChanged: if (plugged) warned = false
    Component.onCompleted: checkAlert()
}
