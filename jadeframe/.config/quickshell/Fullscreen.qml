pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland

// Whether a real fullscreen window (not just maximized) covers a screen. The frame
// lives on the Top layer, which fullscreen windows hide, so the overlay panels
// attach to the screen edge instead of the border while this is true.
Singleton {
    function on(screen) {
        const mon = screen ? Hyprland.monitorFor(screen) : null;
        if (!mon) return false;
        const o = mon.lastIpcObject;
        const specialName = o && o.specialWorkspace ? o.specialWorkspace.name : "";
        const ws = specialName ? Hyprland.workspaces.values.find(w => w.name === specialName) : mon.activeWorkspace;
        if (!ws) return false;
        // 0 none, 1 maximized (frame still shown), 2 fullscreen, 3 both
        return ws.toplevels.values.some(t => ((t.lastIpcObject && t.lastIpcObject.fullscreen) || 0) > 1);
    }

    // toplevel ipc objects aren't live: refresh them when something could change
    Connections {
        target: Hyprland
        function onRawEvent(e) {
            if (["fullscreen", "openwindow", "closewindow", "movewindow", "workspace",
                 "activespecial", "focusedmon"].includes(e.name))
                Hyprland.refreshToplevels();
            if (e.name === "activespecial") Hyprland.refreshMonitors();   // monitor's specialWorkspace
        }
    }
    Component.onCompleted: Hyprland.refreshToplevels()
}
