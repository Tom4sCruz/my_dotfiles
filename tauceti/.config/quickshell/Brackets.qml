import QtQuick

// Thin corner brackets on the edge of a hovered control. Place it inside the control:
// it fills its parent and never draws outside of it, so nothing can clip it.
Item {
    id: br
    property bool shown: false
    property color ink: Theme.focus
    property int arm: 7
    anchors.fill: parent
    visible: shown
    Repeater {
        model: 4
        Item {
            id: corner
            required property int index
            readonly property bool atRight: index % 2 === 1
            readonly property bool atBottom: index > 1
            width: br.arm; height: br.arm
            x: atRight ? br.width - width : 0
            y: atBottom ? br.height - height : 0
            Rectangle { width: parent.width; height: 1; y: corner.atBottom ? parent.height - 1 : 0; color: br.ink }
            Rectangle { width: 1; height: parent.height; x: corner.atRight ? parent.width - 1 : 0; color: br.ink }
        }
    }
}
