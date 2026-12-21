import QtQuick

// Content of the clock popup: three layers stacked vertically; scrolling
// (two fingers on the touchpad / mouse wheel) slides to the next/previous one.
//   0 calendar + music   1 controls   2 todo
// All layers share the calendar/music layer's height; the controls and todo
// layers are a bit narrower (the popup eases its width when switching). Dots on
// the left show the current layer (white).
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

    readonly property int dotsW: 22                       // the dots column + its gap to the layers
    implicitWidth: curW + dotsW
    readonly property real maxWidth: layerW + dotsW       // widest it gets (the calendar layer)
    implicitHeight: layerH
    width: implicitWidth
    height: implicitHeight

    function go(i) {
        i = Math.max(0, Math.min(count - 1, i));
        accum = 0;
        if (i === index) return;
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
        x: root.dotsW                    // the dots sit to its left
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

    // page indicator: grey dots on the left, the current one white. Switching works like
    // the workspace indicator (Workspaces.qml): the white dot's leading edge shoots
    // toward the new dot, the trailing edge catches up, so it stretches (and thins a
    // little) on the way and compresses back into a dot there.
    Item {
        id: dots
        readonly property int size: 6
        readonly property int step: size + 6
        function pos(i) { return i * step; }
        anchors.left: parent.left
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

        // marker edges (y of its top and bottom), animated separately
        // (plain values, not bound to the index: a binding would jump them before the dash starts)
        property real mTop: 0
        property real mBot: 0
        property bool ready: false
        Component.onCompleted: { mTop = pos(root.index); mBot = mTop + size; ready = true; }
        Connections {
            target: root
            function onIndexChanged() {
                const t = dots.pos(root.index), b = t + dots.size;
                if (!dots.ready) { dash.stop(); dots.mTop = t; dots.mBot = b; return; }
                const down = t > dots.mTop;
                const cells = Math.max(1, Math.round(Math.abs(t - dots.mTop) / dots.step));
                const lead = 120 + 25 * cells;           // same timing as the workspaces
                const trail = lead + 140;
                topAnim.to = t;  topAnim.duration = down ? trail : lead;
                topAnim.easing.type = down ? Easing.InOutCubic : Easing.OutCubic;
                botAnim.to = b;  botAnim.duration = down ? lead : trail;
                botAnim.easing.type = down ? Easing.OutCubic : Easing.InOutCubic;
                dash.restart();                          // from the current edges: interruptions stay smooth
            }
        }
        ParallelAnimation {
            id: dash
            NumberAnimation { id: topAnim; target: dots; property: "mTop" }
            NumberAnimation { id: botAnim; target: dots; property: "mBot" }
        }

        Rectangle {
            id: marker
            // thin out a little while stretched, like a liquid drop
            readonly property real squeeze: Math.min(2, Math.max(0, (height - dots.size) / dots.step * 1.5))
            y: dots.mTop
            height: Math.max(0, dots.mBot - dots.mTop)
            width: dots.size - squeeze
            x: (dots.size - width) / 2
            radius: width / 2
            color: Theme.fg
        }
    }
}
