import QtQuick

// A level in 20 steps of 5 %. The last lit step (the head) is lime and taller; only the
// steps that just lit up move. Muted: keeps the level but hollows it out in amber.
// Click or drag to set it (`moved`, 0..100); the wheel is left alone, because it
// switches layers in the clock popup.
Item {
    id: root
    property int value: 50
    property bool muted: false
    property bool interactive: true
    property color fill: Theme.bone
    property color headFill: Theme.focus
    property int thick: 14
    property int headThick: 24
    property int gap: 3                   // between two steps
    readonly property alias pressed: mouse.pressed
    signal moved(int v)
    readonly property int lit: Math.max(0, Math.min(20, Math.round(value / 5)))
    implicitWidth: 320
    implicitHeight: 28
    opacity: enabled ? 1 : 0.4

    Row {
        anchors.fill: parent
        spacing: root.gap
        Repeater {
            model: 20
            Item {
                id: seg
                required property int index
                readonly property bool on: index < root.lit
                readonly property bool head: index === root.lit - 1
                width: (root.width - 19 * root.gap) / 20
                height: root.height
                onOnChanged: if (on) strike.restart()
                Rectangle {
                    id: bar
                    anchors.centerIn: parent
                    width: parent.width
                    height: seg.head && !root.muted ? root.headThick : root.thick
                    color: !seg.on ? Theme.step : root.muted ? "transparent" : seg.head ? root.headFill : root.fill
                    border.width: seg.on && root.muted ? 1 : 0
                    border.color: Theme.amber
                    transform: Scale { id: sc; origin.y: bar.height / 2 }
                }
                SequentialAnimation {
                    id: strike
                    PropertyAction { target: sc; property: "yScale"; value: 1.5 }
                    PauseAnimation { duration: 45 }
                    PropertyAction { target: sc; property: "yScale"; value: 1.2 }
                    PauseAnimation { duration: 45 }
                    PropertyAction { target: sc; property: "yScale"; value: 1 }
                }
            }
        }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.interactive
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        function at(x) { return x < 4 ? 0 : Math.max(5, Math.min(100, Math.ceil(x / width * 20) * 5)); }
        onPressed: m => root.moved(at(m.x))
        onPositionChanged: m => { if (pressed) root.moved(at(m.x)); }
    }
}
