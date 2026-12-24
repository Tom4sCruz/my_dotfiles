import QtQuick

// Notification card with motions 1, 2, 7 and 8.
// urgency: "low" | "normal" | "critical". Critical has no countdown.
Assemble {
    id: root
    property string app: ""
    property string icon: "box"
    property string title: ""
    property string message: ""
    property string urgency: "normal"
    property int timeout: 10000
    signal gone()

    Tokens { id: t }
    readonly property bool critical: urgency === "critical"
    readonly property color tier: critical ? t.crit : urgency === "low" ? t.low : t.bone
    property bool flash: false                       // swaps the two colours, twice
    property int remaining: 16

    width: 380
    height: 24 + 4 + text.implicitHeight + 28
    edge: "right"
    open: false
    Component.onCompleted: { open = true; if (critical) blink.start(); }
    onClosed: gone()
    function close() { open = false; }

    Timer {
        interval: root.timeout / 16
        repeat: true
        running: root.open && !root.critical && !hover.hovered
        onTriggered: if (--root.remaining <= 0) root.close()
    }
    SequentialAnimation {
        id: blink
        PauseAnimation { duration: 430 }
        SequentialAnimation {
            loops: 2
            PropertyAction { target: root; property: "flash"; value: true }
            PauseAnimation { duration: 190 }
            PropertyAction { target: root; property: "flash"; value: false }
            PauseAnimation { duration: 190 }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 9
        color: root.flash ? root.tier : t.ink
        Rectangle {
            visible: !root.flash; radius: 9
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Qt.alpha(root.tier, 0.26) }
                GradientStop { position: 0.6; color: "transparent" }
            }
        }
        Rectangle {
            id: head
            width: parent.width; height: 24; topLeftRadius: 9; topRightRadius: 9
            color: root.flash ? t.bg : root.tier
            readonly property color ink: root.flash ? root.tier : t.bg
            Row {
                x: 8; height: parent.height; spacing: 8
                LineIcon { name: root.icon; size: 16; weight: 2.2; color: head.ink; anchors.verticalCenter: parent.verticalCenter }
                Text { text: root.app; color: head.ink; anchors.verticalCenter: parent.verticalCenter
                    font { family: t.wide; variableAxes: t.expanded; weight: Font.Bold; pixelSize: 12 } }
            }
            Pips { anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                count: root.critical ? 4 : root.urgency === "low" ? 1 : 2; color: head.ink }
        }
        Row {                                       // countdown line
            y: 24; spacing: 2; visible: !root.critical
            Repeater {
                model: 16
                Rectangle { required property int index; width: (root.width - 30) / 16; height: 4; color: index < root.remaining ? root.tier : t.control }
            }
        }
        Rectangle {
            x: 12; y: 40; width: 40; height: 40; radius: 8; color: t.bg
            LineIcon { anchors.centerIn: parent; name: root.icon; size: 23; color: root.critical ? "#ff5b80" : root.tier }
        }
        Column {
            id: text
            x: 64; y: 40; width: parent.width - 76; spacing: 4
            DecodeText { value: root.title; width: parent.width; elide: Text.ElideRight; color: root.flash ? t.bg : t.fg }
            Text { text: root.message; width: parent.width; wrapMode: Text.Wrap; color: root.flash ? t.bg : t.bone; font { family: t.mono; pixelSize: 13 } }
        }
        HoverHandler { id: hover }
        TapHandler { onTapped: root.close() }
    }
}
