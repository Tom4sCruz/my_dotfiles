import QtQuick

// Panel of the timer row (controls layer).
//   idle: hh : mm : ss fields. Click one and type; Tab / Shift+Tab move right / left,
//         Enter starts the timer, Esc leaves the field.
//   running/paused: the time left, plus a reset button on the right
Item {
    id: panel

    // ---- idle: set the duration ----
    Row {
        anchors.centerIn: parent
        spacing: 2
        visible: Countdown.idle

        TimeField {
            id: hField
            unit: "h"
            value: Math.floor(Countdown.setSecs / 3600)
            input.KeyNavigation.tab: mField.input
            input.KeyNavigation.backtab: sField.input
        }
        StyledText { anchors.verticalCenter: parent.verticalCenter; text: ":"; color: Theme.dim; font.pixelSize: 18 }
        TimeField {
            id: mField
            unit: "m"
            value: Math.floor(Countdown.setSecs / 60) % 60
            input.KeyNavigation.tab: sField.input
            input.KeyNavigation.backtab: hField.input
        }
        StyledText { anchors.verticalCenter: parent.verticalCenter; text: ":"; color: Theme.dim; font.pixelSize: 18 }
        TimeField {
            id: sField
            unit: "s"
            value: Countdown.setSecs % 60
            input.KeyNavigation.tab: hField.input
            input.KeyNavigation.backtab: mField.input
        }
    }

    // ---- running / paused: time left + stop (cross) ----
    StyledText {
        anchors.centerIn: parent
        visible: !Countdown.idle
        text: Countdown.fmt(Countdown.remaining)
        color: Countdown.running ? Theme.fg : Theme.dim
        font.pixelSize: 20
        font.weight: Font.Bold
    }
    Rectangle {
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        visible: !Countdown.idle
        width: 28
        height: 28
        radius: 14
        color: resetMouse.containsMouse ? Theme.hover : "transparent"
        StyledText {
            anchors.centerIn: parent
            text: Theme.g(0xf0156)   // cross: stop the timer (same as the timer pill)
            color: resetMouse.containsMouse ? Theme.red : Theme.dim
            Behavior on color { ColorAnimation { duration: Theme.animFast } }
            font.pixelSize: 15
        }
        MouseArea {
            id: resetMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Countdown.reset()
        }
    }
}
