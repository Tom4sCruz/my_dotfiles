import QtQuick
import Quickshell

// Small text bubble to the right of a sidebar item, shown after a short hover.
PopupWindow {
    id: tip
    required property Item target
    property string text: ""
    property bool show: false

    anchor.item: target
    anchor.rect: Qt.rect(target.width + Theme.gap, target.height / 2, 1, 1)
    anchor.gravity: Edges.Right
    color: "transparent"
    implicitWidth: bubble.width
    implicitHeight: bubble.height
    visible: false

    onShowChanged: show ? delay.restart() : (delay.stop(), visible = false)

    Timer {
        id: delay
        interval: 400
        onTriggered: tip.visible = tip.show && tip.text !== ""
    }

    Rectangle {
        id: bubble
        width: label.implicitWidth + 16
        height: label.implicitHeight + 10
        color: Theme.bg
        radius: Theme.radiusSmall
        opacity: tip.visible ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.anim; easing.type: Easing.OutCubic } }
        border.color: Theme.border
        border.width: 1

        StyledText {
            id: label
            anchors.centerIn: parent
            text: tip.text
            font.pixelSize: 13
        }
    }
}
