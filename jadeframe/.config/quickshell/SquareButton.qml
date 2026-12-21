import QtQuick

// Rounded-square button with an icon (and optional tiny label under it).
// Filled with onColor while `on`; greyed out and unclickable when not `available`.
Rectangle {
    id: button
    property string icon: ""
    property string label: ""
    property bool on: false
    property bool available: true
    property color onColor: Theme.fg
    property color onFg: Theme.bg         // icon/label color while on
    property bool inline: false           // icon and label side by side (for short, wide buttons)
    property bool hoverTint: false        // off + hovered: icon/label take onColor
    signal clicked()
    readonly property bool hot: mouse.containsMouse && available
    readonly property color fgColor: on ? onFg : hoverTint && hot ? onColor : Theme.fg

    implicitWidth: 64
    implicitHeight: 64
    radius: Theme.radius
    color: on ? onColor : hot ? Theme.hover : Theme.panel
    opacity: available ? 1 : 0.4
    Behavior on color { ColorAnimation { duration: Theme.anim } }

    Grid {
        anchors.centerIn: parent
        columns: button.inline ? 2 : 1
        spacing: button.inline ? 8 : 2
        verticalItemAlignment: Grid.AlignVCenter
        horizontalItemAlignment: Grid.AlignHCenter
        StyledText {
            text: button.icon
            color: button.fgColor
            Behavior on color { ColorAnimation { duration: Theme.anim } }
            font.pixelSize: 19
        }
        StyledText {
            visible: button.label !== ""
            text: button.label
            color: button.fgColor
            Behavior on color { ColorAnimation { duration: Theme.anim } }
            opacity: button.on ? 0.8 : 0.6
            font.pixelSize: button.inline ? 12 : 10
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: button.available
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}
