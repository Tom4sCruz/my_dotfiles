import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Services.Notifications

// Notification daemon (replaces dunst). Cards stack in a tab that slides out of
// the bottom frame border (BorderTab); newest at the bottom, next to the border,
// coming out from under it and pushing the older ones up. Click to dismiss: the
// card slides out sideways and the stack closes the gap (the last one instead
// goes back into the border with the tab).
//   card color: low = blue, normal = white, critical = red (urgent).
//   Dark tone at rest, the full color while hovered.
Scope {
    id: root
    readonly property int maxShown: 5
    readonly property int cardWidth: 360
    readonly property int timeBarHeight: 3
    // the last visible card is leaving: close the tab with it still inside
    property bool lastLeaving: false
    readonly property int visibleCount: server.trackedNotifications.values.filter(n => !hidden(n)).length

    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: true
        imageSupported: true
        actionsSupported: false
        persistenceSupported: true
        onNotification: n => {
            n.tracked = true;
            root.lastLeaving = false;
            const shown = server.trackedNotifications.values;
            if (shown.length > root.maxShown) shown[0].expire();
        }
    }

    // focus mode: only critical notifications are shown
    function hidden(n) { return Modes.silenced && n.urgency !== NotificationUrgency.Critical; }

    // { dark: card at rest, full: card while hovered, ink: text on the full color }
    function palette(n) {
        return n.urgency === NotificationUrgency.Critical ? { dark: Theme.redDark, full: Theme.red, ink: Theme.fg }
             : n.urgency === NotificationUrgency.Low ? { dark: Theme.blueDark, full: Theme.blue, ink: Theme.fg }
             : { dark: Theme.panel, full: Theme.fg, ink: Theme.bg };
    }

    function iconFor(n) {
        if (n.image) return n.image;
        const icon = n.appIcon || n.desktopEntry || "";
        if (icon === "") return "";
        if (icon.startsWith("/")) return "file://" + icon;
        if (icon.startsWith("file://") || icon.startsWith("image://")) return icon;
        return Quickshell.iconPath(icon, true);
    }

    BorderTab {
        id: tab
        edge: "bottom"
        open: root.visibleCount > 0 && !root.lastLeaving
        maxBodyH: 720
        easeResize: false            // the card slots animate their own height
        mask: Region { item: tab.revealed }   // clickable where the tab is out
        WlrLayershell.namespace: "quickshell-notifications"

        Column {
            id: stack
            width: root.cardWidth
            spacing: 0

            Repeater {
                model: server.trackedNotifications

                // slot: height animates so older cards slide up smoothly
                Item {
                    id: slot
                    required property var modelData
                    readonly property var n: modelData
                    readonly property var pal: root.palette(n)
                    // text: white on the dark tones; on hover whatever reads on the full color
                    readonly property color ink: hover.hovered ? pal.ink : Theme.fg
                    property bool leaving: false
                    property real shown: 0           // 0 -> 1 on enter, 1 -> 0 on leave
                    width: stack.width
                    readonly property int gapBelow: index < server.trackedNotifications.values.length - 1 ? 8 : 0
                    required property int index
                    // silenced cards take no space (their timeout keeps running)
                    readonly property bool silenced: root.hidden(n)
                    visible: !silenced
                    height: silenced ? 0 : (card.height + gapBelow) * Math.max(0, shown)
                    clip: false

                    // opening tab: the card comes out with it; tab already out: the
                    // slot grows and the card rises out of the border into it
                    Component.onCompleted: {
                        if (!tab.visible) shown = 1;
                        else enterAnim.start();
                    }
                    Anim { id: enterAnim; target: slot; property: "shown"; to: 1 }

                    function close(expired) {
                        if (leaving) return;
                        leaving = true;
                        if (!silenced && root.visibleCount <= 1) {
                            root.lastLeaving = true;
                            lastAnim.expired = expired;
                            lastAnim.start();
                        } else {
                            exitAnim.expired = expired;
                            exitAnim.start();
                        }
                    }
                    function finish(expired) {
                        const r = root;
                        expired ? slot.n.expire() : slot.n.dismiss();
                        r.lastLeaving = false;
                    }

                    // slide out sideways (clipped by the tab), then close the gap
                    SequentialAnimation {
                        id: exitAnim
                        property bool expired: false
                        Anim { target: card; property: "x"; to: root.cardWidth + 2 * Theme.padding }
                        Anim { target: slot; property: "shown"; to: 0 }
                        ScriptAction { script: slot.finish(exitAnim.expired) }
                    }
                    // last card: the tab slides back into the border with it inside
                    SequentialAnimation {
                        id: lastAnim
                        property bool expired: false
                        PauseAnimation { duration: Theme.animSpatial }
                        ScriptAction { script: slot.finish(lastAnim.expired) }
                    }

                    // hovering stops the countdown; it starts over when the pointer leaves
                    readonly property int timeout: n.expireTimeout > 0 ? n.expireTimeout   // already in ms
                        : n.urgency === NotificationUrgency.Critical ? 50000 : 10000
                    readonly property bool counting: !hover.hovered && !leaving
                    property real progress: 0        // 0 -> 1 over the timeout (time bar)
                    Timer {
                        interval: slot.timeout
                        running: slot.counting
                        onTriggered: slot.close(true)
                    }
                    NumberAnimation {
                        target: slot; property: "progress"
                        from: 0; to: 1
                        duration: slot.timeout
                        running: slot.counting
                    }

                    Rectangle {
                        id: card
                        width: parent.width
                        height: row.implicitHeight + 24
                        // top-anchored: while the slot grows the rest of the card is
                        // still below, under the border, and rises out of it
                        anchors.top: parent.top
                        radius: Theme.radiusSmall
                        color: hover.hovered ? slot.pal.full : slot.pal.dark
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }

                        HoverHandler { id: hover }
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.AllButtons
                            cursorShape: Qt.PointingHandCursor
                            onClicked: slot.close(false)
                        }

                        // time bar: fills left to right along the bottom edge, full when
                        // the card expires. A strip cut out of a card-sized rectangle,
                        // so it follows the rounded corners
                        Item {
                            anchors.left: parent.left
                            anchors.bottom: parent.bottom
                            width: parent.width * slot.progress
                            height: root.timeBarHeight
                            clip: true
                            opacity: hover.hovered ? 0 : 1
                            Behavior on opacity { NumberAnimation { duration: Theme.animFast } }
                            Rectangle {
                                anchors.left: parent.left
                                anchors.bottom: parent.bottom
                                width: card.width
                                height: card.height
                                radius: card.radius
                                color: slot.pal.full
                            }
                        }

                        RowLayout {
                            id: row
                            x: 12; y: 12
                            width: parent.width - 24
                            spacing: 12

                            Item {
                                Layout.preferredWidth: 32
                                Layout.preferredHeight: 32
                                Layout.alignment: Qt.AlignTop
                                Image {
                                    id: icon
                                    anchors.fill: parent
                                    source: root.iconFor(slot.n)
                                    sourceSize: Qt.size(64, 64)
                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                    visible: status === Image.Ready
                                }
                                Rectangle {
                                    anchors.fill: parent
                                    visible: icon.status !== Image.Ready
                                    radius: Theme.radiusSmall
                                    color: Qt.rgba(slot.ink.r, slot.ink.g, slot.ink.b, 0.15)   // faint patch in the text color
                                    StyledText {
                                        anchors.centerIn: parent
                                        text: (slot.n.appName || "?").charAt(0).toUpperCase()
                                        color: slot.ink
                                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                                        font.weight: Font.Bold
                                    }
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 3
                                StyledText {
                                    Layout.fillWidth: true
                                    visible: text !== ""
                                    text: (slot.n.summary || slot.n.appName || "").toUpperCase()
                                    color: slot.ink
                                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                    font.letterSpacing: 1.5
                                    elide: Text.ElideRight
                                }
                                StyledText {
                                    Layout.fillWidth: true
                                    visible: text !== ""
                                    text: slot.n.body
                                    color: slot.ink
                                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                                    textFormat: Text.StyledText
                                    font.pixelSize: 13
                                    font.weight: Font.Normal
                                    wrapMode: Text.Wrap
                                    maximumLineCount: 4
                                    elide: Text.ElideRight
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
