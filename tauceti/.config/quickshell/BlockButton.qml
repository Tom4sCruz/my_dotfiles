import QtQuick

// Button with an icon and/or a label. Hover: thin corner brackets. Press: inverts and drops 1 px.
// kind: "normal" | "quiet" (outline only) | "hold" (fills in ten blocks, then fires)
Item {
    id: root
    property string text: ""
    property string icon: ""
    property int iconSize: 18
    property string kind: "normal"
    signal clicked()

    readonly property bool hot: mouse.containsMouse && enabled
    readonly property bool down: mouse.pressed && kind !== "hold"
    property real held: 0                               // 0..1 while a hold button is down
    readonly property int blocks: Math.floor(held * 10)
    readonly property color ink: down ? Theme.bg : kind === "hold" ? (blocks > 4 ? "#ffffff" : Theme.redText) : Theme.fg

    implicitWidth: row.implicitWidth + (text !== "" ? 32 : 24)
    implicitHeight: 34
    opacity: enabled ? 1 : 0.35

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: root.down ? 1 : 0
        anchors.bottomMargin: root.down ? -1 : 0
        radius: Theme.radiusSmall
        color: root.down ? Theme.bone : root.kind === "quiet" ? "transparent" : root.hot ? Theme.hover : Theme.control
        border.width: root.kind === "quiet" && !root.down ? 1 : 0
        border.color: root.hot ? Theme.bone : Theme.border

        Rectangle {
            visible: root.blocks > 0
            width: parent.width * root.blocks / 10
            height: parent.height
            radius: Theme.radiusSmall
            color: Theme.red
        }
        Row {
            id: row
            anchors.centerIn: parent
            spacing: 10
            LineIcon {
                visible: root.icon !== ""
                name: root.icon || "box"
                size: root.iconSize
                color: root.ink
                anchors.verticalCenter: parent.verticalCenter
            }
            WideText {
                visible: root.text !== ""
                text: root.text
                color: root.ink
                font.pixelSize: 12
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }
    Brackets { shown: root.hot; ink: root.kind === "hold" ? Theme.redText : Theme.focus }

    NumberAnimation {
        id: fill
        target: root; property: "held"; from: 0; to: 1; duration: Theme.hold
        onFinished: { root.held = 0; root.clicked(); }
    }
    function release() { fill.stop(); held = 0; }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPressed: if (root.kind === "hold") fill.restart()
        onReleased: if (root.kind === "hold") root.release()
        onCanceled: root.release()
        onExited: if (root.kind === "hold") root.release()
        onClicked: if (root.kind !== "hold") root.clicked()
    }
}
