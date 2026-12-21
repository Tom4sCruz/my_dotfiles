pragma Singleton
import QtQuick
import Quickshell

// Colors / sizes shared by the bar, overlays and lock screen. Tweak here.
Singleton {
    readonly property color bg: "#000000"        // same as the frame / sidebar
    readonly property color bgAlt: "#1c1c1c"     // inner boxes (calendar grid, album art)
    readonly property color hover: "#2a2a2a"
    readonly property color fg: "#f2f2f2"
    readonly property color dim: "#6b6b6b"
    readonly property color green: "#1dd79d"      // hyprland active_border; lock screen + battery full
    readonly property color greenLight: "#6ce5bf" // kitty color10; special workspace "S" in the sidebar
    readonly property color amber: "#ffbf00"     // lock screen: authenticating
    readonly property color yellow: "#e0a93b"    // toast yellow: power saver on
    readonly property color nightLight: "#c0631a" // warm orange: night light on
    readonly property color nightLightDim: "#5a3622" // muted orange: night light off (slider keeps its level)
    readonly property color purple: "#8e5bd6"    // focus mode on
    readonly property color buttonBg: "#1c1c1c"  // filled buttons (play/pause); same as bgAlt for now
    readonly property color border: "#3a3a3a"
    readonly property color panel: "#262626"     // sections inside the system overlay

    // frame: sidebar on the left + thin border around the rest of the screen
    readonly property int barWidth: 34
    readonly property int frameBorder: 6
    readonly property int frameRadius: 16        // inner (concave) corners
    readonly property int itemSize: 36           // height of one sidebar cell
    readonly property int iconSize: 18           // glyphs in the sidebar
    readonly property int subSize: 11            // values under the icons ("100%" must fit in barWidth)

    // background: image if set, otherwise flat color
    readonly property string wallpaper: "/home/tomas/Pictures/Wallpapers/Lockscreen/oil/31.png"
    readonly property color wallpaperColor: "#8a8a8a"
    readonly property string launcherImage: wallpaper   // 9:16 picture beside the app launcher (center-cropped)
    readonly property string lockWallpaper: "/home/tomas/Pictures/Wallpapers/Lockscreen/scifi/36.png"   // lock screen background

    // todo layer of the clock popup: markdown checklist ("- [ ] task" / "- [x] task")
    readonly property string todoFile: "/home/tomas/Obsidian-Vault/00-Inbox/Todo.md"

    // bar colors (from the old waybar style.css)
    readonly property color barHover: "#5c5c5c"
    readonly property color blue: "#0866ee"      // bluetooth
    readonly property color cyan: "#07dcc7"      // charging
    readonly property color red: "#d91e58"       // low battery
    readonly property color orange: "#f75806"    // muted / disconnected

    // dark tones of blue / red (~45% of the full color): notification cards at rest
    readonly property color blueDark: "#042e6b"
    readonly property color redDark: "#620e28"

    // Nerd Font glyphs above U+FFFF can't be written as \uXXXX
    function g(cp) { return String.fromCodePoint(cp); }

    // "Alder Lake ... Controller Speaker (Stereo)" -> "Speaker"
    function sinkName(n) {
        if (!n) return "";
        let s = n.description || n.nickname || n.name;
        return s.replace(/^.*Controller\s+/, "").replace(/\s*\((Stereo|Mono)\)$/, "");
    }

    readonly property string font: "RobotoMono Nerd Font"
    readonly property int fontSize: 14

    readonly property int padding: 14
    readonly property int gap: 6                  // space between bar item and tooltip
    readonly property int radius: 14              // popup corners + the concave joints where they meet the bar
    readonly property int radiusSmall: 8          // boxes / rows / tooltips inside popups, sidebar highlights
    readonly property int pillInset: 3            // gap between a sidebar highlight and the bar edges
    readonly property int anim: 180               // ms, opening / hover-in
    readonly property int animFast: 140           // ms, closing / hover-out
    // panels pushing out of the frame (caelestia "expressive" tokens, see Anim.qml)
    readonly property int animSpatial: 500        // ms, movement / size (overshoots a little, then settles)
    readonly property var curveSpatial: [0.38, 1.21, 0.22, 1, 1, 1]
    readonly property int animEffects: 200        // ms, fades / colors
    readonly property var curveEffects: [0.34, 0.8, 0.34, 1, 1, 1]
    readonly property int animBounce: 550         // ms, timer pill coming out (OutBack)
    readonly property real bounceOvershoot: 1.4   // OutBack overshoot: higher = bouncier (1.7 is the usual)
}
