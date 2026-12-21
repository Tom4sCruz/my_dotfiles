import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// A black tab hanging from the top or bottom frame border, centered on the area
// inside the frame, in its own window. The drawing and the slide live in TabBody.
// Put the content inside it as children; the tab sizes itself to them.
//   edge: "top" | "bottom"
//   maxBodyH: fixed window height for content that grows (0 = fit the content)
PanelWindow {
    id: tab
    property string edge: "top"
    property bool open: false
    property int maxBodyH: 0
    property int padding: Theme.padding              // space around the content
    property bool easeResize: true                   // ease the body when the content resizes (off if the content animates itself)
    default property alias content: tb.content
    // the part of the tab that is out (for a mask: `Region { item: tab.revealed }`)
    readonly property alias revealed: tb.revealed
    readonly property alias curD: tb.curD            // how far it's out past the border
    readonly property alias progress: tb.progress

    readonly property bool atTop: edge === "top"
    readonly property int overshootPad: 16           // room for the overshoot past bodyH

    screen: Quickshell.screens.find(s => Hyprland.focusedMonitor && s.name === Hyprland.focusedMonitor.name)
        ?? Quickshell.screens[0]
    anchors { top: atTop; bottom: !atTop; left: true }
    margins.left: screen ? Math.round(Theme.barWidth + (screen.width - Theme.barWidth - Theme.frameBorder - implicitWidth) / 2) : 0
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    color: "transparent"
    implicitWidth: Math.max(tb.bodyW, tb.animW) + 2 * tb.r     // body + the two joints
    implicitHeight: Theme.frameBorder + (maxBodyH > 0 ? maxBodyH : Math.max(tb.bodyH, tb.animH) + overshootPad)
    visible: tb.progress > 0

    TabBody {
        id: tb
        anchors.fill: parent
        edge: tab.edge
        open: tab.open
        padding: tab.padding
        easeResize: tab.easeResize
        screen: tab.screen
    }
}
