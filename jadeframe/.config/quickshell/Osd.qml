import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire

// Volume / brightness indicator: a tab sliding out of the top border (BorderTab).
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
    Binding { target: PopupState; property: "osdDepth"; value: osdTab.visible ? osdTab.curD : 0 }
    BorderTab {
        id: osdTab
        edge: "top"
        open: osd.shown
        mask: Region {}
        padding: 10
        WlrLayershell.namespace: "quickshell-osd"

        // [icon]  ||||||||||||........   (1 bar = 5 %)
        Row {
            id: box
            readonly property int bars: 20
            readonly property int lit: Math.round(osd.pct / 5)     // muted: still shows the level, in grey
            spacing: 10
            rightPadding: 6          // the icon's glyph has built-in side space; match it after the last bar

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                width: 20
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: 18
                color: osd.muted ? Theme.orange : Theme.fg
                text: osd.label === "Brightness" ? Theme.g(0xf00df)          // brightness
                    : osd.muted ? Theme.g(0xf075f)                           // volume off
                    : Theme.g(osd.pct < 50 ? 0xf0580 : 0xf057e)              // volume low / high
            }

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                Repeater {
                    model: box.bars
                    Rectangle {
                        required property int index
                        readonly property bool on: index < box.lit
                        width: 4
                        height: 16
                        radius: 2
                        color: on && !osd.muted ? Theme.fg : Theme.dim
                        opacity: on ? 1 : 0.3
                        Behavior on color { ColorAnimation { duration: 90 } }
                        Behavior on opacity { NumberAnimation { duration: 90 } }
                    }
                }
            }
        }
    }
}
