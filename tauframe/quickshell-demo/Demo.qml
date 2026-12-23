import QtQuick

// Every motion study in one place. Plain QtQuick, no Quickshell types.
Rectangle {
    id: root
    property alias load: code          // shell.qml feeds real CPU samples in here
    property bool fakeLoad: true
    property bool auto: true
    property int level: 50
    implicitWidth: 1180
    implicitHeight: 720
    color: "#1b2fd0"
    clip: true
    Tokens { id: t }

    focus: true
    Keys.onPressed: e => {
        if (e.isAutoRepeat) return;
        if (e.key === Qt.Key_N) bNote.clicked();
        else if (e.key === Qt.Key_V) bVol.clicked();
        else if (e.key === Qt.Key_D) bDock.clicked();
        else if (e.key === Qt.Key_P) bOff.startHold();
    }
    Keys.onReleased: e => { if (e.key === Qt.Key_P && !e.isAutoRepeat) bOff.stopHold(); }

    readonly property var notes: [
        { app: "Syncthing", icon: "sync", title: "Vault is in sync", message: "14 files updated from the phone.", urgency: "low" },
        { app: "Thunderbird", icon: "mail", title: "Lab 4 grades are out", message: "Course mail, 2 attachments.", urgency: "normal" },
        { app: "Battery", icon: "bat", title: "7% left, about 11 minutes", message: "Stays here until you click it.", urgency: "critical" }]
    property int nextNote: 0
    function notify(i) { if (stack.count >= 4) stack.remove(0); stack.append(notes[i]); }
    function volume(v) { level = v; osd.open = true; osdHide.restart(); }

    Image { anchors.fill: parent; source: "coast-anime.jpg"; fillMode: Image.PreserveAspectCrop; asynchronous: true }

    // status bar: 34 px wide, 10 px off the edge
    FloatPanel {
        id: bar
        x: t.gap; y: t.gap; width: 34; height: parent.height - 2 * t.gap
        Rectangle {
            x: 4; y: 4; width: 26; height: 26; radius: 7; color: logoHover.hovered ? "#ffffff" : t.focus
            LineIcon { anchors.centerIn: parent; name: "tau"; size: 19; color: t.bg }
            HoverHandler { id: logoHover; cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: { root.auto = false; dock.open = !dock.open; } }
        }
        WorkspaceStrip { id: ws; y: 40; onPicked: i => { root.auto = false; current = i; } }
        LoadLines { id: code; x: 8; y: 226; Component.onCompleted: { for (let i = 0; i < bars; i++) push(0.15 + Math.random() * 0.4); } }
        Text {
            y: 400; width: parent.width; horizontalAlignment: Text.AlignHCenter; color: t.fg
            text: Qt.formatTime(clock.now, "HH\nmm")
            font { family: t.wide; variableAxes: t.expanded; weight: Font.Bold; pixelSize: 14 }
            Timer { id: clock; property var now: new Date(); interval: 5000; repeat: true; running: true; onTriggered: now = new Date() }
        }
        Column {
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 14 }
            spacing: 18
            Repeater { model: ["bt", "vol", "wifi", "bat"]; LineIcon { required property string modelData; name: modelData; size: 18; color: t.fg } }
        }
    }
    Timer { interval: 2000; repeat: true; running: root.fakeLoad; onTriggered: code.push(Math.random() * (Math.random() > 0.85 ? 1 : 0.55)) }

    // controls, floating beside the bar
    Assemble {
        id: dock
        x: bar.x + bar.width + t.gap; y: 150
        width: 372; height: 152
        openMs: t.snap; closeMs: t.snapOut
        onOpenChanged: if (open) dockTitle.play()
        FloatPanel { anchors.fill: parent }
        Column {
            x: 18; y: 18; spacing: 14
            DecodeText { id: dockTitle; value: "Controls"; font.pixelSize: 17 }
            Row { spacing: 14
                LineIcon { name: "vol"; color: t.fg; anchors.verticalCenter: parent.verticalCenter }
                LevelBar { width: 300; value: root.level; onMoved: v => { root.auto = false; root.level = v; } } }
            Row { spacing: 14
                LineIcon { name: "sun"; color: t.fg; anchors.verticalCenter: parent.verticalCenter }
                LevelBar { id: bright; width: 300; value: 70; onMoved: v => { root.auto = false; bright.value = v; } } }
        }
    }

    // on-screen display, floating at the top
    Assemble {
        id: osd
        edge: "top"
        anchors.horizontalCenter: parent.horizontalCenter; y: t.gap
        width: 398; height: 48
        openMs: 150; closeMs: 110
        FloatPanel { anchors.fill: parent }
        Row {
            anchors.centerIn: parent; spacing: 14
            LineIcon { name: "vol"; size: 22; color: t.fg; anchors.verticalCenter: parent.verticalCenter }
            LevelBar { width: 270; value: root.level; enabled: false; anchors.verticalCenter: parent.verticalCenter }
            Text { width: 34; text: root.level; color: t.fg; anchors.verticalCenter: parent.verticalCenter
                font { family: t.wide; variableAxes: t.expanded; weight: Font.Bold; pixelSize: 16 } }
        }
    }
    Timer { id: osdHide; interval: 1500; onTriggered: osd.open = false }

    // notifications, bottom right
    ListModel { id: stack }
    Column {
        anchors { right: parent.right; bottom: parent.bottom; margins: t.gap }
        spacing: 8
        move: Transition { NumberAnimation { property: "y"; duration: 120; easing.type: Easing.OutCubic } }
        Repeater {
            model: stack
            NoteCard {
                required property var model
                app: model.app; icon: model.icon; title: model.title; message: model.message; urgency: model.urgency
                onGone: stack.remove(model.index)
            }
        }
    }

    // demo controls
    FloatPanel { x: 54; y: 456; width: panel.width + 44; height: panel.height + 44 }
    Column {
        id: panel
        x: 76; y: 478; spacing: 22
        DecodeText { value: "Tauframe motion demo"; font.pixelSize: 26 }
        Row {
            spacing: 22
            BlockButton { id: bNote; text: "Notify"; key: "N"; kind: "primary"; onClicked: { root.auto = false; root.notify(root.nextNote); root.nextNote = (root.nextNote + 1) % 3; } }
            BlockButton { id: bVol; text: "Volume"; key: "V"; onClicked: { root.auto = false; root.volume(root.level >= 95 ? 30 : root.level + 5); } }
            BlockButton { id: bDock; text: "Dock"; key: "D"; kind: "quiet"; onClicked: { root.auto = false; dock.open = !dock.open; } }
        }
        Row {
            spacing: 22
            BlockButton { id: bOff; text: "Power off"; key: "P"; kind: "hold"; icon: "power"; onClicked: held.text = "Confirmed. Nothing was shut down." }
            Text { id: held; text: "Hold for 0.7 s. It is only a demo."; color: "#ffffff"; font { family: t.mono; pixelSize: 13 } anchors.verticalCenter: parent.verticalCenter }
        }
    }

    // autoplay until something is clicked
    Timer {
        property int step: 0
        interval: 1300; repeat: true; running: root.auto
        onTriggered: {
            const s = step++ % 10;
            if (s === 0) dock.open = true;
            else if (s === 2) root.volume(65);
            else if (s === 3) root.volume(80);
            else if (s === 4) { dock.open = false; root.notify(0); }
            else if (s === 5) ws.current = 2;
            else if (s === 6) root.notify(1);
            else if (s === 7) ws.current = 4;
            else if (s === 8) root.notify(2);
            else if (s === 9) { ws.current = 0; root.level = 50; }
        }
    }
}
