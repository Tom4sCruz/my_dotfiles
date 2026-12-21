import QtQuick
import Quickshell.Widgets

// Vertical slider: rounded track that fills from the bottom, icon near the bottom.
// Click or drag to set it. `value` is 0..1; `moved(v)` fires while dragging.
// The wheel is left alone (it switches layers in the clock popup).
Item {
    id: slider
    property real value: 0
    property string icon: ""
    property color fillColor: Theme.fg
    property bool joinedBottom: false     // square bottom corners (a button is attached below)
    readonly property bool pressed: mouse.pressed
    signal moved(real v)

    implicitWidth: 44
    implicitHeight: 200
    opacity: enabled ? 1 : 0.4

    ClippingRectangle {
        id: track
        anchors.fill: parent
        radius: Theme.radius
        bottomLeftRadius: slider.joinedBottom ? 0 : Theme.radius
        bottomRightRadius: slider.joinedBottom ? 0 : Theme.radius
        color: Theme.panel

        Rectangle {
            id: fill
            anchors.bottom: parent.bottom
            width: parent.width
            height: parent.height * Math.max(0, Math.min(1, slider.value))
            color: slider.fillColor
            // follow the finger directly; animate external changes (keys, other widgets)
            Behavior on height {
                enabled: !mouse.pressed
                NumberAnimation { duration: Theme.anim; easing.type: Easing.OutCubic }
            }
        }
    }

    StyledText {
        id: glyph
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12
        text: slider.icon
        font.pixelSize: 17
        // dark when the fill covers the icon
        color: fill.height > slider.height - glyph.y - glyph.height / 2 ? Theme.bg : Theme.fg
        Behavior on color { ColorAnimation { duration: Theme.animFast } }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        function at(y) { return Math.max(0, Math.min(1, 1 - y / height)); }
        onPressed: e => slider.moved(at(e.y))
        onPositionChanged: e => { if (pressed) slider.moved(at(e.y)); }
    }
}
