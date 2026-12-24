import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// Power menu (replaces wlogout). Open with:  qs ipc call power toggle
// The screen dims and four cards rise in the middle. Sleep and lock act at once; reboot
// and power off have to be held for 0.7 s (Theme.hold) while the card fills with red.
//   keys: S sleep · L lock · hold R reboot · hold P power off
//         arrows/h/j/k/Tab select, Enter runs it (held for reboot / power off) · Esc
// Clicking the dimmed area closes it.
Scope {
    id: power
    required property var lock         // Lock.qml
    property bool open: false
    property int selected: -1
    property int holding: -1           // card being held
    property real held: 0              // 0..1

    readonly property var entries: [
        { key: "S", label: "Sleep",     icon: "moon",   hold: false, run: () => Quickshell.execDetached(["sh", "-c", "loginctl lock-session && systemctl suspend"]) },
        { key: "L", label: "Lock",      icon: "lock",   hold: false, run: () => power.lock.activate() },
        { key: "R", label: "Reboot",    icon: "reboot", hold: true,  run: () => Quickshell.execDetached(["systemctl", "reboot"]) },
        { key: "P", label: "Power off", icon: "power",  hold: true,  run: () => Quickshell.execDetached(["systemctl", "poweroff"]) },
    ]

    onOpenChanged: release()
    function toggle() { selected = -1; open = !open; }
    // press / release of a card or its key
    function press(i) {
        selected = i;
        if (!entries[i].hold) { open = false; entries[i].run(); return; }
        holding = i;
        fill.restart();
    }
    function release() { fill.stop(); holding = -1; held = 0; }
    function step(d) {
        const n = entries.length;
        release();
        selected = selected < 0 ? (d > 0 ? 0 : n - 1) : (selected + d + n) % n;
    }
    NumberAnimation {
        id: fill
        target: power; property: "held"; from: 0; to: 1; duration: Theme.hold
        onFinished: {
            const i = power.holding;
            if (i < 0) return;
            power.open = false;
            power.entries[i].run();
        }
    }

    PanelWindow {
        id: win
        visible: power.open
        screen: Quickshell.screens.find(s => Hyprland.focusedMonitor && s.name === Hyprland.focusedMonitor.name)
            ?? Quickshell.screens[0]
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: power.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        WlrLayershell.namespace: "quickshell-power"
        color: "#9905050a"

        MouseArea { anchors.fill: parent; onClicked: power.open = false }

        Item {
            id: keys
            anchors.fill: parent
            focus: true
            function cardFor(k) {
                if ([Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].includes(k)) return power.selected;
                return power.entries.findIndex(e => Qt["Key_" + e.key] === k);
            }
            Keys.onPressed: event => {
                const k = event.key, i = cardFor(k);
                event.accepted = true;
                if (event.isAutoRepeat) return;          // a held key repeats: only its first press counts
                if (i >= 0) power.press(i);
                else if (k === Qt.Key_Escape) power.open = false;
                else if ([Qt.Key_Right, Qt.Key_Down, Qt.Key_J, Qt.Key_Tab].includes(k)) power.step(1);
                else if ([Qt.Key_Left, Qt.Key_H, Qt.Key_Up, Qt.Key_K, Qt.Key_Backtab].includes(k)) power.step(-1);
                else event.accepted = false;
            }
            Keys.onReleased: event => { if (!event.isAutoRepeat && cardFor(event.key) >= 0) power.release(); }
        }

        Row {
            anchors.centerIn: parent
            spacing: Theme.gap
            Repeater {
                model: power.entries
                Item {
                    id: slot
                    required property var modelData
                    required property int index
                    readonly property bool active: power.selected === index
                    readonly property bool held: power.holding === index
                    readonly property color ink: active ? (modelData.hold ? "#ffffff" : Theme.bg) : Theme.fg
                    width: 176
                    height: 206

                    // the card rises in two hard steps, one card after the other
                    property real rise: 0
                    Connections {
                        target: power
                        function onOpenChanged() { rising.stop(); slot.rise = 0; if (power.open) rising.start(); }
                    }
                    SequentialAnimation {
                        id: rising
                        PauseAnimation { duration: 30 + slot.index * 35 }
                        PropertyAction { target: slot; property: "rise"; value: 0.5 }
                        PauseAnimation { duration: 70 }
                        PropertyAction { target: slot; property: "rise"; value: 1 }
                    }

                    Item {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: Math.round(parent.height * slot.rise)
                        clip: true

                        FloatPanel {
                            id: card
                            anchors.bottom: parent.bottom
                            width: slot.width
                            height: slot.height
                            radius: Theme.radius
                            color: !slot.active ? Theme.pane : slot.modelData.hold ? Theme.control : Theme.focus

                            // hold progress, filling up in ten blocks
                            Rectangle {
                                anchors.bottom: parent.bottom
                                visible: slot.held && height > 0
                                width: parent.width
                                height: parent.height * Math.floor(power.held * 10) / 10
                                radius: Theme.radius
                                color: Theme.red
                            }

                            LineIcon { x: 18; y: 20; name: slot.modelData.icon; size: 46; weight: 1.6; color: slot.ink }
                            WideText {
                                id: name
                                x: 18
                                anchors.bottom: hint.top
                                anchors.bottomMargin: 10
                                text: slot.modelData.label
                                color: slot.ink
                                font.pixelSize: 16
                            }
                            Rectangle {
                                anchors { right: parent.right; rightMargin: 18; verticalCenter: name.verticalCenter }
                                width: 20; height: 20; radius: Theme.radiusSmall
                                color: "transparent"
                                border { width: 1; color: slot.ink }
                                StyledText { anchors.centerIn: parent; text: slot.modelData.key; color: slot.ink; font.pixelSize: 11 }
                            }
                            StyledText {
                                id: hint
                                x: 18
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 18
                                text: slot.modelData.hold ? "Hold for 0.7 s" : "One press"
                                color: slot.active ? slot.ink : Theme.dim
                                font.pixelSize: 12
                            }
                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: power.selected = slot.index
                                onExited: { power.release(); if (power.selected === slot.index) power.selected = -1; }
                                onPressed: if (slot.modelData.hold) power.press(slot.index)
                                onReleased: power.release()
                                onCanceled: power.release()
                                onClicked: if (!slot.modelData.hold) power.press(slot.index)
                            }
                        }
                    }
                }
            }
        }
    }
}
