import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower

// Second layer of the center widget (clock popup). Sized by its parent (ClockLayers).
//   [bri][vol][night]   [wifi ][ network          ]
//   [   ][   ][     ]   [ bt  ][ device           ]
//   [   ][mut][ on  ]   [timer][ hh : mm : ss     ]
//   [     power saver     ][       focus       ]
Item {
    id: controls
    readonly property int gap: 10
    readonly property int buttonsH: 44                     // bottom row
    readonly property int buttonsGap: 28
    // the three rows share what's left above the bottom row; sliders end where the timer row ends
    readonly property int rowH: Math.floor((height - buttonsH - buttonsGap - 2 * gap) / 3)
    readonly property int topH: 3 * rowH + 2 * gap
    // right side: wifi + bluetooth are thinner than the timer, which sits apart
    // below them (it keeps a full row; the freed height goes to the separation)
    readonly property int connH: Math.round(rowH * 0.8)   // thinner: lower; the timer gap grows by what they lose
    readonly property int timerY: topH - rowH
    // under the timer row: "Timer popup" default switch (the timer row gives up the room)
    readonly property int optH: 18
    readonly property int optGap: 6

    // ---------------- sliders ----------------
    Row {
        id: sliders
        height: controls.topH
        spacing: controls.gap

        // brightness (shared Brightness singleton: follows the brightness keys too)
        VSlider {
            id: bri
            property real dragValue: 0
            height: parent.height
            icon: Theme.g(0xf00df)
            value: pressed ? dragValue : Brightness.value
            onMoved: v => { dragValue = v; Brightness.set(v); }
            onPressedChanged: if (!pressed) Brightness.flush()
            Component.onCompleted: Brightness.refresh()
        }

        // volume + mute button (default sink; dragging unmutes; dim fill while muted)
        SliderButton {
            id: vol
            readonly property var sink: Pipewire.defaultAudioSink
            readonly property bool ready: sink !== null && sink.audio !== null
            readonly property bool muted: ready && sink.audio.muted
            PwObjectTracker { objects: vol.sink ? [vol.sink] : [] }
            width: 44
            height: parent.height
            available: ready
            value: ready ? sink.audio.volume : 0
            fillColor: muted ? Theme.dim : Theme.fg
            // unmuted: plain grey button, white icon; muted: grey like the muted fill, black icon
            on: muted
            onColor: Theme.dim
            onFg: Theme.bg
            icon: muted ? Theme.g(0xf075f) : Theme.g(value < 0.5 ? 0xf0580 : 0xf057e)
            onPressedChanged: PopupState.suppressOsd = pressed
            onMoved: v => { sink.audio.muted = false; sink.audio.volume = v; }
            onToggled: sink.audio.muted = !sink.audio.muted
        }

        // night light + on/off button: slider top = off, bottom = warmest
        SliderButton {
            id: night
            readonly property int span: NightLight.offTemp - NightLight.minTemp
            property int pendingTemp: -1
            width: 44
            height: parent.height
            available: NightLight.available
            // off: the slider keeps the last level, in muted orange
            fillColor: NightLight.on || pressed ? Theme.nightLight : Theme.nightLightDim
            icon: Theme.g(0xf0594)
            on: NightLight.on
            onColor: Theme.nightLight
            property real dragValue: 0
            readonly property int shownTemp: NightLight.on ? NightLight.temp : NightLight.lastTemp
            value: pressed ? dragValue : Math.max(0, (NightLight.offTemp - shownTemp) / span)
            onMoved: v => {
                dragValue = v;
                pendingTemp = NightLight.offTemp - v * span;
                if (!nightThrottle.running) nightThrottle.start();
            }
            onPressedChanged: if (!pressed) nightThrottle.triggered()
            onToggled: NightLight.toggle()
            Timer {
                id: nightThrottle
                interval: 80
                onTriggered: {
                    if (night.pendingTemp < 0) return;
                    NightLight.setTemp(night.pendingTemp);
                    night.pendingTemp = -1;
                }
            }
        }
    }

    // ---------------- right side ----------------
    Item {
        id: right
        x: sliders.width + 18
        width: parent.width - x
        height: controls.topH

        // wifi
        ConnRow {
            id: wifiRow
            readonly property var devices: Networking.devices.values
            readonly property var wifiDev: devices.find(d => d.type === DeviceType.Wifi && d.connected) ?? null
            readonly property var net: wifiDev ? (wifiDev.networks.values.find(n => n.connected) ?? null) : null
            readonly property bool wired: devices.some(d => d.type === DeviceType.Wired && d.connected)
            y: 0
            width: right.width
            height: controls.connH
            icon: Networking.wifiEnabled ? Theme.g(0xf05a9) : Theme.g(0xf05aa)
            on: Networking.wifiEnabled
            title: net ? net.name : !Networking.wifiEnabled ? "Wi-Fi off" : wired ? "Ethernet" : "Not connected"
            detail: net ? Math.round(net.signalStrength * 100) + "% signal" : ""
            openApp: ["nm-connection-editor"]
            onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
        }

        // bluetooth
        ConnRow {
            readonly property var adapter: Bluetooth.defaultAdapter
            readonly property bool btOn: adapter !== null && adapter.enabled
            readonly property var connected: Bluetooth.devices.values.filter(d => d.connected)
            y: controls.connH + controls.gap
            width: right.width
            height: controls.connH
            icon: btOn ? Theme.g(0xf00af) : Theme.g(0xf00b2)
            on: btOn
            available: adapter !== null
            title: !btOn ? "Bluetooth off" : connected.length ? connected.map(d => d.name).join(", ") : "No devices"
            detail: btOn && connected.length === 1 && connected[0].batteryAvailable
                ? Math.round(connected[0].battery * 100) + "% battery" : ""
            openApp: ["blueman-manager"]
            onToggled: if (adapter) adapter.enabled = !adapter.enabled
        }

        // countdown timer: button starts/pauses, panel sets h:m:s (or shows the time left)
        ConnRow {
            y: controls.timerY
            width: right.width
            height: controls.rowH - controls.optH - controls.optGap
            icon: Countdown.running ? Theme.g(0xf03e4) : Theme.g(0xf040a)   // pause / play
            // yellow with the play icon, red with the pause icon
            on: available
            onColor: Countdown.running ? Theme.red : Theme.yellow
            available: !Countdown.idle || Countdown.setSecs > 0
            onToggled: Countdown.toggle()

            TimerPanel { anchors.fill: parent }
        }

        // does a new timer show its pill at the top of the screen? (off: just the sidebar dot)
        Item {
            id: popupOpt
            readonly property bool on: Settings.timerPopup
            y: controls.timerY + controls.rowH - controls.optH
            width: optRow.width
            height: controls.optH

            Row {
                id: optRow
                anchors.verticalCenter: parent.verticalCenter
                x: 2
                spacing: 8
                Rectangle {          // switch track
                    anchors.verticalCenter: parent.verticalCenter
                    width: 26
                    height: 14
                    radius: 7
                    color: popupOpt.on ? Theme.yellow : optMouse.containsMouse ? Theme.hover : Theme.panel
                    Behavior on color { ColorAnimation { duration: Theme.anim } }
                    Rectangle {      // knob
                        y: 2
                        x: popupOpt.on ? parent.width - width - 2 : 2
                        width: 10
                        height: 10
                        radius: 5
                        color: popupOpt.on ? Theme.bg : Theme.dim
                        Behavior on x { Anim {} }
                    }
                }
                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Timer popup"
                    color: optMouse.containsMouse ? Theme.fg : Theme.dim
                    font.pixelSize: 11
                }
            }
            MouseArea {
                id: optMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Settings.timerPopup = !Settings.timerPopup
            }
        }
    }

    // ---------------- bottom row: buttons share the full width ----------------
    Row {
        id: buttons
        readonly property real w: (controls.width - controls.gap) / 2
        y: controls.topH + controls.buttonsGap
        height: controls.buttonsH
        spacing: controls.gap

        // power-profiles-daemon reachable?
        property bool ppd: false
        Process {
            running: true
            command: ["busctl", "--system", "status", "net.hadess.PowerProfiles"]
            onExited: (exitCode, exitStatus) => buttons.ppd = exitCode === 0
        }

        SquareButton {
            width: buttons.w; height: buttons.height
            icon: Theme.g(0xf032a)   // leaf
            label: "Power saver"
            inline: true
            available: buttons.ppd
            on: buttons.ppd && PowerProfiles.profile === PowerProfile.PowerSaver
            onColor: Theme.green
            hoverTint: true
            onClicked: PowerProfiles.profile = on ? PowerProfile.Balanced : PowerProfile.PowerSaver
        }
        SquareButton {
            width: buttons.w; height: buttons.height
            icon: Theme.g(0xf0208)   // eye
            label: "Focus"
            inline: true
            on: Modes.focus
            onColor: Theme.purple
            hoverTint: true
            onClicked: Modes.focus = !Modes.focus
        }
    }
}
