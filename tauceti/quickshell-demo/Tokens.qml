import QtQuick

// Colours, shapes and timings. To port, move these into your Theme.qml singleton.
QtObject {
    readonly property color bg: "#000000"        // text on lime, icon tiles
    readonly property color pane: "#101014"      // bar and floating panels
    readonly property color hair: "#16ffffff"    // their hairline edge
    readonly property color ink: "#0e0e11"       // windows, cards
    readonly property color panel: "#1c1c20"     // rows
    readonly property color control: "#2a2a30"   // buttons, unlit steps
    readonly property color controlHover: "#3a3a42"
    readonly property color line: "#3d3d46"
    readonly property color dim: "#9090a0"
    readonly property color bone: "#d9d9de"      // levels, pressed, normal urgency
    readonly property color fg: "#e6e6ea"
    readonly property color focus: "#c0fe04"     // lime: "you are here", nothing else
    readonly property color crit: "#f30041"
    readonly property color low: "#42a8fc"
    readonly property color done: "#00f084"
    readonly property color amber: "#ffb020"

    readonly property int gap: 10                // to the screen edge and between panels
    readonly property int radius: 10             // panels; controls use 8
    readonly property int snap: 230              // ms, block assembly
    readonly property int snapOut: 150
    readonly property int decode: 240
    readonly property int bracket: 120
    readonly property int hold: 700

    // falls back to the font you already have, so the demo runs before installing anything
    function pick(names) {
        const have = Qt.fontFamilies();
        for (const n of names) if (have.includes(n)) return n;
        return "monospace";
    }
    readonly property string wide: pick(["Archivo", "RobotoMono Nerd Font"])
    readonly property var expanded: ({ "wdth": 125 })   // Archivo is variable; other fonts ignore this (Qt 6.7+)
    readonly property string mono: pick(["JetBrainsMono Nerd Font", "JetBrains Mono", "RobotoMono Nerd Font"])
}
