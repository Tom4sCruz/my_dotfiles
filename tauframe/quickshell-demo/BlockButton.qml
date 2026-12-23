import QtQuick

// Motions 4 and 5. Hover: brackets snap in. Press: inverts and drops 1 px.
// kind: "normal" | "primary" | "quiet" | "hold" (fills in ten blocks, then fires)
Item {
    id: root
    property string text: ""
    property string key: ""
    property string icon: ""
    property string kind: "normal"
    signal clicked()
    function startHold() { fill.restart(); }
    function stopHold() { fill.stop(); held = 0; }

    Tokens { id: t }
    readonly property bool hot: mouse.containsMouse
    readonly property bool down: mouse.pressed && kind !== "hold"
    property real held: 0                               // 0..1 while a hold button is down
    readonly property int blocks: Math.floor(held * 10)
    readonly property color ink: down || kind === "primary" ? t.bg : kind === "hold" ? (blocks > 4 ? "#ffffff" : "#ff6d8b") : t.fg

    implicitWidth: row.implicitWidth + 32
    implicitHeight: 38

    Rectangle {
        id: face
        anchors.fill: parent
        anchors.topMargin: root.down ? 1 : 0
        anchors.bottomMargin: root.down ? -1 : 0
        radius: 8
        color: root.down ? t.bone : root.kind === "primary" ? (root.hot ? "#d6ff57" : t.focus)
             : root.kind === "quiet" ? "transparent" : root.hot ? t.controlHover : t.control
        border.width: root.kind === "quiet" && !root.down ? 1 : 0
        border.color: root.hot ? t.bone : t.line

        Rectangle {
            visible: root.blocks > 0
            width: parent.width * root.blocks / 10
            height: parent.height
            radius: 8
            color: t.crit
        }
        Row {
            id: row
            anchors.centerIn: parent
            spacing: 10
            LineIcon { visible: root.icon !== ""; name: root.icon || "box"; color: root.ink; anchors.verticalCenter: parent.verticalCenter }
            Text {
                text: root.text; color: root.ink
                font { family: t.wide; variableAxes: t.expanded; weight: Font.Bold; pixelSize: 13 }
                anchors.verticalCenter: parent.verticalCenter
            }
            Rectangle {
                visible: root.key !== ""
                width: Math.max(18, k.implicitWidth + 8); height: 18; radius: 4
                color: "transparent"; border.width: 1; border.color: root.ink
                anchors.verticalCenter: parent.verticalCenter
                Text { id: k; anchors.centerIn: parent; text: root.key; color: root.ink; font { family: t.mono; pixelSize: 11 } }
            }
        }
    }

    // corner brackets: 9 px out at rest, 5 px out when they land
    Item {
        id: br
        property real out: root.hot ? 5 : 9
        Behavior on out { NumberAnimation { duration: t.bracket; easing.type: Easing.OutCubic } }
        anchors.fill: parent
        anchors.margins: -out
        visible: root.hot
        readonly property color ink: root.kind === "primary" ? t.bone : root.kind === "hold" ? t.crit : t.focus
        Repeater {
            model: 4
            Item {                                  // each corner shows one bend of a rounded outline
                required property int index
                width: 12; height: 12; clip: true
                x: index % 2 ? br.width - 12 : 0
                y: index > 1 ? br.height - 12 : 0
                Rectangle { x: -parent.x; y: -parent.y; width: br.width; height: br.height; radius: 12; color: "transparent"; border { width: 2; color: br.ink } }
            }
        }
    }

    NumberAnimation {
        id: fill
        target: root; property: "held"; from: 0; to: 1; duration: t.hold
        onFinished: { root.clicked(); root.held = 0; }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPressed: if (root.kind === "hold") root.startHold()
        onReleased: if (root.kind === "hold") root.stopHold()
        onExited: if (root.kind === "hold") root.stopHold()
        onClicked: if (root.kind !== "hold") root.clicked()
    }
}
