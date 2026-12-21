import QtQuick
import Quickshell
import Quickshell.Hyprland

// Vertical list of this monitor's workspaces.
// The focused one is marked by a single white rounded square that "dashes" between
// cells: its leading edge shoots ahead, the trailing edge catches up, so it stretches
// into a pill on the way and settles back into a square on the target.
// While a special workspace (scratchpad, SUPER+S) is shown on this monitor, an "S" cell
// slides in at the bottom, the indicator dashes there and turns light green, and the
// workspace underneath keeps a grey square.
Item {
    id: ws
    required property var screen
    readonly property var monitor: Hyprland.monitorFor(screen)

    implicitWidth: list.implicitWidth
    implicitHeight: list.implicitHeight

    function go(target) { Hyprland.dispatch("hl.dsp.focus({ workspace = " + target + " })"); }

    readonly property var workspaces: Hyprland.workspaces.values
        .filter(w => w.id > 0 && w.monitor && ws.monitor && w.monitor.name === ws.monitor.name)
        .sort((a, b) => a.id - b.id)
    // ---- special workspace shown on this monitor ("special:magic"), "" if none ----
    // quickshell has no property for it: follow Hyprland's "activespecial" event
    // ("<name>,<monitor>", empty name when it closes) and the monitor's ipc object at startup.
    property string special: ""
    readonly property bool specialOpen: special !== ""
    readonly property string specialShort: special.replace(/^special:/, "")
    function readSpecial() {
        const o = monitor ? monitor.lastIpcObject : null;
        special = o && o.specialWorkspace && o.specialWorkspace.name ? o.specialWorkspace.name : "";
    }
    function toggleSpecial() {
        Hyprland.dispatch('hl.dsp.workspace.toggle_special("' + (specialShort || "magic") + '")');
    }
    Connections {
        target: Hyprland
        function onRawEvent(e) {
            if (e.name !== "activespecial" || !ws.monitor) return;
            const cut = e.data.lastIndexOf(",");
            if (e.data.slice(cut + 1) === ws.monitor.name) ws.special = e.data.slice(0, cut);
        }
    }
    Connections {
        target: ws.monitor
        function onLastIpcObjectChanged() { ws.readSpecial(); }
    }

    // regular workspace behind the scratchpad (the one this monitor is showing)
    readonly property int underIndex: {
        const a = monitor && monitor.activeWorkspace;
        const i = a ? workspaces.findIndex(w => w.id === a.id) : -1;
        return i >= 0 ? i : workspaces.findIndex(w => w.focused);
    }
    // where the indicator goes: the "S" cell (after the numbers) or the focused workspace
    readonly property int activeIndex: specialOpen ? workspaces.length : workspaces.findIndex(w => w.focused)

    // indicator edges (y of its top and bottom), animated separately
    property real indTop: 0
    property real indBot: 0
    function edgeTop(i) { return i * Theme.itemSize + Theme.pillInset; }
    function edgeBot(i) { return (i + 1) * Theme.itemSize - Theme.pillInset; }

    // the focused monitor is this one: an activeIndex of -1 is then only a transient gap
    // (e.g. a brand-new workspace is focused before it shows up in the list), not focus leaving
    readonly property bool monitorFocused: !!(Hyprland.focusedMonitor && monitor && Hyprland.focusedMonitor.name === monitor.name)
    onMonitorFocusedChanged: if (!monitorFocused && activeIndex < 0) lastIndex = -1

    property int lastIndex: -1
    onActiveIndexChanged: {
        const i = activeIndex;
        if (i < 0) {                             // focus left this monitor: fade out, snap back later
            if (!monitorFocused) lastIndex = -1;  // otherwise keep the position and dash on from it
            return;
        }
        const t = edgeTop(i), b = edgeBot(i);
        if (lastIndex < 0 || !dash.ready) {      // first show / coming from another monitor: snap
            dash.stop();
            indTop = t; indBot = b;
        } else {
            const down = t > indTop;
            const cells = Math.max(1, Math.round(Math.abs(t - indTop) / Theme.itemSize));
            const lead = 120 + 25 * Math.min(cells, 6);
            const trail = lead + 140;
            topAnim.to = t;  topAnim.duration = down ? trail : lead;
            topAnim.easing.type = down ? Easing.InOutCubic : Easing.OutCubic;
            botAnim.to = b;  botAnim.duration = down ? lead : trail;
            botAnim.easing.type = down ? Easing.OutCubic : Easing.InOutCubic;
            dash.restart();                      // starts from the current edges, so interruptions stay smooth
        }
        lastIndex = i;
    }
    Component.onCompleted: { Hyprland.refreshMonitors(); readSpecial(); if (activeIndex >= 0) { indTop = edgeTop(activeIndex); indBot = edgeBot(activeIndex); } lastIndex = activeIndex; dash.ready = true; }

    ParallelAnimation {
        id: dash
        property bool ready: false
        NumberAnimation { id: topAnim; target: ws; property: "indTop" }
        NumberAnimation { id: botAnim; target: ws; property: "indBot" }
    }

    Rectangle {
        id: indicator
        readonly property real baseH: Theme.itemSize - 2 * Theme.pillInset
        readonly property real baseW: Theme.barWidth - 2 * Theme.pillInset
        // thin out a little while stretched, like a liquid drop
        readonly property real squeeze: Math.min(4, Math.max(0, (height - baseH) / Theme.itemSize * 3))
        y: ws.indTop
        height: Math.max(0, ws.indBot - ws.indTop)
        width: baseW - squeeze
        x: (ws.width - width) / 2
        radius: Theme.radiusSmall
        color: ws.specialOpen ? Theme.greenLight : Theme.fg
        Behavior on color { ColorAnimation { duration: 300; easing.type: Easing.InOutCubic } }
        opacity: ws.activeIndex >= 0 || (ws.monitorFocused && ws.lastIndex >= 0) ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.animFast } }
    }

    Column {
        id: list

        Repeater {
            model: ws.workspaces

            Item {
                id: button
                required property var modelData
                required property int index
                readonly property bool isActive: modelData.focused              // waybar "active"
                readonly property bool isUnder: ws.specialOpen && index === ws.underIndex // behind the scratchpad
                readonly property bool isVisible: modelData.active && !isActive && !isUnder // shown on its monitor
                // the white indicator is over this cell's center (also while dashing past it)
                readonly property real center: (index + 0.5) * Theme.itemSize
                readonly property bool covered: indicator.opacity > 0.5 && ws.indTop <= center && ws.indBot >= center
                implicitWidth: Theme.barWidth
                implicitHeight: Theme.itemSize

                // hover highlight / "visible on its monitor" outline, inset from the bar edges
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: Theme.pillInset
                    radius: Theme.radiusSmall
                    color: button.covered ? "transparent"
                         : button.isUnder || hover.hovered ? Theme.barHover : "transparent"
                    border.width: button.isVisible ? 1 : 0
                    border.color: Theme.fg
                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                }

                StyledText {
                    id: label
                    anchors.centerIn: parent
                    text: button.modelData.name
                    color: button.covered ? Theme.bg : Theme.fg
                }
                HoverHandler { id: hover }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        if (ws.specialOpen) ws.toggleSpecial();   // close the scratchpad first
                        if (!button.isUnder) ws.go(button.modelData.id);
                    }
                }
            }
        }

        // "S": the special workspace, only while it's shown on this monitor
        Item {
            id: specialCell
            readonly property real center: (ws.workspaces.length + 0.5) * Theme.itemSize
            readonly property bool covered: indicator.opacity > 0.5 && ws.indTop <= center && ws.indBot >= center
            implicitWidth: Theme.barWidth
            implicitHeight: ws.specialOpen ? Theme.itemSize : 0
            Behavior on implicitHeight { NumberAnimation { duration: Theme.anim; easing.type: Easing.OutCubic } }
            opacity: implicitHeight / Theme.itemSize
            clip: true

            Rectangle {
                anchors.fill: parent
                anchors.margins: Theme.pillInset
                radius: Theme.radiusSmall
                color: !specialCell.covered && specialHover.hovered ? Theme.barHover : "transparent"
            }
            StyledText {
                anchors.centerIn: parent
                text: "S"
                color: specialCell.covered ? Theme.bg : Theme.fg
            }
            HoverHandler { id: specialHover }
            MouseArea {
                anchors.fill: parent
                onClicked: ws.toggleSpecial()
            }
        }
    }

    // scroll over the workspaces -> previous / next one on this monitor
    WheelHandler {
        onWheel: event => ws.go(event.angleDelta.y > 0 ? '"m-1"' : '"m+1"')
    }
}
