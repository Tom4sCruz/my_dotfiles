import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire

// Volume / brightness indicator: a small panel floating at the top of the screen.
//   volume: reacts to the default sink's volume/mute changing
//   brightness: qs ipc call osd brightness   (called from the hyprland binds)
Scope {
    id: osd
    property string label: ""
    property int pct: 0
    property bool muted: false
    property bool shown: false

    function show(name, value, isMuted) {
        label = name;
        pct = Math.max(0, Math.min(100, value));
        muted = isMuted;
        shown = true;
        hideTimer.restart();
    }

    Timer {
        id: hideTimer
        interval: 1500
        onTriggered: osd.shown = false
    }

    // ---- volume ----
    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: osd.sink ? [osd.sink] : [] }
    // a sink switch (or the tracker binding) shouldn't pop the OSD
    property bool sinkSettled: false
    onSinkChanged: { sinkSettled = false; settle.restart(); }
    Timer { id: settle; interval: 500; onTriggered: osd.sinkSettled = true }

    function showVolume() {
        if (!sinkSettled || !sink || !sink.audio || PopupState.suppressOsd) return;
        show("Volume", Math.round(sink.audio.volume * 100), sink.audio.muted);
    }
    Connections {
        target: osd.sink ? osd.sink.audio : null
        function onVolumeChanged() { osd.showVolume(); }
        function onMutedChanged() { osd.showVolume(); }
    }

    // ---- brightness (read by the Brightness singleton) ----
    property bool brightnessAsked: false     // only show for key presses, not the startup read
    Connections {
        target: Brightness
        function onRefreshed() {
            if (!osd.brightnessAsked) return;
            osd.brightnessAsked = false;
            osd.show("Brightness", Math.round(Brightness.value * 100), false);
        }
    }

    IpcHandler {
        target: "osd"
        function brightness(): void { osd.brightnessAsked = true; Brightness.refresh(); }
        function volume(): void { osd.showVolume(); }
    }

    // ---- window ----
    PanelWindow {
        id: win
        screen: Quickshell.screens.find(s => Hyprland.focusedMonitor && s.name === Hyprland.focusedMonitor.name)
            ?? Quickshell.screens[0]
        anchors.top: true                    // only the top edge: centered on it
        margins.top: Theme.gap + (Countdown.pillShown ? Theme.timerHeight + Theme.gap : 0)   // under the timer
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell-osd"
        color: "transparent"
        implicitWidth: 240
        implicitHeight: 28
        visible: osd.shown || asm.progress > 0
        mask: Region {}

        Assemble {
            id: asm
            anchors.fill: parent
            edge: "top"
            open: osd.shown
            openMs: 150
            closeMs: 110

            FloatPanel { anchors.fill: parent }
            Row {
                anchors.centerIn: parent
                spacing: 10
                LineIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    size: 16
                    color: osd.muted ? Theme.amber : Theme.fg
                    name: osd.label === "Brightness" ? "sun" : osd.muted ? "mute" : osd.pct < 50 ? "volLow" : "vol"
                }
                LevelBar {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 20 * 6 + 19 * gap      // steps of 6 x 6
                    gap: 2
                    thick: 6
                    headThick: 12
                    height: 18
                    interactive: false
                    value: osd.pct
                    muted: osd.muted
                }
                WideText {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 28
                    text: osd.pct
                    font.pixelSize: 12
                }
            }
        }
    }
}
