import QtQuick
import Quickshell

// One cell in the sidebar: icon, optional small value under it (e.g. "65%"),
// hover style + mouse actions.
Item {
    id: item
    property color color: hovered || popupOpen ? Theme.bone : "transparent"   // highlight (BatteryItem overrides it)
    property string icon: "box"      // name in icons.js
    property string sub: ""          // small text under the icon; empty = icon only
    property color textColor: Theme.fg
    property bool keepColorOnHover: false
    property bool animateColor: true   // fade the highlight (off: snap, e.g. the battery blink)
    property string tooltip: ""
    property bool popupOpen: false
    readonly property bool hovered: hover.hovered
    signal clicked()
    signal rightClicked()
    signal scrolled(int direction)   // +1 up, -1 down

    implicitWidth: Theme.barWidth
    implicitHeight: sub !== "" ? 42 : Theme.itemSize

    // rounded highlight, inset from the bar edges
    Rectangle {
        anchors.fill: parent
        anchors.margins: 2
        anchors.leftMargin: 3
        anchors.rightMargin: 3
        radius: Theme.radiusSmall
        color: item.color
        Behavior on color { enabled: item.animateColor; ColorAnimation { duration: Theme.animFast } }
    }

    readonly property color fgNow: (hovered || popupOpen) && !keepColorOnHover ? Theme.bg : textColor

    Column {
        anchors.centerIn: parent
        spacing: 1
        LineIcon {
            anchors.horizontalCenter: parent.horizontalCenter
            name: item.icon
            size: Theme.iconSize
            color: item.fgNow
        }
        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: item.sub !== ""
            text: item.sub
            font.pixelSize: Theme.subSize
            color: item.fgNow
        }
    }

    HoverHandler { id: hover }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => mouse.button === Qt.RightButton ? item.rightClicked() : item.clicked()
        onWheel: wheel => item.scrolled(wheel.angleDelta.y > 0 ? 1 : -1)
    }

    Tooltip {
        target: item
        text: item.tooltip
        show: item.hovered && !item.popupOpen
    }
}
