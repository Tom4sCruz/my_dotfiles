import QtQuick

// Tiny on/off switch: the knob sits left (off) or right (on). Outline, gap and knob are the
// same whole pixels in both states; `ink` is the only other thing that changes.
Rectangle {
    id: sw
    property bool on: false
    property color ink: Theme.fg
    width: 26
    height: 14
    color: "transparent"
    border.width: 2
    border.color: ink
    Rectangle {
        x: sw.on ? sw.width - width - 4 : 4
        y: 4
        width: 6; height: 6
        color: sw.ink
    }
}
