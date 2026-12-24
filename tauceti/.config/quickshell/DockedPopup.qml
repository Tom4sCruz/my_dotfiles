import QtQuick
import Quickshell
import Quickshell.Wayland

// Floating panel beside the bar, centered on the item that opened it and kept inside
// the screen gaps. It is assembled block by block from the bar's side (Assemble.qml).
// Content is (re)created each time it opens. Closes ~300 ms after the cursor
// is neither on the bar item nor on the panel.
PanelWindow {
    id: pop
    required property Item target
    property bool targetHovered: false
    property bool open: false
    property Component content
    property bool keyboard: false        // accept keyboard focus when clicked (text fields)
    property bool easeResize: true       // ease the panel when the content resizes (off if the content animates itself)
    // content that animates its own width: keep the window at least this wide (content
    // width, without padding) so it isn't resized every frame, only the panel drawn in it
    property real reserveW: 0
    readonly property Item loadedItem: loader.item
    readonly property bool hovered: hover.hovered

    readonly property int bodyW: loader.width + 2 * Theme.padding
    readonly property int bodyH: loader.height + 2 * Theme.padding

    screen: target.QsWindow.window ? target.QsWindow.window.screen : null
    anchors { top: true; left: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-overlay"
    WlrLayershell.keyboardFocus: keyboard ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    color: "transparent"
    implicitWidth: Math.max(1, bodyW, animW, reserveW > 0 ? reserveW + 2 * Theme.padding : 0)
    implicitHeight: Math.max(1, bodyH, animH)
    visible: open || asm.progress > 0
    mask: Region { item: asm }

    // panel size, eased when the content resizes while open (clock layers, wifi list...)
    property real animW: bodyW
    property real animH: bodyH
    Behavior on animW { enabled: pop.easeResize && pop.open && asm.whole; Anim {} }
    Behavior on animH { enabled: pop.easeResize && pop.open && asm.whole; Anim {} }

    // vertical position: centered on the item, kept a gap away from the screen edges
    property real targetCenter: 0
    margins.left: Theme.panelX
    margins.top: {
        const max = (screen ? screen.height : 0) - Theme.gap - bodyH;
        return Math.round(Math.max(Theme.gap, Math.min(max, targetCenter - bodyH / 2)));
    }

    // only start the leave-timer once the cursor has been on the item/panel
    // (a panel opened from a keybind/IPC shouldn't vanish instantly)
    property bool armed: false
    onOpenChanged: {
        armed = open && (targetHovered || hovered);
        // the bar window itself starts a gap below the screen edge
        if (open) targetCenter = Theme.gap + target.mapToItem(null, 0, target.height / 2).y;
    }
    onTargetHoveredChanged: if (open && targetHovered) armed = true
    onHoveredChanged: if (open && hovered) armed = true
    readonly property bool cursorAway: open && armed && !targetHovered && !hovered
    onCursorAwayChanged: cursorAway ? leaveTimer.restart() : leaveTimer.stop()

    Timer {
        id: leaveTimer
        interval: 300
        onTriggered: if (pop.cursorAway) pop.open = false
    }

    Assemble {
        id: asm
        width: pop.animW
        height: pop.animH
        edge: "left"
        open: pop.open

        FloatPanel { anchors.fill: parent; clip: true
            Loader {
                id: loader
                x: Theme.padding
                y: Theme.padding
                active: pop.visible              // keep the content during the close animation
                sourceComponent: pop.content
            }
        }
        HoverHandler { id: hover }
    }
}
