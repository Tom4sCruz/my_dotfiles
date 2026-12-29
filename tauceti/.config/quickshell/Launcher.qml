import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import "ship.js" as Ship
import "symbols.js" as Symbols

// App launcher: a floating panel in the middle of the screen, assembled from the top,
// with the ship and its asteroid in dots on the left.
// Open with:  qs ipc call launcher toggle
//   type          -> search apps (Enter launches, Space / arrow expands desktop actions)
//   "/" + query   -> symbol picker (7-wide grid, arrows + Enter/click copies)
//   "rice" + name  -> rice picker (screenshots, arrows + Enter/click switches; see bin/rice)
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

    // line icon for an app, from its desktop-entry categories
    function appIcon(e) {
        const c = (e.categories || []).join(" ") + " " + (e.name || "");
        const known = [["term", /TerminalEmulator|ConsoleOnly/], ["globe", /WebBrowser/], ["mail", /Email|InstantMessaging|Chat/],
            ["folder", /FileManager|FileTools/], ["music", /Audio|Music|Player|Video/], ["lock", /Security/],
            ["bt", /Bluetooth/], ["wifi", /Network/], ["eye", /Graphics|Viewer|Photo/], ["chip", /Settings|System|HardwareSettings|Electronics/],
            ["term", /Development|TextEditor|IDE/]];
        const hit = known.find(k => k[1].test(c));
        return hit ? hit[0] : "box";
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

    // clicks anywhere outside the panel close it (Top layer, below the panel's Overlay)
    PanelWindow {
        visible: launcher.open
        screen: win.screen
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "quickshell-launcher-backdrop"
        color: "transparent"
        MouseArea {
            anchors.fill: parent
            onClicked: launcher.open = false
        }
    }

    // the panel, centered on the area beside the bar
    PanelWindow {
        id: win
        visible: launcher.open || asm.progress > 0
        screen: Quickshell.screens.find(s => Hyprland.focusedMonitor && s.name === Hyprland.focusedMonitor.name)
            ?? Quickshell.screens[0]
        anchors { top: true; left: true }
        margins.left: screen ? Math.round(Theme.panelX + (screen.width - Theme.panelX - Theme.gap - width) / 2) : 0
        margins.top: screen ? Math.round((screen.height - height) / 2) : 0
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell-launcher"
        WlrLayershell.keyboardFocus: launcher.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        color: "transparent"
        implicitWidth: Theme.padding + tile.width + 524 + 2 * Theme.padding
        implicitHeight: Theme.padding + queryRow.height + 10 + box.listH + 14 + hints.height + Theme.padding

        Assemble {
            id: asm
            anchors.fill: parent
            edge: "top"
            open: launcher.open

            FloatPanel {
                id: box
                anchors.fill: parent
                readonly property int rowH: 42
                readonly property int listH: 8 * (rowH + 3) - 3
                MouseArea { anchors.fill: parent }    // clicks inside don't close
            }

            // ---- ship ----
            Item {
                id: tile
                x: Theme.padding
                width: 192
                height: parent.height
                Text {
                    x: Math.round((parent.width - width) / 2)      // whole pixels: an even dot grid
                    y: Math.round((parent.height - height) / 2)
                    text: Ship.art
                    textFormat: Text.PlainText
                    color: Theme.faint
                    font.family: Theme.font
                    font.pixelSize: 10                             // size and line height: same as in art/ship.py
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 13
                }
            }

            Item {
                id: main
                x: tile.x + tile.width + Theme.padding
                y: Theme.padding
                width: parent.width - x - Theme.padding
                height: parent.height - 2 * Theme.padding

                // ---- query ----
                Item {
                    id: queryRow
                    width: parent.width
                    height: 42

                    LineIcon {
                        id: searchIcon
                        x: 8
                        anchors.verticalCenter: parent.verticalCenter
                        name: launcher.symbolMode ? "omega" : launcher.riceMode ? "rice" : "find"
                        size: 24
                        color: Theme.dim
                    }

                    TextInput {
                        id: input
                        anchors.left: searchIcon.right
                        anchors.leftMargin: 12
                        anchors.right: modeTag.visible ? modeTag.left : parent.right
                        anchors.rightMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        color: Theme.fg
                        selectionColor: Theme.focus
                        selectedTextColor: Theme.bg
                        font.family: Theme.wide
                        font.variableAxes: Theme.wideAxes(400)
                        font.weight: Font.Normal
                        font.pixelSize: 18
                        font.capitalization: Font.AllUppercase     // only drawn that way: the query keeps its case
                        font.letterSpacing: 0.5
                        clip: true
                        focus: true
                        text: launcher.query
                        onTextChanged: if (text !== launcher.query) launcher.query = text
                        cursorDelegate: Rectangle {
                            width: 3
                            color: Theme.focus
                            visible: input.activeFocus
                        }

                        Connections {
                            target: launcher
                            function onOpenChanged() { if (launcher.open) input.forceActiveFocus(); }
                        }

                        WideText {
                            x: 8
                            anchors.verticalCenter: parent.verticalCenter
                            visible: input.text === ""
                            text: "Search"
                            color: Theme.border
                            weight: 400
                            font.pixelSize: 18
                            font.capitalization: Font.AllUppercase
                            font.letterSpacing: 0.5
                        }

                        Keys.onPressed: event => {
                            const k = event.key;
                            const grid = launcher.symbolMode || launcher.riceMode;
                            const cols = launcher.riceMode ? 2 : 7;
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

                    StyledText {
                        id: modeTag
                        visible: launcher.symbolMode || launcher.riceMode
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: launcher.count + (launcher.riceMode ? " rices" : " symbols")
                        color: Theme.dim
                        font.pixelSize: 12
                    }
                }

                // ---- app list ----
                ListView {
                    id: appList
                    visible: !launcher.symbolMode && !launcher.riceMode
                    y: queryRow.height + 10
                    width: parent.width
                    height: box.listH
                    clip: true
                    spacing: 3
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
                        readonly property color ink: active ? Theme.bg : Theme.fg
                        width: appList.width
                        height: isAction ? 32 : box.rowH
                        radius: Theme.radiusSmall
                        color: active ? Theme.focus : "transparent"

                        LineIcon {
                            x: 11
                            anchors.verticalCenter: parent.verticalCenter
                            visible: !appRow.isAction
                            name: launcher.appIcon(appRow.modelData.entry)
                            size: 20
                            color: appRow.ink
                        }
                        WideText {
                            id: appName
                            x: 42
                            width: Math.min(implicitWidth, 340)
                            anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            text: appRow.isAction ? appRow.modelData.action.name : appRow.modelData.entry.name
                            color: appRow.isAction && !appRow.active ? Theme.bone : appRow.ink
                            weight: 400
                            font.pixelSize: appRow.isAction ? 12 : 13
                            font.capitalization: Font.AllUppercase
                            font.letterSpacing: 0.5
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: launcher.sel = appRow.index
                            onClicked: launcher.activate(appRow.index)
                        }

                        // what it is, on the right
                        StyledText {
                            anchors.left: appName.right
                            anchors.leftMargin: 16
                            anchors.right: parent.right
                            anchors.rightMargin: appRow.hasActions ? 38 : 14
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignRight
                            elide: Text.ElideRight
                            visible: !appRow.isAction
                            text: appRow.modelData.entry.genericName === appRow.modelData.entry.name ? "" : appRow.modelData.entry.genericName || ""
                            color: appRow.active ? Theme.bg : Theme.dim
                            font.pixelSize: 12
                        }

                        // has desktop actions: points right when collapsed, down when open
                        LineIcon {
                            visible: appRow.hasActions
                            anchors.right: parent.right
                            anchors.rightMargin: 12
                            anchors.verticalCenter: parent.verticalCenter
                            name: "right"
                            size: 16
                            rotation: launcher.expanded === appRow.modelData.entry.id ? 90 : 0
                            color: appRow.active ? Theme.bg : Theme.dim
                            MouseArea {
                                anchors.fill: parent
                                anchors.margins: -8
                                cursorShape: Qt.PointingHandCursor
                                onClicked: launcher.toggleExpand(appRow.index)
                            }
                        }
                    }
                }

                // ---- symbol grid (7 wide) ----
                GridView {
                    id: symGrid
                    visible: launcher.symbolMode
                    y: queryRow.height + 10
                    width: parent.width
                    height: box.listH
                    clip: true
                    cellWidth: Math.floor(width / 7)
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
                            radius: Theme.radiusSmall
                            color: cellItem.flash ? Theme.bone : cellItem.active ? Theme.focus : Theme.panel

                            Text {
                                anchors.centerIn: parent
                                anchors.verticalCenterOffset: -5
                                text: cellItem.modelData.ch
                                color: cellItem.active || cellItem.flash ? Theme.bg : Theme.fg
                                font.family: Theme.font
                                font.pixelSize: 24
                            }
                            StyledText {
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 5
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: parent.width - 8
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                                text: cellItem.modelData.name
                                color: cellItem.active || cellItem.flash ? Theme.bg : Theme.dim
                                font.pixelSize: 9
                                font.weight: Font.Normal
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

                // ---- rice grid (2 wide) ----
                GridView {
                    id: riceGrid
                    visible: launcher.riceMode
                    y: queryRow.height + 10
                    width: parent.width
                    height: box.listH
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
                            radius: Theme.radiusSmall
                            color: riceItem.active ? Theme.focus : Theme.panel

                            ClippingRectangle {
                                id: shot
                                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 4 }
                                height: Math.round(width * 9 / 16)
                                radius: Theme.radiusSmall
                                color: Theme.control
                                Image {
                                    anchors.fill: parent
                                    source: riceItem.modelData.preview !== "" ? "file://" + riceItem.modelData.preview : ""
                                    fillMode: Image.PreserveAspectCrop
                                    sourceSize.width: parent.width * 2
                                    asynchronous: true
                                    smooth: true
                                }
                            }
                            WideText {
                                anchors { left: parent.left; right: parent.right; top: shot.bottom; bottom: parent.bottom; leftMargin: 9; rightMargin: 9 }
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideRight
                                text: riceItem.modelData.name
                                color: riceItem.active ? Theme.bg : Theme.fg
                                font.pixelSize: 12
                            }
                            StyledText {
                                visible: riceItem.modelData.current
                                anchors { right: parent.right; top: shot.bottom; bottom: parent.bottom; rightMargin: 9 }
                                verticalAlignment: Text.AlignVCenter
                                text: "in use"
                                color: riceItem.active ? Theme.bg : Theme.dim
                                font.pixelSize: 11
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

                StyledText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: queryRow.height + 40
                    visible: launcher.count === 0
                    text: launcher.symbolMode ? "No symbols" : launcher.riceMode ? "No rices" : "No apps"
                    color: Theme.dim
                }

                // ---- hints ----
                Row {
                    id: hints
                    anchors.bottom: parent.bottom
                    x: 8
                    height: 18
                    spacing: 18
                    Repeater {
                        model: [["↵", launcher.symbolMode ? "Copy" : launcher.riceMode ? "Switch" : "Open"], ["↑↓", "Move"], ["/", "Symbols"], ["rice", "Rices"], ["Esc", "Close"]]
                        Row {
                            id: hintItem
                            required property var modelData
                            spacing: 7
                            Rectangle {
                                width: Math.max(18, keyText.implicitWidth + 8); height: 18; radius: Theme.radiusSmall
                                color: "transparent"
                                border { width: 1; color: Theme.dim }
                                StyledText { id: keyText; anchors.centerIn: parent; text: hintItem.modelData[0]; color: Theme.bone; font.pixelSize: 11 }
                            }
                            StyledText { anchors.verticalCenter: parent.verticalCenter; text: hintItem.modelData[1]; color: Theme.bone; font.pixelSize: 12 }
                        }
                    }
                }
            }
        }
    }
}
