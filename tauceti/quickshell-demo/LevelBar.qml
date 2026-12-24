import QtQuick

// Motion 6, level strike. 20 steps of 5 %; only the steps that just lit up move.
Item {
    id: root
    property int value: 50
    property bool muted: false
    signal moved(int v)
    readonly property int lit: Math.round(value / 5)
    implicitWidth: 320
    implicitHeight: 28

    Tokens { id: t }
    Row {
        anchors.fill: parent
        spacing: 3
        Repeater {
            model: 20
            Item {
                id: seg
                required property int index
                readonly property bool on: index < root.lit
                readonly property bool head: index === root.lit - 1
                width: (root.width - 19 * 3) / 20
                height: root.height
                onOnChanged: if (on) strike.restart()
                Rectangle {
                    id: bar
                    anchors.centerIn: parent
                    width: parent.width
                    height: seg.head && !root.muted ? 24 : 14; radius: 3
                    color: !seg.on ? "#35353d" : root.muted ? "transparent" : seg.head ? t.focus : t.bone
                    border.width: seg.on && root.muted ? 1 : 0
                    border.color: t.amber
                    transform: Scale { id: sc; origin.y: bar.height / 2 }
                }
                SequentialAnimation {
                    id: strike
                    PropertyAction { target: sc; property: "yScale"; value: 1.6 }
                    PauseAnimation { duration: 45 }
                    PropertyAction { target: sc; property: "yScale"; value: 1.25 }
                    PauseAnimation { duration: 45 }
                    PropertyAction { target: sc; property: "yScale"; value: 1 }
                }
            }
        }
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        function at(x) { return Math.max(5, Math.min(100, Math.ceil(x / width * 20) * 5)); }
        onPressed: m => root.moved(at(m.x))
        onPositionChanged: m => { if (pressed) root.moved(at(m.x)); }
        onWheel: w => root.moved(Math.max(5, Math.min(100, root.value + (w.angleDelta.y > 0 ? 5 : -5))))
    }
}
