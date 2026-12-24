import QtQuick

// CPU load of the last minute: one line per sample, thickness = load, newest at the bottom.
Item {
    id: root
    implicitWidth: 18
    implicitHeight: 130
    clip: true
    Column {
        anchors.bottom: parent.bottom
        spacing: 2
        Repeater {
            model: CpuLoad.samples
            Rectangle {
                required property var modelData
                width: root.width
                height: 1 + Math.round(modelData * 6)
                color: modelData > 0.8 ? Theme.amber : Theme.bone
            }
        }
    }
}
