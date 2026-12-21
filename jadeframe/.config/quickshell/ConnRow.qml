import QtQuick
import Quickshell

// Controls layer row: an on/off button joined to a panel, drawn as one piece
// (button: square right corners, panel: square left corners, tiny gap between).
// The panel shows title/detail, or any children given to the row.
// Clicking the panel opens openApp (if set).
Item {
    id: conn
    property string icon: ""
    property bool on: false
    property bool available: true
    property color onColor: Theme.fg          // button fill while on
    property color onFg: Theme.bg             // button icon while on
    property string title: ""
    property string detail: ""
    property var openApp: []
    default property alias panelContent: panel.data
    signal toggled()
    readonly property int joint: 3              // gap between button and panel

    SquareButton {
        id: sq
        width: conn.height
        height: conn.height
        topRightRadius: 0
        bottomRightRadius: 0
        icon: conn.icon
        on: conn.on
        available: conn.available
        onColor: conn.onColor
        onFg: conn.onFg
        onClicked: conn.toggled()
    }
    Rectangle {
        id: panel
        readonly property bool clickable: conn.openApp.length > 0
        x: sq.width + conn.joint
        width: parent.width - x
        height: parent.height
        radius: Theme.radius
        topLeftRadius: 0
        bottomLeftRadius: 0
        color: panel.clickable && nameMouse.containsMouse ? Theme.hover : Theme.panel
        Behavior on color { ColorAnimation { duration: Theme.animFast } }

        MouseArea {
            id: nameMouse
            anchors.fill: parent
            enabled: panel.clickable
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: { PopupState.closeAll(); Quickshell.execDetached(conn.openApp); }
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            x: 14
            width: parent.width - 28
            spacing: 1
            visible: conn.title !== ""
            StyledText {
                width: parent.width
                text: conn.title
                elide: Text.ElideRight
                font.pixelSize: 13
            }
            StyledText {
                width: parent.width
                visible: text !== ""
                text: conn.detail
                color: Theme.dim
                elide: Text.ElideRight
                font.pixelSize: 11
            }
        }
    }
}
