import QtQuick
import QtQuick.Layouts

// One selectable row in the audio / wifi lists.
Rectangle {
    id: row
    property string icon: ""
    property string label: ""
    property string sublabel: ""
    property bool active: false
    signal clicked()

    implicitWidth: 320
    implicitHeight: 36
    radius: Theme.radiusSmall
    color: active ? Theme.bone : mouse.containsMouse ? Theme.hover : "transparent"
    Behavior on color { ColorAnimation { duration: Theme.animFast } }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        spacing: 10

        LineIcon {
            name: row.icon
            size: 18
            color: row.active ? Theme.bg : Theme.fg
        }
        StyledText {
            text: row.label
            color: row.active ? Theme.bg : Theme.fg
            elide: Text.ElideRight
            Layout.fillWidth: true
        }
        StyledText {
            text: row.sublabel
            visible: text !== ""
            color: row.active ? Theme.bg : Theme.dim
            font.pixelSize: 12
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: row.clicked()
    }
}
