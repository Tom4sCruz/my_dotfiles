import QtQuick

// Motion 2, decode. Titles only: resolves left to right, at most five scrambled
// characters at a time. Runs on first show, when `value` changes, or on play().
Text {
    id: root
    property string value: ""
    property real k: 1
    readonly property string glyphs: "▚▞▌▐█▀▄/\\+×=<>#01"
    Tokens { id: t }

    color: t.fg
    font.family: t.wide
    font.variableAxes: t.expanded
    font.weight: Font.Bold
    font.pixelSize: 15

    text: {
        if (k >= 1) return value;
        const n = Math.floor(k * value.length);
        let s = value.slice(0, n);
        for (const c of value.slice(n, n + 5)) s += c === " " ? " " : glyphs[Math.floor(Math.random() * glyphs.length)];
        return s;
    }
    function play() { run.restart(); }
    onValueChanged: play()
    Component.onCompleted: play()
    NumberAnimation { id: run; target: root; property: "k"; from: 0; to: 1; duration: t.decode }
}
