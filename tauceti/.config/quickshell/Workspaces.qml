import QtQuick
import Quickshell
import Quickshell.Hyprland

// Vertical list of this monitor's workspaces.
// The focused one is marked by a lime block, assembled from slabs in hard steps like the
// panels (Assemble.qml) while the block on the cell it left is taken apart the same way.
// Under each number: one square per window, up to four.
// While a special workspace (scratchpad, SUPER+S) is shown on this monitor, there is an
// "S" cell after them with an orange block, and the workspace underneath keeps a grey one.
// Last comes a free slot with a thin cross: click it to add a workspace. Gone while on an empty one.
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

    // ---- free slot: adds a workspace after this monitor's last one ----
    // not from an empty workspace: Hyprland drops it on leaving, so nothing would be added
    readonly property bool canAdd: !!(monitor && monitor.activeWorkspace && monitor.activeWorkspace.toplevels.values.length > 0)
    function add() {
        const used = Hyprland.workspaces.values.map(w => w.id);      // on every monitor
        let id = workspaces.length ? workspaces[workspaces.length - 1].id + 1 : 1;
        while (used.includes(id)) id++;
        if (specialOpen) toggleSpecial();    // close the scratchpad first
        go(id);
    }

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
    // where the block goes: the "S" cell (after the numbers) or the focused workspace
    readonly property int activeIndex: specialOpen ? workspaces.length : workspaces.findIndex(w => w.focused)

    function cellTop(i) { return i * Theme.itemSize + Theme.pillInset; }

    // Two blocks take turns: one arrives while the other leaves. They live outside the list,
    // because the list is rebuilt whenever a workspace appears or disappears.
    property int turn: 0
    property var lastKey: null               // what the current block marks: a workspace id or "special"
    function mark() {
        const blocks = [blockA, blockB], i = activeIndex;
        // -1 on the focused monitor is only a transient gap (e.g. a brand-new workspace is
        // focused before it shows up in the list); otherwise focus left this monitor
        if (i < 0) {
            if (!monitorFocused) { blocks[turn].open = false; lastKey = null; }
            return;
        }
        if (!specialOpen && !workspaces[i]) return;     // index not updated yet: called again when it is
        const key = specialOpen ? "special" : workspaces[i].id;
        if (key === lastKey) { blocks[turn].y = cellTop(i); return; }     // same one, its cell only moved
        blocks[turn].open = false;
        turn = 1 - turn;
        const b = blocks[turn];
        b.open = false;
        b.progress = 0;                      // may still be leaving another cell
        b.y = cellTop(i);
        b.fill = specialOpen ? Theme.special : Theme.focus;
        b.open = true;
        lastKey = key;
    }
    readonly property bool monitorFocused: !!(Hyprland.focusedMonitor && monitor && Hyprland.focusedMonitor.name === monitor.name)
    onMonitorFocusedChanged: mark()
    onActiveIndexChanged: mark()
    onWorkspacesChanged: mark()
    onSpecialOpenChanged: mark()
    Component.onCompleted: { Hyprland.refreshMonitors(); readSpecial(); mark(); }

    // a block lies under the label of the cell whose top is at `top`: its text turns black
    function coveredAt(top) { return [blockA, blockB].some(b => b.y === top && b.frame >= 3); }

    WorkspaceBlock { id: blockA; x: 4; width: ws.width - 8 }
    WorkspaceBlock { id: blockB; x: 4; width: ws.width - 8 }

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
                readonly property bool covered: ws.coveredAt(ws.cellTop(index))
                implicitWidth: Theme.barWidth
                implicitHeight: Theme.itemSize

                // hover corners / "visible on its monitor" outline, inset from the bar edges
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: Theme.pillInset
                    anchors.leftMargin: 4
                    anchors.rightMargin: 4
                    radius: Theme.radiusSmall
                    color: button.isUnder && !button.covered ? Theme.hover : "transparent"
                    border.width: button.isVisible ? 1 : 0
                    border.color: Theme.dim
                    Brackets { shown: hover.hovered && !button.covered }
                }

                Column {
                    id: label
                    readonly property color ink: button.covered ? Theme.bg : hover.hovered ? Theme.focus : Theme.fg
                    readonly property int windows: button.modelData.toplevels.values.length
                    anchors.centerIn: parent
                    spacing: 3
                    WideText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: button.modelData.name
                        color: label.ink
                        font.pixelSize: 12
                    }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 2
                        visible: label.windows > 0
                        Repeater {
                            model: Math.min(4, label.windows)
                            Rectangle { width: 3; height: 3; color: label.ink }
                        }
                    }
                }
                HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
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
            readonly property bool covered: ws.coveredAt(ws.cellTop(ws.workspaces.length))
            implicitWidth: Theme.barWidth
            implicitHeight: ws.specialOpen ? Theme.itemSize : 0
            visible: ws.specialOpen

            WideText {
                anchors.centerIn: parent
                text: "S"
                color: specialCell.covered ? Theme.bg : specialHover.hovered ? Theme.special : Theme.fg
                font.pixelSize: 12
            }
            HoverHandler { id: specialHover }
            MouseArea {
                anchors.fill: parent
                onClicked: ws.toggleSpecial()
            }
        }

        // free slot, like the empty ones on the lock screen
        Item {
            id: addCell
            implicitWidth: Theme.barWidth
            implicitHeight: Theme.itemSize
            visible: ws.canAdd

            Rectangle {
                anchors.fill: parent
                anchors.margins: Theme.pillInset
                anchors.leftMargin: 4
                anchors.rightMargin: 4
                radius: Theme.radiusSmall
                color: "#0b0b0e"
                Brackets { shown: addMouse.containsMouse }
            }
            Item {
                id: cross
                readonly property color ink: addMouse.containsMouse ? Theme.focus : "#6a6a76"
                anchors.centerIn: parent
                width: 11; height: 11
                Rectangle { y: 5; width: 11; height: 1; color: cross.ink }
                Rectangle { x: 5; width: 1; height: 11; color: cross.ink }
            }
            MouseArea {
                id: addMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: ws.add()
            }
        }
    }

    // scroll over the workspaces -> previous / next one on this monitor
    WheelHandler {
        onWheel: event => ws.go(event.angleDelta.y > 0 ? '"m-1"' : '"m+1"')
    }
}
