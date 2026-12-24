import QtQuick
import Quickshell

// Time stacked as HH over mm, then the date as dd over MM (day, month). Hovered or
// open: a light block with black text.
// Focus mode: covered by a purple block with an eye (lighter when hovered); clicking it opens
// the popup straight on the controls layer (where focus mode is toggled).
// Hover -> panel with layers: calendar + media / controls / todo (ClockLayers).
Item {
    id: clock
    implicitWidth: Theme.barWidth
    implicitHeight: digits.implicitHeight + 16
    readonly property color ink: hovered || popupOpen ? Theme.bg : Theme.fg
    readonly property bool hovered: hover.hovered
    property alias popupOpen: popup.open

    // layer the popup opens on (0 calendar, 1 controls, 2 todo); a request while
    // it's already open slides the existing layers there
    property int startLayer: 0
    signal layerRequested(int index)
    function openOn(index) {
        startLayer = index;
        popup.open = true;
        layerRequested(index);
    }

    SystemClock { id: sys; precision: SystemClock.Minutes }

    Rectangle {
        anchors.fill: parent
        anchors.leftMargin: 3
        anchors.rightMargin: 3
        radius: Theme.radiusSmall
        color: !Modes.focus && (clock.hovered || clock.popupOpen) ? Theme.bone : "transparent"
    }

    Column {
        id: digits
        anchors.centerIn: parent
        spacing: 0
        opacity: Modes.focus ? 0 : 1
        Behavior on opacity { NumberAnimation { duration: Theme.anim } }

        WideText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(sys.date, "HH")
            color: clock.ink
            font.pixelSize: 15
            weight: 800
        }
        WideText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(sys.date, "mm")
            color: clock.ink
            font.pixelSize: 15
            weight: 800
        }
        Item { width: 1; height: 5 }

        StyledText {
            id: day
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(sys.date, "dd")
            color: clock.ink === Theme.bg ? Theme.bg : Theme.dim
            font.pixelSize: Theme.subSize
        }
        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(sys.date, "MM")       // month number, "12"
            color: day.color
            font.pixelSize: day.font.pixelSize
        }
    }

    // focus mode: time and date hidden behind a purple block with an eye
    Rectangle {
        anchors.fill: parent
        anchors.margins: Theme.pillInset
        radius: Theme.radiusSmall
        color: clock.hovered || clock.popupOpen ? Theme.purpleHot : Theme.purple
        opacity: Modes.focus ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: Theme.anim } }

        LineIcon { anchors.centerIn: parent; name: "eye"; size: Theme.iconSize; color: Theme.bg }

        MouseArea {
            anchors.fill: parent
            enabled: Modes.focus
            cursorShape: Qt.PointingHandCursor
            onClicked: clock.openOn(1)   // controls layer
        }
    }

    HoverHandler { id: hover }

    // qs ipc call popups toggle clock
    Connections {
        target: PopupState
        function onCloseAll() { popup.open = false; }
        function onToggleRequested(name, monitor) {
            if (name === "clock" && monitor === clock.QsWindow.window.screen.name) {
                if (!popup.open) clock.startLayer = 0;
                popup.open = !popup.open;
            }
        }
    }

    // small delay so just sweeping the cursor across the bar doesn't open it
    Timer {
        id: openDelay
        interval: 150
        onTriggered: if (clock.hovered && !popup.open) { clock.startLayer = 0; popup.open = true; }
    }
    onHoveredChanged: if (hovered) openDelay.restart()

    DockedPopup {
        id: popup
        target: clock
        targetHovered: clock.hovered
        keyboard: true                   // the timer fields in the controls layer take typing
        easeResize: false                // ClockLayers eases its own width between layers
        reserveW: loadedItem ? loadedItem.maxWidth : 0   // widest layer: no window resize while it eases
        content: Component {
            ClockLayers {
                id: layers
                index: clock.startLayer
                Connections {
                    target: clock
                    function onLayerRequested(i) { layers.go(i); }
                }
            }
        }
    }
}
