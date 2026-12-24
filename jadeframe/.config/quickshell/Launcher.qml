import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import "symbols.js" as Symbols

// App launcher: a translucent, blurred panel in the middle of the screen with a
// 9:16 picture on the left (Theme.launcherImage).
// Open with:  qs ipc call launcher toggle
//   type          -> search apps (Enter launches, Space / chevron expands desktop actions)
//   "/" + query   -> symbol picker (5-wide grid, arrows + Enter/click copies)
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

    // 0 = hidden, 1 = shown (fade + slight zoom; hyprland's layer animations are disabled for quickshell-* in hyprland.lua)
    property real shown: open ? 1 : 0
    Behavior on shown {
        NumberAnimation {
            duration: launcher.open ? Theme.anim : Theme.animFast
            easing.type: launcher.open ? Easing.OutCubic : Easing.InCubic
        }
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

    // the panel, centered on the area inside the frame; translucent and blurred
    // (blur: layer rule "quickshell-launcher" in hyprland.lua)
    PanelWindow {
        id: win
        visible: launcher.shown > 0
        screen: Quickshell.screens.find(s => Hyprland.focusedMonitor && s.name === Hyprland.focusedMonitor.name)
            ?? Quickshell.screens[0]
        anchors { top: true; left: true }
        margins.left: screen ? Math.round(Theme.barWidth + (screen.width - Theme.barWidth - Theme.frameBorder - width) / 2) : 0
        margins.top: screen ? Math.round((screen.height - height) / 2) : 0
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell-launcher"
        WlrLayershell.keyboardFocus: launcher.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        color: "transparent"
        implicitWidth: box.width
        implicitHeight: box.height

        Rectangle {
            id: box
            readonly property int pad: 12
            readonly property int rowH: 40
            readonly property int rows: 8
            readonly property int contentH: inputBox.height + 10 + rows * rowH
            readonly property color tint: Qt.rgba(1, 1, 1, 0.07)        // fields / cells on the glass
            width: pad + picture.width + pad + 460 + pad
            height: pad + contentH + pad
            radius: Theme.radius
            color: Qt.rgba(0, 0, 0, 0.55)
            opacity: launcher.shown
            scale: 0.96 + 0.04 * launcher.shown

            MouseArea { anchors.fill: parent }    // clicks inside don't close

            // ---- picture (9:16) ----
            ClippingRectangle {
                id: picture
                x: box.pad
                y: box.pad
                height: box.contentH
                width: Math.round(height * 9 / 16)
                radius: Theme.radius - box.pad / 2
                color: Theme.panel
                Image {
                    anchors.fill: parent
                    source: Theme.launcherImage !== "" ? "file://" + Theme.launcherImage : ""
                    fillMode: Image.PreserveAspectCrop
                    sourceSize.height: parent.height * 2
                    asynchronous: true
                    smooth: true
                }
            }

            Item {
                id: main
                x: picture.x + picture.width + box.pad
                y: box.pad
                width: box.width - x - box.pad
                height: box.contentH

                // ---- search field ----
                Rectangle {
                    id: inputBox
                    width: parent.width
                    height: 42
                    radius: Theme.radiusSmall
                    color: box.tint

                    StyledText {
                        id: searchIcon
                        x: 14
                        anchors.verticalCenter: parent.verticalCenter
                        text: launcher.symbolMode ? Theme.g(0xf03c9) : launcher.riceMode ? Theme.g(0xf03d8) : Theme.g(0xf0349)   // omega / palette / magnify
                        color: Theme.dim
                        font.pixelSize: 17
                    }

                    TextInput {
                        id: input
                        anchors.left: searchIcon.right
                        anchors.leftMargin: 10
                        anchors.right: modeTag.visible ? modeTag.left : parent.right
                        anchors.rightMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        color: Theme.fg
                        selectionColor: Theme.fg
                        selectedTextColor: Theme.bg
                        font.family: Theme.font
                        font.pixelSize: 15
                        clip: true
                        focus: true
                        text: launcher.query
                        onTextChanged: if (text !== launcher.query) launcher.query = text

                        Connections {
                            target: launcher
                            function onOpenChanged() { if (launcher.open) input.forceActiveFocus(); }
                        }

                        StyledText {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: input.text === ""
                            text: "Search apps   ·   / symbols   ·   rice"
                            color: Theme.dim
                            font.pixelSize: 15
                            font.weight: Font.Normal
                        }

                        Keys.onPressed: event => {
                            const k = event.key;
                            const grid = launcher.symbolMode || launcher.riceMode;
                            const cols = launcher.riceMode ? 2 : 5;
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
                        anchors.rightMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        text: launcher.count + (launcher.riceMode ? " rices" : " symbols")
                        color: Theme.dim
                        font.pixelSize: 11
                    }
                }

                // ---- app list (names only) ----
                ListView {
                    id: appList
                    visible: !launcher.symbolMode && !launcher.riceMode
                    y: inputBox.height + 10
                    width: parent.width
                    height: parent.height - y
                    clip: true
                    model: launcher.appRows
                    currentIndex: launcher.sel
                    onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)
                    boundsBehavior: Flickable.StopAtBounds

                    // the white highlight glides between rows
                    highlightFollowsCurrentItem: true
                    highlightMoveDuration: 120
                    highlight: Rectangle {
                        radius: Theme.radiusSmall
                        color: launcher.appRows[launcher.sel] && launcher.appRows[launcher.sel].action ? box.tint : Theme.fg
                    }

                    delegate: Item {
                        id: appRow
                        required property var modelData
                        required property int index
                        readonly property bool isAction: modelData.action !== null
                        readonly property bool active: launcher.sel === index
                        readonly property bool hasActions: !isAction && (modelData.entry.actions || []).length > 0
                        width: appList.width
                        height: isAction ? 32 : box.rowH

                        StyledText {
                            anchors.left: parent.left
                            anchors.leftMargin: appRow.isAction ? 30 : 14
                            anchors.right: chevron.visible ? chevron.left : parent.right
                            anchors.rightMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            text: appRow.isAction ? appRow.modelData.action.name : appRow.modelData.entry.name
                            color: appRow.active && !appRow.isAction ? Theme.bg
                                 : appRow.isAction && !appRow.active ? Theme.dim : Theme.fg
                            font.pixelSize: appRow.isAction ? 13 : 14
                            font.weight: appRow.isAction ? Font.Normal : Font.DemiBold
                            Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: launcher.sel = appRow.index
                            onClicked: launcher.activate(appRow.index)
                        }

                        // has desktop actions: points right when collapsed, down when open
                        StyledText {
                            id: chevron
                            visible: appRow.hasActions
                            anchors.right: parent.right
                            anchors.rightMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            text: Theme.g(0xf0142)   // chevron-right
                            rotation: launcher.expanded === appRow.modelData.entry.id ? 90 : 0
                            Behavior on rotation { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }
                            color: appRow.active ? Theme.bg : Theme.dim
                            font.pixelSize: 16

                            MouseArea {
                                anchors.fill: parent
                                anchors.margins: -8
                                cursorShape: Qt.PointingHandCursor
                                onClicked: launcher.toggleExpand(appRow.index)
                            }
                        }
                    }
                }

                // ---- symbol grid (5 wide) ----
                GridView {
                    id: symGrid
                    visible: launcher.symbolMode
                    y: inputBox.height + 10
                    width: parent.width
                    height: parent.height - y
                    clip: true
                    cellWidth: width / 5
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
                            color: cellItem.flash ? Theme.green : cellItem.active ? Theme.fg : box.tint
                            Behavior on color { ColorAnimation { duration: Theme.animFast } }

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
                                anchors.bottomMargin: 6
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: parent.width - 10
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                                text: cellItem.modelData.name
                                color: cellItem.active || cellItem.flash ? Theme.bg : Theme.dim
                                opacity: cellItem.active || cellItem.flash ? 0.7 : 1
                                font.pixelSize: 8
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
                    y: inputBox.height + 10
                    width: parent.width
                    height: parent.height - y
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
                            color: riceItem.active ? Theme.fg : box.tint
                            Behavior on color { ColorAnimation { duration: Theme.animFast } }

                            ClippingRectangle {
                                id: shot
                                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 5 }
                                height: Math.round(width * 9 / 16)
                                radius: Theme.radiusSmall - 3
                                color: Theme.panel
                                Image {
                                    anchors.fill: parent
                                    source: riceItem.modelData.preview !== "" ? "file://" + riceItem.modelData.preview : ""
                                    fillMode: Image.PreserveAspectCrop
                                    sourceSize.width: parent.width * 2
                                    asynchronous: true
                                    smooth: true
                                }
                            }
                            StyledText {
                                anchors { left: parent.left; right: dot.left; top: shot.bottom; bottom: parent.bottom; leftMargin: 9; rightMargin: 6 }
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideRight
                                text: riceItem.modelData.name
                                color: riceItem.active ? Theme.bg : Theme.fg
                                font.pixelSize: 12
                            }
                            // the rice in use
                            Rectangle {
                                id: dot
                                visible: riceItem.modelData.current
                                anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.bottom; verticalCenterOffset: -(parent.height - shot.height - 5) / 2 }
                                width: 7
                                height: 7
                                radius: 3.5
                                color: Theme.green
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
                    y: inputBox.height + 40
                    visible: launcher.count === 0
                    text: launcher.symbolMode ? "No symbols" : launcher.riceMode ? "No rices" : "No apps"
                    color: Theme.dim
                    font.pixelSize: 13
                }
            }
        }
    }
}
