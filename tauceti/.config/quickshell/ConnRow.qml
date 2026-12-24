import QtQuick
import Quickshell

// Controls layer row: an on/off button joined to a panel, drawn as one piece
// (button: square right corners, panel: square left corners, tiny gap between).
// The panel shows title/detail, or any children given to the row.
// Clicking the panel opens openApp (if set).
Item {
    id: conn
    property string icon: "box"
    property bool on: false
    property bool available: true
    property color onColor: Theme.bone        // button fill while on
    property color onFg: Theme.bg             // button icon while on
    property string title: ""
    property string detail: ""
    property var openApp: []
    default property alias panelContent: panel.data
    signal toggled()
    readonly property int joint: 3              // gap between button and panel

    SquareButton {
        id: sq
        width: Math.min(52, conn.height)
        height: conn.height
        brackets: false                        // joined to the panel: the color change is enough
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
        radius: Theme.radiusSmall
        topLeftRadius: 0
        bottomLeftRadius: 0
        color: panel.clickable && nameMouse.containsMouse ? Theme.hover : Theme.panel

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
            x: 11
            width: parent.width - 20
            spacing: 3
            visible: conn.title !== ""
            WideText {
                width: parent.width
                text: conn.title
                elide: Text.ElideRight
                font.pixelSize: 12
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
