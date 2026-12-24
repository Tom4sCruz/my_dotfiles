import QtQuick

// Block button with an icon and an optional label beside it. Filled with onColor while
// `on`; greyed out and unclickable when not `available`. Hovered: corner brackets.
Rectangle {
    id: button
    property string icon: "box"
    property string label: ""
    property bool on: false
    property bool available: true
    property bool showSwitch: false       // small on/off switch on the right: state in shape, not only color
    property bool brackets: true
    property color onColor: Theme.bone
    property color onFg: Theme.bg         // icon/label color while on
    signal clicked()
    readonly property bool hot: mouse.containsMouse && available
    readonly property color fgColor: on ? onFg : Theme.fg

    implicitWidth: 64
    implicitHeight: 44
    radius: Theme.radiusSmall
    color: on ? onColor : hot ? Theme.hover : Theme.control
    opacity: available ? 1 : 0.4

    Row {
        x: button.showSwitch ? 13 : Math.round((button.width - width) / 2)
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10
        LineIcon {
            name: button.icon
            size: 19
            color: button.fgColor
            anchors.verticalCenter: parent.verticalCenter
        }
        WideText {
            visible: button.label !== ""
            text: button.label
            color: button.fgColor
            font.pixelSize: 12
            anchors.verticalCenter: parent.verticalCenter
        }
    }
    Switch {
        visible: button.showSwitch
        anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
        on: button.on
        ink: button.fgColor
    }
    Brackets { shown: button.brackets && button.hot }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: button.available
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}
