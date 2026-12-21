import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// Power menu (replaces wlogout). Open with:  qs ipc call power toggle
// The screen dims and a black tab slides up out of the bottom border (same shape
// and motion as the OSD / notifications) with four buttons: icon over a small
// all-caps label; hovered, the button fills with its color and the icon turns
// black. Each shows its shortcut key in the top-left corner. Evenly spaced: sleep, lock, reboot
// (green), power off (red).
//   keys: S sleep · L lock · R reboot · P power off · arrows/h/l/j/k/Tab + Enter · Esc
// Clicking the dimmed area closes it.
Scope {
    id: power
    required property var lock         // Lock.qml
    property bool open: false
    property int selected: -1

    readonly property var entries: [
        { key: "S", label: "SLEEP",     icon: 0xf04b2, ink: Theme.fg,    run: () => Quickshell.execDetached(["sh", "-c", "loginctl lock-session && systemctl suspend"]) },
        { key: "L", label: "LOCK",      icon: 0xf033e, ink: Theme.fg,    run: () => power.lock.activate() },
        { key: "R", label: "REBOOT",    icon: 0xf0709, ink: Theme.green, run: () => Quickshell.execDetached(["systemctl", "reboot"]) },
        { key: "P", label: "POWER OFF", icon: 0xf0425, ink: Theme.red,   run: () => Quickshell.execDetached(["systemctl", "poweroff"]) },
    ]

    function toggle() { selected = -1; open = !open; }
    function trigger(i) { open = false; entries[i].run(); }
    function step(d) {
        const n = entries.length;
        selected = selected < 0 ? (d > 0 ? 0 : n - 1) : (selected + d + n) % n;
    }

    PanelWindow {
        id: win
        visible: power.open || tab.progress > 0 || dim.opacity > 0
        screen: Quickshell.screens.find(s => Hyprland.focusedMonitor && s.name === Hyprland.focusedMonitor.name)
            ?? Quickshell.screens[0]
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: power.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        WlrLayershell.namespace: "quickshell-power"
        color: "transparent"

        // dim: pure black, so the bottom border under it stays the tab's black (no seam at the joints)
        Rectangle {
            id: dim
            anchors.fill: parent
            color: "black"
            opacity: power.open ? 0.55 : 0
            Behavior on opacity { Anim { effects: true } }
            MouseArea {
                anchors.fill: parent
                enabled: power.open
                onClicked: power.open = false
            }
        }

        Item {
            anchors.fill: parent
            focus: true
            Keys.onPressed: event => {
                const k = event.key;
                const idx = power.entries.findIndex(e => Qt["Key_" + e.key] === k);
                if (idx >= 0) power.trigger(idx);
                else if (k === Qt.Key_Escape) power.open = false;
                else if ([Qt.Key_Right, Qt.Key_L, Qt.Key_Down, Qt.Key_J, Qt.Key_Tab].includes(k)) power.step(1);
                else if ([Qt.Key_Left, Qt.Key_H, Qt.Key_Up, Qt.Key_K, Qt.Key_Backtab].includes(k)) power.step(-1);
                else if ((k === Qt.Key_Return || k === Qt.Key_Enter || k === Qt.Key_Space) && power.selected >= 0)
                    power.trigger(power.selected);
                else return;
                event.accepted = true;
            }
        }

        // the tab, against the bottom border, centered on the area inside the frame
        TabBody {
            id: tab
            edge: "bottom"
            open: power.open
            padding: 14
            screen: win.screen
            width: Math.max(bodyW, animW) + 2 * r
            height: Theme.frameBorder + Math.max(bodyH, animH) + 16
            anchors.bottom: parent.bottom
            x: Math.round(Theme.barWidth + (win.width - Theme.barWidth - Theme.frameBorder - width) / 2)

            // clicks on the tab's background don't fall through to the dim (which closes)
            MouseArea {
                parent: tab.revealed
                anchors.fill: parent
                z: -1                    // under the buttons
            }

            Row {
                spacing: 8
                Repeater {
                    model: power.entries
                    Item {
                        id: cell
                        required property var modelData
                        required property int index
                        readonly property bool active: power.selected === index
                        width: 84
                        height: 84

                        Rectangle {
                            width: 84
                            height: 84
                            radius: Theme.radius
                            // hovered / selected: filled with the button's color, icon + label turn black
                            color: cell.active ? cell.modelData.ink : Theme.bgAlt
                            Behavior on color { ColorAnimation { duration: Theme.animFast } }

                            // its keyboard shortcut, in the top-left corner
                            StyledText {
                                x: 10
                                y: 7
                                text: cell.modelData.key
                                color: cell.active ? Theme.bg : Theme.dim
                                Behavior on color { ColorAnimation { duration: Theme.animFast } }
                                font.pixelSize: 11
                                font.weight: Font.Bold
                            }

                            Column {
                                anchors.centerIn: parent
                                spacing: 6
                                StyledText {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: Theme.g(cell.modelData.icon)
                                    color: cell.active ? Theme.bg : cell.modelData.ink
                                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                                    font.pixelSize: 24
                                }
                                StyledText {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: cell.modelData.label
                                    color: cell.active ? Theme.bg : cell.modelData.ink
                                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                                    font.pixelSize: 10
                                    font.weight: Font.Bold
                                    font.letterSpacing: 1.5
                                }
                            }
                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: power.selected = cell.index
                                onExited: if (power.selected === cell.index) power.selected = -1
                                onClicked: power.trigger(cell.index)
                            }
                        }
                    }
                }
            }
        }
    }
}
