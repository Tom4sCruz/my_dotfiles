import QtQuick
import Quickshell.Io

// Third layer of the clock popup: the markdown checklist in Theme.todoFile.
//   "- [ ] task" / "- [x] task" lines are tasks (also "* [ ]"); other lines are left alone.
//   Click a task to toggle its box; the file is rewritten with only that box changed.
//   Edits made elsewhere (Obsidian, nvim) show up live.
Item {
    id: todo
    property var tasks: []          // [{ line, done, text }]
    property string content: ""     // our copy of the file (FileView.text() lags behind setText)
    property bool missing: false
    readonly property int remaining: tasks.filter(t => !t.done).length
    readonly property var re: /^(\s*[-*]\s+\[)([ xX])(\]\s+)(.*)$/

    function parse() {
        const out = [];
        content.split("\n").forEach((l, i) => {
            const m = l.match(todo.re);
            if (m) out.push({ line: i, done: m[2] !== " ", text: m[4] });
        });
        tasks = out;
    }

    // update the list right away, then write the file
    function toggle(task) {
        const lines = content.split("\n");
        const m = (lines[task.line] || "").match(re);
        if (!m) return;                               // file changed under us; the watcher will refresh
        lines[task.line] = m[1] + (m[2] !== " " ? " " : "x") + m[3] + m[4];
        content = lines.join("\n");
        parse();
        file.setText(content);
    }

    // wheel from ClockLayers: scroll the list first; false = at the end, switch layers instead
    function scrollBy(px) {
        const max = Math.max(0, list.contentHeight - list.height);
        const target = Math.max(0, Math.min(max, list.contentY + px));
        if (target === list.contentY) return false;
        list.contentY = target;
        return true;
    }

    FileView {
        id: file
        path: Theme.todoFile
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: { todo.missing = false; todo.content = text(); todo.parse(); }
        onLoadFailed: { todo.missing = true; todo.tasks = []; }
    }

    // header
    Item {
        id: header
        width: parent.width
        height: 26
        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: "Todo"
            font.pixelSize: 15
            font.weight: Font.Bold
        }
        StyledText {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: todo.tasks.length === 0 ? "" : todo.remaining === 0 ? "all done" : todo.remaining + " left"
            color: Theme.dim
            font.pixelSize: 12
        }
    }

    ListView {
        id: list
        y: header.height + 10
        width: parent.width
        height: parent.height - y
        clip: true
        interactive: false            // the wheel is handled by ClockLayers (scrollBy)
        spacing: 4
        model: todo.tasks
        Behavior on contentY { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

        delegate: Rectangle {
            id: row
            required property var modelData
            width: ListView.view.width
            height: Math.max(36, label.implicitHeight + 16)
            radius: Theme.radiusSmall
            color: mouse.containsMouse ? Theme.hover : Theme.panel
            Behavior on color { ColorAnimation { duration: Theme.animFast } }

            // round checkbox
            Rectangle {
                id: box
                x: 12
                anchors.verticalCenter: parent.verticalCenter
                width: 16
                height: 16
                radius: 8
                color: row.modelData.done ? Theme.fg : "transparent"
                border.width: row.modelData.done ? 0 : 1.5
                border.color: Theme.dim
                Behavior on color { ColorAnimation { duration: Theme.animFast } }
                StyledText {
                    anchors.centerIn: parent
                    visible: row.modelData.done
                    text: Theme.g(0xf012c)   // check
                    color: Theme.bg
                    font.pixelSize: 12
                }
            }
            StyledText {
                id: label
                x: box.x + box.width + 12
                width: parent.width - x - 12
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData.text
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
                font.pixelSize: 13
                font.weight: Font.Normal
                font.strikeout: row.modelData.done
                color: row.modelData.done ? Theme.dim : Theme.fg
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: todo.toggle(row.modelData)
            }
        }
    }

    // empty / missing file
    StyledText {
        anchors.centerIn: list
        width: list.width - 40
        visible: todo.tasks.length === 0
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        color: Theme.dim
        font.pixelSize: 12
        font.weight: Font.Normal
        text: todo.missing ? "No todo file.\nCreate " + Theme.todoFile + " with \"- [ ] task\" lines."
                            : "No tasks. Add \"- [ ] task\" lines to\n" + Theme.todoFile
    }
}
