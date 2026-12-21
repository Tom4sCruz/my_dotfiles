import QtQuick

// Content of the clock popup: three layers stacked vertically; scrolling
// (two fingers on the touchpad / mouse wheel) slides to the next/previous one.
//   0 calendar + music   1 controls   2 todo
// All layers share the calendar/music layer's height; the controls and todo
// layers are a bit narrower (the popup eases its width when switching). Dots on
// the right show the current layer (white).
Item {
    id: root
    property int index: 0
    readonly property int count: 3
    readonly property real layerW: cal.implicitWidth
    readonly property real layerH: cal.implicitHeight
    readonly property real narrowW: layerW - 50          // controls + todo layers
    // shown width: eased here (the popup follows it; its own resize easing is off)
    property real curW: index === 0 ? layerW : narrowW
    Behavior on curW { Anim {} }

    implicitWidth: curW + 22
    readonly property real maxWidth: layerW + 22          // widest it gets (the calendar layer)
    implicitHeight: layerH
    width: implicitWidth
    height: implicitHeight

    property int dir: 1                  // +1 moving down the layers, -1 up (page dots animation)

    function go(i) {
        i = Math.max(0, Math.min(count - 1, i));
        accum = 0;
        if (i === index) return;
        dir = i > index ? 1 : -1;
        index = i;
        lock.restart();
    }

    // touchpad scrolling arrives in many small steps: add them up, switch at
    // +-100, then ignore the rest of the gesture (inertia) for a moment
    property real accum: 0
    Timer { id: lock; interval: 450 }
    Timer { id: idle; interval: 200; onTriggered: root.accum = 0 }

    Item {
        id: viewport
        width: root.curW
        height: root.layerH
        clip: true

        Column {
            y: -root.index * root.layerH
            Behavior on y { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

            Item {
                width: root.layerW
                height: root.layerH
                CalendarMedia { id: cal }
            }
            Item {
                width: root.narrowW
                height: root.layerH
                ControlsLayer { anchors.fill: parent }
            }
            Item {
                width: root.narrowW
                height: root.layerH
                TodoLayer { id: todo; anchors.fill: parent }
            }
        }

        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: event => {
                if (lock.running) return;
                const dy = event.angleDelta.y;          // > 0: fingers down / wheel up
                if (root.index === 2 && todo.scrollBy(-dy / 2)) { root.accum = 0; return; }
                root.accum += dy;
                idle.restart();
                if (root.accum <= -100) root.go(root.index + 1);
                else if (root.accum >= 100) root.go(root.index - 1);
            }
        }
    }

    // page indicator: grey dots, the current one white. When switching, the
    // white dot stretches into a line toward the new dot (leading edge first)
    // and then shrinks back to a dot there.
    Item {
        id: dots
        readonly property int size: 6
        readonly property int step: size + 6
        function pos(i) { return i * step; }
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: size
        height: pos(root.count - 1) + size

        Repeater {
            model: root.count
            Rectangle {
                required property int index
                y: dots.pos(index)
                width: dots.size
                height: dots.size
                radius: dots.size / 2
                color: Theme.dim
                opacity: 0.5
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.go(parent.index)
                }
            }
        }

        // the white marker: its top and bottom edges move at different speeds
        Rectangle {
            id: marker
            property real y0: dots.pos(root.index)                 // top edge
            property real y1: dots.pos(root.index) + dots.size     // bottom edge
            Behavior on y0 {
                NumberAnimation { duration: root.dir > 0 ? 320 : 140; easing.type: Easing.OutCubic }
            }
            Behavior on y1 {
                NumberAnimation { duration: root.dir > 0 ? 140 : 320; easing.type: Easing.OutCubic }
            }
            y: y0
            width: dots.size
            height: y1 - y0
            radius: dots.size / 2
            color: Theme.fg
        }
    }
}
