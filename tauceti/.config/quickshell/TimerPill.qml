import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// Yellow block floating top middle while a timer runs, showing the time left. Click it to
// pause / resume (dimmed while paused). Hover widens it to reveal two buttons: minus tucks
// it away (the timer keeps going; a yellow icon under the bar's date brings it back),
// cross stops the timer.
PanelWindow {
    id: win
    readonly property int btn: 26
    readonly property int extraW: 2 * btn + 4 + 8        // hovered: room for minus + cross

    screen: Quickshell.screens.find(s => Hyprland.focusedMonitor && s.name === Hyprland.focusedMonitor.name)
        ?? Quickshell.screens[0]
    anchors.top: true                    // only the top edge: centered on it
    margins.top: Theme.gap
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-timer"
    color: "transparent"
    readonly property real restW: 11 + 18 + 9 + timeText.implicitWidth + 14
    implicitWidth: Math.ceil(restW + extraW)             // widest (hovered); the block sits in its middle
    implicitHeight: Theme.timerHeight
    visible: Countdown.pillShown || asm.progress > 0
    mask: Region { item: asm }

    Assemble {
        id: asm
        // 0 = just the time, 1 = widened with the buttons showing
        property real reveal: hover.hovered ? 1 : 0
        Behavior on reveal { Anim {} }
        x: Math.round((parent.width - width) / 2)
        width: Math.round(win.restW + win.extraW * reveal)
        height: parent.height
        edge: "top"
        open: Countdown.pillShown

        Rectangle { anchors.fill: parent; radius: Theme.radius; color: Countdown.running ? Theme.yellow : Theme.yellowDim }
        HoverHandler { id: hover }
        MouseArea {                                      // the whole panel: pause / resume
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: Countdown.toggle()
        }
        LineIcon {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            name: Countdown.running ? "timer" : "pause"
            size: 18
            color: Theme.bg
        }
        WideText {
            id: timeText
            x: 38
            anchors.verticalCenter: parent.verticalCenter
            text: Countdown.fmt(Countdown.remaining)
            color: Theme.bg
            font.pixelSize: 17
            font.features: ({ "tnum": 1 })               // digits of one width: the panel holds still
        }
        Row {
            x: timeText.x + timeText.implicitWidth + 10
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            visible: asm.reveal > 0.9
            Repeater {
                model: [
                    // minus: tuck the panel away, the timer keeps going
                    { icon: "minus", hoverInk: Theme.yellow, run: () => Countdown.popupDismissed = true },
                    // cross: stop the timer
                    { icon: "cross", hoverInk: "#ff6d8b", run: () => Countdown.reset() }
                ]
                Rectangle {
                    id: b
                    required property var modelData
                    width: win.btn; height: win.btn; radius: Theme.radiusSmall
                    color: bMouse.containsMouse ? Theme.bg : "#26000000"
                    LineIcon {
                        anchors.centerIn: parent
                        name: b.modelData.icon
                        size: 16
                        color: bMouse.containsMouse ? b.modelData.hoverInk : Theme.bg
                    }
                    MouseArea {
                        id: bMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: b.modelData.run()
                    }
                }
            }
        }
    }
}
