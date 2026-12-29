pragma Singleton
import QtQuick
import Quickshell

// Colors, shapes and timings shared by the bar, panels and lock screen. Tweak here.
Singleton {
    // ---- surfaces ----
    readonly property color bg: "#000000"        // icon tiles; text on lime and on light fills
    readonly property color pane: "#101014"      // the bar and every floating panel
    readonly property color hair: "#16ffffff"    // their hairline edge
    readonly property color ink: "#0e0e11"       // notification cards (same as the kitty background)
    readonly property color panel: "#1c1c20"     // rows and boxes inside a panel
    readonly property color control: "#2a2a30"   // buttons, unlit steps
    readonly property color hover: "#3a3a42"
    readonly property color border: "#3d3d46"
    readonly property color step: "#35353d"      // unlit steps of a level

    // ---- text ----
    readonly property color fg: "#e6e6ea"
    readonly property color bone: "#d9d9de"      // levels, pressed buttons, normal urgency
    readonly property color dim: "#9090a0"
    readonly property color faint: "#646470"     // drawings: the launcher's ship

    // ---- roles ----
    readonly property color focus: "#c0fe04"     // lime: "you are here", nothing else (also hyprland's active_border)
    readonly property color focusHot: "#d6ff57"
    readonly property color red: "#f30041"       // critical, power off, low battery
    readonly property color redText: "#ff6d8b"   // red that reads as text on the dark surfaces
    readonly property color blue: "#42a8fc"      // bluetooth, low urgency
    readonly property color green: "#00f084"     // battery full, power saver, scratchpad
    readonly property color cyan: "#35d6e8"      // charging
    readonly property color amber: "#ffb020"     // muted / disconnected, authenticating
    readonly property color yellow: "#ffd400"    // the timer
    readonly property color yellowDim: "#b39500" // ... while paused
    readonly property color special: "#ff7a45"   // special workspace (a softer Traxus orange, from Marathon)
    readonly property color purple: "#c02afc"    // focus mode on
    readonly property color purpleHot: "#d56bff" // ... hovered
    readonly property color nightLight: "#ff8a3c"
    readonly property color awake: "#82f5bb"     // hypridle off, screens stay on (Sekiguchi)

    // ---- shapes ----
    readonly property int gap: 4                 // to the screen edge and between panels (= hyprland gaps_out)
    readonly property int radius: 0              // panels (= hyprland rounding)
    readonly property int radiusSmall: 0         // controls, rows
    readonly property int barWidth: 34
    readonly property int timerHeight: 38        // the floating timer (the volume panel moves below it)
    readonly property int panelX: gap + barWidth + gap   // left edge of the panels beside the bar
    readonly property int itemSize: 34           // height of one bar cell
    readonly property int pillInset: 3           // gap between a bar highlight and the cell edges
    readonly property int iconSize: 18           // icons in the bar
    readonly property int subSize: 11            // values under them
    readonly property int padding: 18            // inside the panels

    // ---- wallpapers ----
    readonly property string wallpaper: "/home/tomas/Pictures/Wallpapers/Marathon/oil/1.png"
    readonly property color wallpaperColor: "#8d6680"
    readonly property string lockWallpaper: "/home/tomas/Pictures/Wallpapers/Marathon/3.jpg"

    // todo layer of the clock popup: markdown checklist ("- [ ] task" / "- [x] task")
    readonly property string todoFile: "/home/tomas/Obsidian-Vault/00-Inbox/Todo.md"

    // ---- type ----
    // falls back to a font that is there, so the shell also runs before installing Archivo
    function pick(names) {
        const have = Qt.fontFamilies();
        for (const n of names) if (have.includes(n)) return n;
        return "monospace";
    }
    readonly property string wide: pick(["Archivo", "RobotoMono Nerd Font"])     // titles, numbers, buttons (WideText)
    // Archivo is a variable font: Qt only draws the weight when it is given as an axis too
    function wideAxes(weight, width) { return { "wdth": width || 118, "wght": weight }; }
    readonly property string font: pick(["JetBrainsMono Nerd Font", "RobotoMono Nerd Font"])
    readonly property int fontSize: 13

    // ---- motion ----
    readonly property int snap: 230              // ms, a panel being assembled (Assemble.qml)
    readonly property int snapOut: 150
    readonly property int decode: 240            // title decode (DecodeText.qml)
    readonly property int hold: 700              // reboot / power off
    readonly property int anim: 160
    readonly property int animFast: 100
    readonly property int animSpatial: 230       // movement / size (Anim.qml)
    readonly property var curveSpatial: [0.2, 0, 0, 1, 1, 1]
    readonly property int animEffects: 120       // fades / colors
    readonly property var curveEffects: [0.34, 0.8, 0.34, 1, 1, 1]

    // "Alder Lake ... Controller Speaker (Stereo)" -> "Speaker"
    function sinkName(n) {
        if (!n) return "";
        let s = n.description || n.nickname || n.name;
        return s.replace(/^.*Controller\s+/, "").replace(/\s*\((Stereo|Mono)\)$/, "");
    }
}
