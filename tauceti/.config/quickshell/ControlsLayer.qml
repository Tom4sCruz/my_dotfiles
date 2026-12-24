import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower

// Second layer of the clock popup. Sized by its parent (ClockLayers).
//   [ wifi | network   ] [ bt | device        ]
//   [ play | hh:mm:ss  ]  (switch) Timer popup
//   brightness  ||||||||||||||||||||   70
//   volume      ||||||||||||||||||||   52      (icon: mute)
//   night light ||||||||||||||||||||   off     (icon: on/off)
//   [ power saver      ] [ focus              ]
Item {
    id: controls
    readonly property int gap: 10
    readonly property real half: (width - gap) / 2
    readonly property int rowH: 50
    readonly property int buttonsH: 42

    // ---------------- wifi ----------------
    ConnRow {
        readonly property var devices: Networking.devices.values
        readonly property var wifiDev: devices.find(d => d.type === DeviceType.Wifi && d.connected) ?? null
        readonly property var net: wifiDev ? (wifiDev.networks.values.find(n => n.connected) ?? null) : null
        readonly property bool wired: devices.some(d => d.type === DeviceType.Wired && d.connected)
        width: controls.half
        height: controls.rowH
        icon: Networking.wifiEnabled ? "wifi" : "wifiOff"
        on: Networking.wifiEnabled
        title: net ? net.name : !Networking.wifiEnabled ? "Wi-Fi off" : wired ? "Ethernet" : "Not connected"
        detail: net ? Math.round(net.signalStrength * 100) + "% signal" : ""
        openApp: ["nm-connection-editor"]
        onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
    }

    // ---------------- bluetooth ----------------
    ConnRow {
        readonly property var adapter: Bluetooth.defaultAdapter
        readonly property bool btOn: adapter !== null && adapter.enabled
        readonly property var connected: Bluetooth.devices.values.filter(d => d.connected)
        x: controls.half + controls.gap
        width: controls.half
        height: controls.rowH
        icon: btOn ? "bt" : "btOff"
        on: btOn
        onColor: Theme.blue
        available: adapter !== null
        title: !btOn ? "Bluetooth off" : connected.length ? connected.map(d => d.name).join(", ") : "No devices"
        detail: btOn && connected.length === 1 && connected[0].batteryAvailable
            ? Math.round(connected[0].battery * 100) + "% battery" : ""
        openApp: ["blueman-manager"]
        onToggled: if (adapter) adapter.enabled = !adapter.enabled
    }

    // ---------------- countdown: button starts/pauses, panel sets h:m:s or shows the time left ----------------
    ConnRow {
        id: timerRow
        y: controls.rowH + controls.gap
        width: controls.half
        height: 44
        icon: Countdown.running ? "pause" : "play"
        on: available
        onColor: Theme.yellow
        available: !Countdown.idle || Countdown.setSecs > 0
        onToggled: Countdown.toggle()

        TimerPanel { anchors.fill: parent }
    }

    // does a new timer show its floating panel? (off: just the icon in the bar)
    Item {
        x: controls.half + controls.gap + 4
        anchors.verticalCenter: timerRow.verticalCenter
        width: optRow.width
        height: 28
        Row {
            id: optRow
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10
            Switch {
                anchors.verticalCenter: parent.verticalCenter
                on: Settings.timerPopup
                ink: Settings.timerPopup ? Theme.yellow : optMouse.containsMouse ? Theme.fg : Theme.dim
            }
            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: "Timer popup"
                color: optMouse.containsMouse ? Theme.fg : Theme.dim
                font.pixelSize: 12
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

    // ---------------- levels ----------------
    // icon (clickable if it toggles something) | 20 steps | value
    component Level: Item {
        id: lv
        property string icon: "box"
        property color iconColor: Theme.fg
        property bool clickable: false
        property string readout: String(bar.value)
        property alias value: bar.value
        property alias muted: bar.muted
        property alias fill: bar.fill
        property alias headFill: bar.headFill
        readonly property alias pressed: bar.pressed
        signal moved(int v)
        signal toggled()
        width: controls.width
        height: 28

        Rectangle {
            width: 28; height: 28; radius: Theme.radiusSmall
            color: lv.clickable && iconMouse.containsMouse ? Theme.hover : "transparent"
            LineIcon { anchors.centerIn: parent; name: lv.icon; size: 20; color: lv.iconColor }
            MouseArea {
                id: iconMouse
                anchors.fill: parent
                enabled: lv.clickable
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: lv.toggled()
            }
        }
        LevelBar {
            id: bar
            x: 40
            width: parent.width - 40 - 44
            onMoved: v => lv.moved(v)
        }
        WideText {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: lv.readout
            font.pixelSize: 13
        }
    }

    Column {
        y: timerRow.y + timerRow.height + 12
        spacing: 4

        // brightness (shared Brightness singleton: follows the brightness keys too)
        Level {
            id: bri
            property int dragValue: 0
            icon: "sun"
            value: pressed ? dragValue : Math.round(Brightness.value * 100)
            onMoved: v => { dragValue = Math.max(5, v); Brightness.set(dragValue / 100); }
            onPressedChanged: if (!pressed) Brightness.flush()
            Component.onCompleted: Brightness.refresh()
        }

        // volume; the icon mutes, dragging unmutes
        Level {
            id: vol
            readonly property var sink: Pipewire.defaultAudioSink
            readonly property bool ready: sink !== null && sink.audio !== null
            PwObjectTracker { objects: vol.sink ? [vol.sink] : [] }
            enabled: ready
            muted: ready && sink.audio.muted
            icon: muted ? "mute" : value < 50 ? "volLow" : "vol"
            iconColor: muted ? Theme.amber : Theme.fg
            clickable: true
            value: ready ? Math.round(sink.audio.volume * 100) : 0
            onPressedChanged: PopupState.suppressOsd = pressed
            onMoved: v => { sink.audio.muted = false; sink.audio.volume = v / 100; }
            onToggled: sink.audio.muted = !sink.audio.muted
        }

        // night light; the icon turns it on/off. No steps = off, all = warmest
        Level {
            id: night
            readonly property int span: NightLight.offTemp - NightLight.minTemp
            readonly property int shownTemp: NightLight.on ? NightLight.temp : NightLight.lastTemp
            property int dragValue: 0
            property int pendingTemp: -1
            enabled: NightLight.available
            icon: "moon"
            iconColor: NightLight.on ? Theme.nightLight : Theme.fg
            clickable: true
            // off: the last level stays, greyed
            fill: NightLight.on || pressed ? Theme.nightLight : Theme.border
            headFill: NightLight.on || pressed ? Theme.focus : Theme.dim
            value: pressed ? dragValue : Math.round(100 * Math.max(0, NightLight.offTemp - shownTemp) / span)
            readout: NightLight.on || pressed ? String(value) : "off"
            onMoved: v => {
                dragValue = v;
                pendingTemp = NightLight.offTemp - v / 100 * span;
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

    // ---------------- bottom row ----------------
    Row {
        id: buttons
        y: controls.height - controls.buttonsH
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
            width: controls.half; height: buttons.height
            icon: "bolt"
            label: "Power saver"
            showSwitch: true
            available: buttons.ppd
            on: buttons.ppd && PowerProfiles.profile === PowerProfile.PowerSaver
            onColor: Theme.green
            onClicked: PowerProfiles.profile = on ? PowerProfile.Balanced : PowerProfile.PowerSaver
        }
        SquareButton {
            width: controls.half; height: buttons.height
            icon: "eye"
            label: "Focus"
            showSwitch: true
            on: Modes.focus
            onColor: Theme.purple
            onClicked: Modes.focus = !Modes.focus
        }
    }
}
