import QtQuick

// One notification card, assembled from the right.
//   header strip: app, 2x2 pips and color for the urgency
//   thin line under it: the time left, in 16 blocks; hovering starts the countdown over
//   critical: no countdown, flashes twice, then stays until clicked
Assemble {
    id: root
    property string app: ""
    property string icon: "box"                      // name in icons.js
    property string image: ""                        // picture from the notification, instead of the icon
    property string title: ""
    property string message: ""
    property string urgency: "normal"                // "low" | "normal" | "critical"
    property int timeout: 10000
    signal expired()
    signal clicked()

    readonly property bool critical: urgency === "critical"
    readonly property color tier: critical ? Theme.red : urgency === "low" ? Theme.blue : Theme.bone
    property bool flash: false                       // swaps the two colors, twice
    property int remaining: 16

    width: 380
    height: Math.max(92, 40 + texts.implicitHeight + 14)
    edge: "right"
    Component.onCompleted: { open = true; if (critical) blink.start(); }

    Timer {
        interval: Math.max(16, root.timeout / 16)
        repeat: true
        running: root.open && !root.critical && !hover.hovered
        onTriggered: if (--root.remaining <= 0) { stop(); root.expired(); }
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
        radius: Theme.radius
        color: root.flash ? root.tier : Theme.ink
        Rectangle {
            visible: !root.flash
            radius: Theme.radius
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Qt.alpha(root.tier, 0.26) }
                GradientStop { position: 0.6; color: "transparent" }
            }
        }
        Rectangle {
            id: head
            width: parent.width; height: 24
            topLeftRadius: Theme.radius; topRightRadius: Theme.radius
            color: root.flash ? Theme.bg : root.tier
            readonly property color ink: root.flash ? root.tier : Theme.bg
            Row {
                x: 8; height: parent.height; spacing: 8
                LineIcon { name: root.icon; size: 16; weight: 2.2; color: head.ink; anchors.verticalCenter: parent.verticalCenter }
                WideText {
                    text: root.app
                    color: head.ink
                    width: Math.min(implicitWidth, 300)
                    elide: Text.ElideRight
                    font.pixelSize: 12
                    weight: 800
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
            Pips {
                anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                count: root.critical ? 4 : root.urgency === "low" ? 1 : 2
                color: head.ink
            }
        }
        Row {                                       // time left
            y: 24
            spacing: 2
            visible: !root.critical
            Repeater {
                model: 16
                Rectangle {
                    required property int index
                    width: (root.width - 30) / 16
                    height: 4
                    color: index < root.remaining ? root.tier : Theme.control
                }
            }
        }
        Rectangle {
            x: 12; y: 40
            width: 40; height: 40
            radius: Theme.radiusSmall
            color: Theme.bg
            LineIcon {
                anchors.centerIn: parent
                visible: pic.status !== Image.Ready
                name: root.icon
                size: 23
                color: root.critical ? "#ff5b80" : root.tier
            }
            Image {
                id: pic
                anchors.fill: parent
                anchors.margins: 4
                source: root.image
                sourceSize: Qt.size(64, 64)
                fillMode: Image.PreserveAspectFit
                smooth: true
                visible: status === Image.Ready
            }
        }
        Column {
            id: texts
            x: 64; y: 40
            width: parent.width - 76
            spacing: 4
            DecodeText {
                value: root.title
                width: parent.width
                elide: Text.ElideRight
                textFormat: Text.PlainText
                font.pixelSize: 14
                color: root.flash ? Theme.bg : Theme.fg
            }
            StyledText {
                visible: text !== ""
                text: root.message
                width: parent.width
                textFormat: Text.StyledText
                wrapMode: Text.Wrap
                maximumLineCount: 4
                elide: Text.ElideRight
                font.weight: Font.Normal
                color: root.flash ? Theme.bg : Theme.bone
            }
        }
        HoverHandler { id: hover; onHoveredChanged: if (hovered) root.remaining = 16 }
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked()
        }
    }
}
