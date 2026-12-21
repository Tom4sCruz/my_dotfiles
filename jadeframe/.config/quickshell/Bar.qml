import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland

// Per monitor: a black frame around the screen (thick sidebar on the left,
// thin border on the other edges, rounded inner corners) + the sidebar items.
//   sidebar: workspaces on top | clock in the middle | bluetooth volume wifi battery at the bottom
Variants {
    model: Quickshell.screens

    Scope {
        id: scope
        required property var modelData

        // ---- the frame drawing: whole screen, never takes input ----
        PanelWindow {
            screen: scope.modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.namespace: "quickshell-frame"
            color: "transparent"
            mask: Region {}

            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer

                // outer screen rect minus the inner rounded rect = the frame
                ShapePath {
                    fillColor: Theme.bg
                    strokeWidth: -1
                    fillRule: ShapePath.OddEvenFill
                    PathRectangle {
                        width: scope.modelData.width
                        height: scope.modelData.height
                    }
                    PathRectangle {
                        x: Theme.barWidth
                        y: Theme.frameBorder
                        width: scope.modelData.width - Theme.barWidth - Theme.frameBorder
                        height: scope.modelData.height - 2 * Theme.frameBorder
                        radius: Theme.frameRadius
                    }
                }
            }
        }

        // ---- the sidebar: reserves its width and holds the items ----
        PanelWindow {
            id: bar
            screen: scope.modelData
            anchors { top: true; bottom: true; left: true }
            implicitWidth: Theme.barWidth
            exclusiveZone: Theme.barWidth
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.namespace: "quickshell-bar"
            color: Theme.bg

            Workspaces {
                screen: scope.modelData
                anchors.top: parent.top
                anchors.topMargin: Theme.frameBorder + 8
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Clock {
                id: clock
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
            }

            // a timer is on but its pill is tucked away: yellow dot under the date; hover
            // morphs it into a square with a timer icon, click brings the pill back. (Outside Clock, so hovering
            // it doesn't open the clock popup.)
            Item {
                id: timerDot
                readonly property bool shown: Countdown.dotShown
                anchors.top: clock.bottom
                anchors.topMargin: 2
                anchors.horizontalCenter: parent.horizontalCenter
                width: 24
                height: 24
                visible: dotFill.scale > 0

                // hover morphs the dot into a rounded square with a timer icon
                property real morph: dotMouse.containsMouse ? 1 : 0
                Behavior on morph { Anim {} }

                Rectangle {
                    id: dotFill
                    readonly property real size: 8 + 16 * timerDot.morph
                    anchors.centerIn: parent
                    width: size
                    height: size
                    radius: (1 - timerDot.morph) * size / 2 + timerDot.morph * Theme.radiusSmall * 0.75
                    color: Theme.yellow
                    scale: timerDot.shown ? 1 : 0
                    Behavior on scale { Anim {} }

                    StyledText {
                        anchors.centerIn: parent
                        text: Theme.g(0xf13ab)   // timer
                        color: Theme.bg
                        font.pixelSize: 15
                        opacity: Math.max(0, timerDot.morph * 1.6 - 0.6)   // shows once the square has formed
                        scale: 0.6 + 0.4 * Math.min(1, timerDot.morph)
                    }
                }
                MouseArea {
                    id: dotMouse
                    anchors.fill: parent
                    enabled: timerDot.shown
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Countdown.popupDismissed = false
                }
            }

            Column {
                anchors.bottom: parent.bottom
                anchors.bottomMargin: Theme.frameBorder + 8
                anchors.horizontalCenter: parent.horizontalCenter
                BluetoothItem {}
                VolumeItem { id: vol; peers: [net, bat] }
                NetworkItem { id: net; peers: [vol, bat] }
                BatteryItem { id: bat; peers: [vol, net] }
            }
        }

        // ---- invisible windows reserving the thin border on the other edges ----
        FrameReserve { screen: scope.modelData; anchors { top: true; left: true; right: true } }
        FrameReserve { screen: scope.modelData; anchors { bottom: true; left: true; right: true } }
        FrameReserve { screen: scope.modelData; anchors { right: true; top: true; bottom: true } }
    }
}
