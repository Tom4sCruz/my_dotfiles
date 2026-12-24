import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import "symbols.js" as Symbols

// App launcher (replaces wofi; same look). Open with:  qs ipc call launcher toggle
//   type          -> search apps (Enter launches, Space expands desktop actions)
//   ">" + query   -> symbol picker (6-wide grid, arrows + Enter/click copies)
//   "rice" + name -> rice picker (screenshots, arrows + Enter/click switches; see bin/rice)
//   Esc / click outside closes
Scope {
    id: launcher
    property bool open: false
    property string query: ""
    property int sel: 0
    property string expanded: ""            // desktop-entry id whose actions are shown
    property int flashed: -1                 // symbol cell flashing green after copy

    readonly property bool symbolMode: query.startsWith("/")
    readonly property bool riceMode: /^rice(\s|$)/i.test(query)
    readonly property string font: "BlexMono Nerd Font"

    function toggle() {
        if (open) { open = false; return; }
        query = ""; sel = 0; expanded = ""; flashed = -1;
        open = true;
    }
    onQueryChanged: { sel = 0; expanded = ""; }

    // ---------- apps ----------
    function appScore(e, q) {
        const name = (e.name || "").toLowerCase();
        if (name.startsWith(q)) return 4;
        if (name.split(/[\s\-_.]+/).some(w => w.startsWith(q))) return 3;
        if (name.includes(q)) return 2;
        const extra = [e.genericName || "", (e.keywords || []).join(" "), e.id || ""].join(" ").toLowerCase();
        return extra.includes(q) ? 1 : 0;
    }

    readonly property var apps: {
        if (symbolMode || riceMode) return [];
        const q = query.trim().toLowerCase();
        const all = DesktopEntries.applications.values.filter(e => !e.noDisplay);
        const scored = all.map(e => ({ e: e, s: q === "" ? 1 : appScore(e, q) })).filter(x => x.s > 0);
        scored.sort((a, b) => b.s - a.s || a.e.name.localeCompare(b.e.name));
        return scored.map(x => x.e);
    }

    // apps + expanded action sub-rows: { entry, action }
    readonly property var appRows: {
        const rows = [];
        for (const e of apps) {
            rows.push({ entry: e, action: null });
            if (e.id === expanded) for (const a of (e.actions || [])) rows.push({ entry: e, action: a });
        }
        return rows;
    }

    // ---------- symbols ----------
    // precomputed once: words of name + aliases
    readonly property var symIndex: Symbols.list.map((s, i) => ({
        ch: s[0], name: s[1], i: i,
        words: (s[1] + " " + s[2]).toLowerCase().split(/[\s\-]+/).filter(w => w !== "")
    }))

    readonly property var symbols: {
        if (!symbolMode) return [];
        const q = query.slice(1).trim().toLowerCase();
        if (q === "") return symIndex;
        const qwords = q.split(/\s+/);
        const res = [];
        for (const s of symIndex) {
            let score = 0;
            if (q.includes(s.ch.toLowerCase()) && !/^[a-z0-9 ]+$/.test(q)) score = 100;   // typed the char itself
            else {
                for (const w of qwords) {
                    let best = 0;
                    for (const sw of s.words) {
                        if (sw === w) { best = 2; break; }
                        if (sw.startsWith(w)) best = 1;
                    }
                    if (best === 0) { score = 0; break; }
                    score += best;
                }
            }
            if (score > 0) res.push({ s: s, score: score });
        }
        res.sort((a, b) => b.score - a.score || a.s.i - b.s.i);
        return res.map(x => x.s);
    }

    // ---------- rices ----------
    readonly property string riceBin: Quickshell.env("HOME") + "/.local/bin/rice"
    property var allRices: []                // [{ name, preview, current }], read each time the mode opens
    onRiceModeChanged: if (riceMode) riceList.running = true
    Process {
        id: riceList
        command: [launcher.riceBin, "list", "--json"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { launcher.allRices = JSON.parse(text); }
                catch (e) { launcher.allRices = []; console.warn("rice list:", e); }
            }
        }
    }
    readonly property var rices: {
        if (!riceMode) return [];
        const q = query.slice(4).trim().toLowerCase();
        return allRices.filter(r => r.name.toLowerCase().includes(q));
    }

    readonly property int count: symbolMode ? symbols.length : riceMode ? rices.length : appRows.length

    // show/hide the desktop actions of the app at row i; false if it has none
    function toggleExpand(i) {
        const r = appRows[i];
        if (!r || !(r.entry.actions || []).length) return false;
        expanded = expanded === r.entry.id ? "" : r.entry.id;
        sel = appRows.findIndex(x => x.entry.id === r.entry.id && !x.action);
        return true;
    }

    function activate(i) {
        if (i < 0 || i >= count) return;
        if (symbolMode) {
            Quickshell.execDetached(["wl-copy", "--", symbols[i].ch]);
            flashed = i;
            closeAfterFlash.restart();
        } else if (riceMode) {
            open = false;
            // detached: switching restarts this shell
            if (!rices[i].current) Quickshell.execDetached([riceBin, "switch", rices[i].name]);
        } else {
            const r = appRows[i];
            open = false;
            r.action ? r.action.execute() : r.entry.execute();
        }
    }

    Timer {
        id: closeAfterFlash
        interval: 140
        onTriggered: { launcher.open = false; launcher.flashed = -1; }
    }

    PanelWindow {
        visible: launcher.open
        screen: Quickshell.screens.find(s => Hyprland.focusedMonitor && s.name === Hyprland.focusedMonitor.name)
            ?? Quickshell.screens[0]
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        WlrLayershell.namespace: "quickshell-launcher"
        color: Qt.rgba(16 / 255, 16 / 255, 16 / 255, 0.75)

        MouseArea {
            anchors.fill: parent
            onClicked: launcher.open = false
        }

        Rectangle {
            id: box
            anchors.centerIn: parent
            width: 500
            height: 400
            color: Theme.bg
            border.color: "#101010"
            border.width: 2

            MouseArea { anchors.fill: parent }    // clicks inside don't close

            // ---- input ----
            Rectangle {
                id: inputBox
                x: 12; y: 12
                width: parent.width - 24
                height: 30
                color: input.activeFocus ? "transparent" : "#101010"
                border.color: Theme.fg
                border.width: input.activeFocus ? 1 : 0

                TextInput {
                    id: input
                    anchors.fill: parent
                    anchors.leftMargin: 6
                    anchors.rightMargin: modeTag.visible ? modeTag.width + 12 : 6
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.fg
                    selectionColor: Theme.fg
                    selectedTextColor: Theme.bg
                    font.family: launcher.font
                    font.pixelSize: 16
                    clip: true
                    focus: launcher.open
                    text: launcher.query
                    onTextChanged: if (text !== launcher.query) launcher.query = text
                    onVisibleChanged: if (visible) forceActiveFocus()

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: input.text === ""
                        text: "Search...   ( / symbols, rice )"
                        color: Theme.dim
                        font: input.font
                    }

                    Keys.onPressed: event => {
                        const k = event.key;
                        const grid = launcher.symbolMode || launcher.riceMode;
                        const cols = launcher.riceMode ? 2 : 6;
                        const n = launcher.count;
                        const move = d => { launcher.sel = Math.max(0, Math.min(n - 1, launcher.sel + d)); };
                        if (k === Qt.Key_Escape) launcher.open = false;
                        else if (k === Qt.Key_Return || k === Qt.Key_Enter) launcher.activate(launcher.sel);
                        else if (k === Qt.Key_Down || (k === Qt.Key_Tab && !grid)) move(grid ? cols : 1);
                        else if (k === Qt.Key_Up || (k === Qt.Key_Backtab && !grid)) move(grid ? -cols : -1);
                        else if (grid && k === Qt.Key_Right) move(1);
                        else if (grid && k === Qt.Key_Left) move(-1);
                        else if (!grid && k === Qt.Key_Space && n > 0) {
                            if (!launcher.toggleExpand(launcher.sel)) return;   // no actions: types a space
                        }
                        else return;
                        event.accepted = true;
                    }
                }

                Text {
                    id: modeTag
                    visible: launcher.symbolMode || launcher.riceMode
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: (launcher.riceMode ? "RICES · " : "SYMBOLS · ") + launcher.count
                    color: Theme.dim
                    font.family: Theme.font
                    font.pixelSize: 10
                    font.letterSpacing: 1.5
                    font.weight: Font.Bold
                }
            }

            // ---- app list (wofi look) ----
            ListView {
                id: appList
                visible: !launcher.symbolMode && !launcher.riceMode
                x: 12; y: inputBox.y + inputBox.height + 8
                width: parent.width - 24
                height: parent.height - y - 12
                clip: true
                model: launcher.appRows
                currentIndex: launcher.sel
                onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)
                boundsBehavior: Flickable.StopAtBounds

                delegate: Rectangle {
                    id: appRow
                    required property var modelData
                    required property int index
                    readonly property bool isAction: modelData.action !== null
                    readonly property bool active: launcher.sel === index
                    readonly property bool hasActions: !isAction && (modelData.entry.actions || []).length > 0
                    width: appList.width - (isAction ? 10 : 0)
                    x: isAction ? 5 : 0
                    height: 24
                    color: active && !isAction ? Theme.fg : isAction ? "#101010" : "transparent"
                    border.color: Theme.fg
                    border.width: active && isAction ? 1 : 0

                    Text {
                        x: appRow.isAction ? 14 : 4
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - x - (appRow.hasActions ? 28 : 4)
                        elide: Text.ElideRight
                        text: appRow.isAction ? appRow.modelData.action.name : appRow.modelData.entry.name
                        color: appRow.active && !appRow.isAction ? "#101010" : Theme.fg
                        font.family: launcher.font
                        font.pixelSize: 16
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: launcher.sel = appRow.index
                        onClicked: launcher.activate(appRow.index)
                    }

                    // has desktop actions: points left when collapsed, down when open
                    Text {
                        visible: appRow.hasActions
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: "▾"
                        rotation: launcher.expanded === appRow.modelData.entry.id ? 0 : 90
                        Behavior on rotation { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                        color: appRow.active ? "#101010" : Theme.fg
                        font.family: launcher.font
                        font.pixelSize: 16

                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -6
                            cursorShape: Qt.PointingHandCursor
                            onClicked: launcher.toggleExpand(appRow.index)
                        }
                    }
                }
            }

            // ---- symbol grid ----
            GridView {
                id: symGrid
                visible: launcher.symbolMode
                x: 12; y: inputBox.y + inputBox.height + 10
                width: parent.width - 24
                height: parent.height - y - 12
                clip: true
                cellWidth: width / 6
                cellHeight: cellWidth
                model: launcher.symbols
                currentIndex: launcher.sel
                onCurrentIndexChanged: positionViewAtIndex(currentIndex, GridView.Contain)
                boundsBehavior: Flickable.StopAtBounds

                delegate: Item {
                    id: cellItem
                    required property var modelData
                    required property int index
                    readonly property bool active: launcher.sel === index
                    readonly property bool flash: launcher.flashed === index
                    width: symGrid.cellWidth
                    height: symGrid.cellHeight

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 3
                        color: cellItem.flash ? Theme.green : cellItem.active ? Theme.fg : Theme.panel

                        Text {
                            anchors.centerIn: parent
                            anchors.verticalCenterOffset: -4
                            text: cellItem.modelData.ch
                            color: cellItem.active || cellItem.flash ? "black" : Theme.fg
                            font.family: launcher.font
                            font.pixelSize: 24
                        }
                        Text {
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 4
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: parent.width - 8
                            horizontalAlignment: Text.AlignHCenter
                            elide: Text.ElideRight
                            text: cellItem.modelData.name.toUpperCase()
                            color: cellItem.active || cellItem.flash ? "#3a3a3a" : Theme.dim
                            font.family: Theme.font
                            font.pixelSize: 7
                            font.letterSpacing: 0.5
                        }
                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: launcher.sel = cellItem.index
                            onClicked: launcher.activate(cellItem.index)
                        }
                    }
                }
            }

            // ---- rice grid ----
            GridView {
                id: riceGrid
                visible: launcher.riceMode
                x: 12; y: inputBox.y + inputBox.height + 10
                width: parent.width - 24
                height: parent.height - y - 12
                clip: true
                cellWidth: width / 2
                cellHeight: height / 2
                model: launcher.rices
                currentIndex: launcher.sel
                onCurrentIndexChanged: positionViewAtIndex(currentIndex, GridView.Contain)
                boundsBehavior: Flickable.StopAtBounds

                delegate: Item {
                    id: riceItem
                    required property var modelData
                    required property int index
                    readonly property bool active: launcher.sel === index
                    width: riceGrid.cellWidth
                    height: riceGrid.cellHeight

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 3
                        color: riceItem.active ? Theme.fg : Theme.panel

                        Image {
                            id: shot
                            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 3 }
                            height: Math.round(width * 9 / 16)
                            source: riceItem.modelData.preview !== "" ? "file://" + riceItem.modelData.preview : ""
                            fillMode: Image.PreserveAspectCrop
                            clip: true
                            sourceSize.width: width * 2
                            asynchronous: true
                        }
                        Text {
                            anchors { left: parent.left; right: parent.right; top: shot.bottom; bottom: parent.bottom; leftMargin: 6; rightMargin: 6 }
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideRight
                            text: riceItem.modelData.name.toUpperCase() + (riceItem.modelData.current ? " · CURRENT" : "")
                            color: riceItem.active ? "black" : Theme.fg
                            font.family: Theme.font
                            font.pixelSize: 9
                            font.letterSpacing: 0.5
                        }
                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: launcher.sel = riceItem.index
                            onClicked: launcher.activate(riceItem.index)
                        }
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: launcher.count === 0
                text: launcher.symbolMode ? "NO SYMBOLS" : launcher.riceMode ? "NO RICES" : "NO APPS"
                color: Theme.dim
                font.family: Theme.font
                font.pixelSize: 11
                font.letterSpacing: 1.5
            }
        }
    }
}
