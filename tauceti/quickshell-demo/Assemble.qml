import QtQuick

// Motion 1, block assembly. Shows its content as four slabs that jump out from one
// edge in five hard steps, then as one piece. Closing plays it backwards, faster.
Item {
    id: root
    property bool open: false
    property string edge: "left"             // "left", "right" or "top"
    property int openMs: 230
    property int closeMs: 150
    default property alias content: body.data
    signal closed()

    readonly property var table: [[0, 0, 0, 0], [.3, 0, .12, 0], [.7, .34, .5, .16], [1, .7, 1, .52], [1, 1, 1, .84], [1, 1, 1, 1]]
    property real progress: 0
    readonly property int frame: Math.max(0, Math.min(5, open ? Math.ceil(progress) : Math.floor(progress)))
    readonly property bool whole: frame === 5

    implicitWidth: body.childrenRect.width
    implicitHeight: body.childrenRect.height
    visible: frame > 0

    function sync() {
        run.stop();
        run.to = open ? 5 : 0;
        run.duration = open ? openMs : closeMs;
        run.start();
    }
    onOpenChanged: sync()
    Component.onCompleted: if (open) sync()
    NumberAnimation { id: run; target: root; property: "progress"; onFinished: if (!root.open) root.closed() }

    Item {
        id: body
        anchors.fill: parent
    }
    Repeater {
        model: 4
        ShaderEffectSource {
            required property int index
            readonly property real k: root.table[root.frame][index]
            readonly property bool down: root.edge === "top"
            visible: !root.whole && k > 0
            sourceItem: body
            hideSource: !root.whole
            width: down ? root.width / 4 : Math.round(root.width * k)
            height: down ? Math.round(root.height * k) : root.height / 4
            x: down ? index * width : root.edge === "right" ? root.width - width : 0
            y: down ? 0 : index * height
            sourceRect: Qt.rect(x, y, width, height)
            smooth: false
        }
    }
}
