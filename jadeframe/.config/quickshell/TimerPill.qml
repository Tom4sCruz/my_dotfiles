import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// Yellow pill hanging just below the top border while a timer runs, showing the
// time left. Click it to pause / resume (dimmed while paused). Hover stretches it
// to reveal two buttons: minus tucks it away (the timer keeps going; a yellow dot
// under the sidebar date brings it back), cross stops the timer (and the pill goes). It slides out from under the border with a
// small bounce, and the volume/brightness OSD pushes it down while that's out.
PanelWindow {
    id: win
    readonly property int pillH: 34
    readonly property int topGap: 6                      // space between the border (or the OSD) and the pill
    readonly property int pad: 16                        // left/right of the time
    readonly property int btn: 24                        // the round buttons
    readonly property int extraW: 8 + btn + 4 + btn + 5 - pad   // hovered: room for minus + cross

    screen: Quickshell.screens.find(s => Hyprland.focusedMonitor && s.name === Hyprland.focusedMonitor.name)
        ?? Quickshell.screens[0]
    anchors { top: true; left: true }
    margins.left: screen ? Math.round(Theme.barWidth + (screen.width - Theme.barWidth - Theme.frameBorder - implicitWidth) / 2) : 0
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-timer"
    color: "transparent"
    implicitWidth: 2 * pad + timeText.implicitWidth + extraW   // widest (hovered); the pill centers in it
    implicitHeight: Theme.frameBorder + 100 + pillH      // room for the OSD pushing it down
    // stays mapped; only the pill takes input (the mask follows it)
    mask: Region { item: pill }

    // border thickness where the pill hangs: 0 while a fullscreen window hides the frame
    property real fsProg: Fullscreen.on(screen) ? 1 : 0
    Behavior on fsProg { Anim {} }
    readonly property real t: Theme.frameBorder * (1 - fsProg)

    // 0 = tucked under the border, 1 = out. In: subtle bounce. Out: plain slide.
    property real progress: 0
    readonly property bool want: Countdown.pillShown
    function sync() {
        if (want) { outAnim.stop(); inAnim.start(); }
        else { inAnim.stop(); outAnim.start(); }
    }
    onWantChanged: sync()
    Component.onCompleted: sync()
    NumberAnimation {
        id: inAnim
        target: win; property: "progress"; to: 1
        duration: Theme.animBounce
        easing.type: Easing.OutBack
        easing.overshoot: Theme.bounceOvershoot
    }
    Anim { id: outAnim; target: win; property: "progress"; to: 0 }

    Rectangle {
        id: pill
        // 0 = just the time, 1 = stretched with the buttons showing
        property real reveal: hover.hovered ? 1 : 0
        Behavior on reveal { Anim {} }
        x: Math.round((win.width - width) / 2)
        // a little below the border's inner edge (or the OSD's bottom while that's out)
        y: win.t + win.topGap + PopupState.osdDepth - (height + win.topGap + 2) * (1 - win.progress)
        width: 2 * win.pad + timeText.implicitWidth + win.extraW * reveal
        height: win.pillH
        radius: height / 2
        color: Theme.yellow

        HoverHandler { id: hover }
        // the whole pill: pause / resume
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: Countdown.toggle()
        }

        StyledText {
            id: timeText
            x: win.pad
            anchors.verticalCenter: parent.verticalCenter
            text: Countdown.fmt(Countdown.remaining)
            color: Theme.bg
            opacity: Countdown.running ? 1 : 0.5        // paused: dimmed
            Behavior on opacity { NumberAnimation { duration: Theme.animEffects } }
            font.pixelSize: 14
            font.weight: Font.Bold
        }

        Row {
            x: timeText.x + timeText.implicitWidth + 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            opacity: pill.reveal
            scale: 0.6 + 0.4 * pill.reveal
            visible: opacity > 0.01
            Repeater {
                model: [
                    // minus: tuck the pill away, the timer keeps going
                    { icon: 0xf0374, hoverInk: Theme.bg,  run: () => Countdown.popupDismissed = true },
                    // cross: stop the timer (red only while hovered)
                    { icon: 0xf0156, hoverInk: Theme.red, run: () => Countdown.reset() }
                ]
                Rectangle {
                    id: b
                    required property var modelData
                    width: win.btn; height: win.btn; radius: win.btn / 2
                    color: Qt.rgba(0, 0, 0, bMouse.containsMouse ? 0.3 : 0.12)
                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                    StyledText {
                        anchors.centerIn: parent
                        text: Theme.g(b.modelData.icon)
                        color: bMouse.containsMouse ? b.modelData.hoverInk : Theme.bg
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        font.pixelSize: 14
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

    // the part above the border's inner edge is the border: the pill slides out from under it
    Rectangle {
        width: parent.width
        height: win.t
        color: Theme.bg
    }
}
