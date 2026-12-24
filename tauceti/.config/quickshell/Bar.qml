import QtQuick
import Quickshell
import Quickshell.Wayland

// Per monitor: a slim floating bar on the left, a gap away from the screen edges.
//   launcher button, workspaces, cpu load lines | clock in the middle |
//   bluetooth volume wifi battery at the bottom
Variants {
    model: Quickshell.screens

    PanelWindow {
        id: bar
        required property var modelData
        screen: modelData
        anchors { top: true; bottom: true; left: true }
        margins { top: Theme.gap; bottom: Theme.gap; left: Theme.gap }
        implicitWidth: Theme.barWidth
        exclusiveZone: Theme.barWidth            // the compositor adds the left margin
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "quickshell-bar"
        color: "transparent"

        FloatPanel { anchors.fill: parent }

        Rectangle {
            id: logo
            x: 4; y: 4
            width: 26; height: 26
            radius: Theme.radiusSmall
            color: logoMouse.containsMouse ? "#ffffff" : Theme.focus
            LineIcon { anchors.centerIn: parent; name: "tau"; size: 19; color: Theme.bg }
            MouseArea {
                id: logoMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: PopupState.launcherRequested()
            }
        }

        Workspaces {
            id: spaces
            screen: bar.modelData
            y: 40
        }

        // hidden when the workspace list needs the room
        LoadLines {
            anchors.horizontalCenter: parent.horizontalCenter
            y: spaces.y + spaces.height + 16
            visible: y + height < clock.y - 16
        }

        Clock {
            id: clock
            anchors.verticalCenter: parent.verticalCenter
            anchors.horizontalCenter: parent.horizontalCenter
        }

        // a timer is on but its panel is tucked away: yellow timer icon under the date;
        // click brings the panel back. (Outside Clock, so hovering it doesn't open the clock popup.)
        Rectangle {
            anchors.top: clock.bottom
            anchors.topMargin: 6
            anchors.horizontalCenter: parent.horizontalCenter
            width: 26; height: 26
            radius: Theme.radiusSmall
            visible: Countdown.dotShown
            color: dotMouse.containsMouse ? Theme.bone : Theme.yellow
            LineIcon { anchors.centerIn: parent; name: "timer"; size: 17; color: Theme.bg }
            MouseArea {
                id: dotMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Countdown.popupDismissed = false
            }
        }

        Column {
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 4
            anchors.horizontalCenter: parent.horizontalCenter
            BluetoothItem {}
            VolumeItem { id: vol; peers: [net, bat] }
            NetworkItem { id: net; peers: [vol, bat] }
            BatteryItem { id: bat; peers: [vol, net] }
        }
    }
}
