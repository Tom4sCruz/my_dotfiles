import QtQuick

// Motion 9, load lines. One line per sample, thickness = load (0..1), newest at the bottom.
Item {
    id: root
    property var samples: []
    property int bars: 26
    implicitWidth: 18
    implicitHeight: 130
    clip: true
    Tokens { id: t }
    function push(load) { samples = samples.concat([Math.max(0, Math.min(1, load))]).slice(-bars); }
    Column {
        anchors.bottom: parent.bottom
        spacing: 2
        Repeater {
            model: root.samples
            Rectangle {
                required property var modelData
                width: root.width
                height: 1 + Math.round(modelData * 6); radius: 1.5
                color: modelData > 0.8 ? t.amber : t.bone
            }
        }
    }
}
