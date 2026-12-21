import QtQuick
import Quickshell

// Time stacked as HH over mm, a thin line, then the date as dd over MM (day, month).
// Focus mode: covered by a purple rounded square with an eye; clicking it opens
// the popup straight on the controls layer (where focus mode is toggled).
// Hover -> popup with layers: calendar + media / controls / todo (ClockLayers).
Item {
    id: clock
    implicitWidth: Theme.barWidth
    implicitHeight: digits.implicitHeight + 12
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

    Column {
        id: digits
        anchors.centerIn: parent
        spacing: 0
        opacity: Modes.focus ? 0 : 1
        Behavior on opacity { NumberAnimation { duration: Theme.anim } }

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(sys.date, "HH")
            // time stands out over the date. By style name: Qt maps font.weight to
            // the Regular file for this font, so Font.Bold alone doesn't change it
            font.styleName: "Bold"
        }
        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(sys.date, "mm")
            font.styleName: "Bold"
        }

        // thin separator between time and date
        Item {
            width: 18
            height: 9
            anchors.horizontalCenter: parent.horizontalCenter
            Rectangle {
                anchors.centerIn: parent
                width: parent.width
                height: 1
                color: Theme.dim
            }
        }

        StyledText {
            id: day
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(sys.date, "dd")
            font.pixelSize: Theme.fontSize - 2
        }
        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(sys.date, "MM")       // month number, "12"
            font.pixelSize: day.font.pixelSize
        }
    }

    // focus mode: time and date hidden behind a purple rounded square with an eye
    Rectangle {
        anchors.fill: parent
        anchors.margins: Theme.pillInset
        radius: Theme.radiusSmall
        color: Theme.purple
        opacity: Modes.focus ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: Theme.anim } }

        StyledText {
            anchors.centerIn: parent
            text: Theme.g(0xf0208)   // eye (same glyph as the focus button)
            font.pixelSize: Theme.iconSize
            color: Theme.fg
        }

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
