import QtQuick

// Motion 3, workspace dash. Your two-edge indicator in lime, plus the cell you
// left burning out in three steps. `windows` holds the count per workspace.
Item {
    id: root
    property var windows: [1, 3, 1, 0, 0]
    property int current: 0
    property int cell: 34
    signal picked(int index)
    implicitWidth: 34
    implicitHeight: windows.length * cell

    Tokens { id: t }
    property real edgeTop: 3
    property real edgeBot: cell - 3
    property int last: 0

    onCurrentChanged: {
        const a = current * cell + 3, b = (current + 1) * cell - 3, down = current > last;
        ghost.y = last * cell + 3;
        burn.restart();
        topA.to = a; botA.to = b;
        topA.duration = down ? 240 : 110;
        botA.duration = down ? 110 : 240;
        dash.restart();
        last = current;
    }
    ParallelAnimation {
        id: dash
        NumberAnimation { id: topA; target: root; property: "edgeTop"; easing.type: Easing.OutCubic }
        NumberAnimation { id: botA; target: root; property: "edgeBot"; easing.type: Easing.OutCubic }
    }

    Item {
        id: ghost
        property int stage: 0                    // 3 full, 2, 1, 0 gone
        x: 4; width: parent.width - 8; height: root.cell - 6
        visible: stage > 0
        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: parent.height * ghost.stage / 3; radius: 7; color: t.focus; opacity: ghost.stage * 0.2 }
        SequentialAnimation {
            id: burn
            PropertyAction { target: ghost; property: "stage"; value: 3 }
            PauseAnimation { duration: 90 }
            PropertyAction { target: ghost; property: "stage"; value: 2 }
            PauseAnimation { duration: 90 }
            PropertyAction { target: ghost; property: "stage"; value: 1 }
            PauseAnimation { duration: 90 }
            PropertyAction { target: ghost; property: "stage"; value: 0 }
        }
    }
    Rectangle { x: 4; width: parent.width - 8; y: root.edgeTop; height: Math.max(0, root.edgeBot - root.edgeTop); radius: 7; color: t.focus }

    Repeater {
        model: root.windows
        Item {
            id: c
            required property int index
            required property var modelData
            readonly property bool here: index === root.current
            y: index * root.cell
            width: root.width; height: root.cell
            readonly property bool used: modelData > 0
            Rectangle { anchors.centerIn: parent; width: 4; height: 4; radius: 2; color: "#a0a0ac"; visible: !c.used && !c.here }
            Column {
                anchors.centerIn: parent
                spacing: 3
                visible: c.used || c.here
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: c.index + 1
                    color: c.here ? t.bg : h.hovered ? t.focus : t.fg
                    font { family: t.wide; variableAxes: t.expanded; weight: Font.Bold; pixelSize: 12 }
                }
                Row {                                   // one dot per window, up to four
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 2; visible: c.used
                    Repeater { model: Math.min(4, c.modelData); Rectangle { width: 3; height: 3; radius: 1.5; color: c.here ? t.bg : t.fg } }
                }
            }
            HoverHandler { id: h; cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: root.picked(c.index) }
        }
    }
}
