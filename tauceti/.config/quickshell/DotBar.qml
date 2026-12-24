import QtQuick

// Small read-only level: 20 thin steps, lime head (cpu / ram boxes).
Row {
    id: bar
    property real pct: 0
    property int stepW: 2
    readonly property int lit: Math.round(Math.max(0, Math.min(100, pct)) / 5)
    height: 14
    spacing: stepW > 2 ? 2 : 1
    Repeater {
        model: 20
        Rectangle {
            required property int index
            readonly property bool head: index === bar.lit - 1
            anchors.verticalCenter: parent.verticalCenter
            width: bar.stepW
            height: head ? 14 : 8
            color: head ? Theme.focus : index < bar.lit ? Theme.bone : Theme.step
        }
    }
}
