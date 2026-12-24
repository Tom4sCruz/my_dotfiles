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
        StyledText { anchors.verticalCenter: parent.verticalCenter; text: ":"; color: Theme.dim; font.pixelSize: 15 }
        TimeField {
            id: mField
            unit: "m"
            value: Math.floor(Countdown.setSecs / 60) % 60
            input.KeyNavigation.tab: sField.input
            input.KeyNavigation.backtab: hField.input
        }
        StyledText { anchors.verticalCenter: parent.verticalCenter; text: ":"; color: Theme.dim; font.pixelSize: 15 }
        TimeField {
            id: sField
            unit: "s"
            value: Countdown.setSecs % 60
            input.KeyNavigation.tab: hField.input
            input.KeyNavigation.backtab: mField.input
        }
    }

    // ---- running / paused: time left + stop (cross) ----
    WideText {
        x: 12
        anchors.verticalCenter: parent.verticalCenter
        visible: !Countdown.idle
        text: Countdown.fmt(Countdown.remaining)
        color: Countdown.running ? Theme.fg : Theme.dim
        font.pixelSize: 17
    }
    Rectangle {
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        visible: !Countdown.idle
        width: 28
        height: 28
        radius: Theme.radiusSmall
        color: resetMouse.containsMouse ? Theme.hover : "transparent"
        LineIcon {               // cross: stop the timer (same as the floating timer)
            anchors.centerIn: parent
            name: "cross"
            size: 16
            color: resetMouse.containsMouse ? Theme.redText : Theme.dim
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
