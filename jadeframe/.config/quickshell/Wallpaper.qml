import QtQuick
import Quickshell
import Quickshell.Wayland

// Desktop background on every monitor: Theme.wallpaper if set, otherwise a flat color.
Variants {
    model: Quickshell.screens

    PanelWindow {
        required property var modelData
        screen: modelData
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "quickshell-wallpaper"
        color: Theme.wallpaperColor

        Image {
            anchors.fill: parent
            visible: Theme.wallpaper !== ""
            source: Theme.wallpaper !== "" ? "file://" + Theme.wallpaper : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            // decode at screen size instead of the file's full resolution (saves memory)
            sourceSize.width: width
            sourceSize.height: height
        }
    }
}
