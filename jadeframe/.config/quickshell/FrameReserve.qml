import Quickshell
import Quickshell.Wayland

// Invisible window that only reserves Theme.frameBorder on the edge it is anchored to.
PanelWindow {
    exclusiveZone: Theme.frameBorder
    implicitWidth: 1
    implicitHeight: 1
    color: "transparent"
    mask: Region {}
    WlrLayershell.namespace: "quickshell-frame-reserve"
}
