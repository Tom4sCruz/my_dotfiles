import QtQuick
import Quickshell

// One cell in the sidebar: icon, optional small value under it (e.g. "65%"),
// lime corners while hovered or open, mouse actions.
Item {
    id: item
    property color color: "transparent"               // fill (BatteryItem overrides it)
    property bool corners: hovered || popupOpen       // hover highlight
    property string icon: "box"      // name in icons.js
    property string sub: ""          // small text under the icon; empty = icon only
    property color textColor: Theme.fg
    property bool animateColor: true   // fade the fill (off: snap, e.g. the battery blink)
    property string tooltip: ""
    property bool popupOpen: false
    readonly property bool hovered: hover.hovered
    signal clicked()
    signal rightClicked()
    signal scrolled(int direction)   // +1 up, -1 down

    implicitWidth: Theme.barWidth
    implicitHeight: sub !== "" ? 42 : Theme.itemSize

    // fill and hover corners, inset from the bar edges like the workspaces
    Rectangle {
        anchors.fill: parent
        anchors.margins: Theme.pillInset
        anchors.leftMargin: 4
        anchors.rightMargin: 4
        radius: Theme.radiusSmall
        color: item.color
        Behavior on color { enabled: item.animateColor; ColorAnimation { duration: Theme.animFast } }
        Brackets { shown: item.corners }
    }

    Column {
        anchors.centerIn: parent
        spacing: 1
        LineIcon {
            anchors.horizontalCenter: parent.horizontalCenter
            name: item.icon
            size: Theme.iconSize
            color: item.textColor
        }
        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: item.sub !== ""
            text: item.sub
            font.pixelSize: Theme.subSize
            color: item.textColor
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
