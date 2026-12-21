import QtQuick

// Pill-shaped on/off button (battery widget toggle row). Filled with onColor while on;
// greyed out and unclickable when its backend isn't available.
Rectangle {
    id: tog
    property string icon: ""
    property string label: ""
    property bool on: false
    property bool available: true
    property color onColor: Theme.yellow
    property color onFg: Theme.bg          // icon/label color while on
    signal toggled()
    // off + hovered: the icon takes the button's own color (focus purple, power saver green...)
    readonly property color fgColor: on ? onFg : mouse.containsMouse ? onColor : Theme.dim

    radius: height / 2
    color: on ? onColor : mouse.containsMouse ? Theme.hover : Theme.panel
    opacity: available ? 1 : 0.5
    Behavior on color { ColorAnimation { duration: Theme.anim } }

    Row {
        anchors.centerIn: parent
        spacing: 8
        StyledText {
            text: tog.icon
            color: tog.fgColor
            Behavior on color { ColorAnimation { duration: Theme.animFast } }
            font.pixelSize: 15
            anchors.verticalCenter: parent.verticalCenter
        }
        StyledText {
            visible: text !== ""
            text: tog.label
            color: tog.fgColor
            Behavior on color { ColorAnimation { duration: Theme.animFast } }
            font.pixelSize: 13
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: tog.available
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: tog.toggled()
    }
}
