import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Services.Notifications

// Notification daemon (replaces dunst). Cards (NoteCard.qml) float in the bottom right
// corner, newest at the bottom, pushing the older ones up. Click to dismiss.
//   low = blue, normal = light, critical = red; critical ones wait for a click.
Scope {
    id: root
    readonly property int maxShown: 5
    readonly property int cardWidth: 380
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
            const shown = server.trackedNotifications.values;
            if (shown.length > root.maxShown) shown[0].expire();
        }
    }

    // focus mode: only critical notifications are shown
    function hidden(n) { return Modes.silenced && n.urgency !== NotificationUrgency.Critical; }

    function iconFor(n) {
        if (n.image) return n.image;
        const icon = n.appIcon || n.desktopEntry || "";
        if (icon === "") return "";
        if (icon.startsWith("/")) return "file://" + icon;
        if (icon.startsWith("file://") || icon.startsWith("image://")) return icon;
        return Quickshell.iconPath(icon, true);
    }

    // line icon for the header strip, guessed from the sender's name
    function lineIcon(n) {
        const who = ((n.appName || "") + " " + (n.desktopEntry || "") + " " + (n.appIcon || "")).toLowerCase();
        const known = [["bat", /batter|power/], ["timer", /timer|clock|alarm/], ["mail", /mail|thunderbird|outlook/],
            ["music", /spotify|music|mpv|player/], ["wifi", /network|wifi|nm-/], ["bt", /blue/], ["sync", /sync|update|pacman|yay/],
            ["globe", /zen|firefox|brave|chrom|browser/], ["term", /kitty|terminal|claude|notify-send/], ["folder", /file|yazi|dolphin/],
            ["vol", /volume|audio|pulse|pavu/], ["chip", /firmware|fwupd|kernel/]];
        const hit = known.find(k => k[1].test(who));
        return hit ? hit[0] : n.urgency === NotificationUrgency.Critical ? "warn" : "box";
    }

    PanelWindow {
        id: win
        screen: Quickshell.screens.find(s => Hyprland.focusedMonitor && s.name === Hyprland.focusedMonitor.name)
            ?? Quickshell.screens[0]
        anchors { right: true; bottom: true }
        margins { right: Theme.gap; bottom: Theme.gap }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell-notifications"
        color: "transparent"
        implicitWidth: root.cardWidth
        implicitHeight: 760
        visible: root.visibleCount > 0
        mask: Region { item: stack }          // clickable only where the cards are

        Column {
            id: stack
            anchors.bottom: parent.bottom
            width: root.cardWidth

            Repeater {
                model: server.trackedNotifications

                // slot: its height animates, so the older cards slide up and close gaps
                Item {
                    id: slot
                    required property var modelData
                    required property int index
                    readonly property var n: modelData
                    readonly property bool silenced: root.hidden(n)     // takes no space; its timeout keeps running
                    readonly property int gapBelow: index < server.trackedNotifications.values.length - 1 ? Theme.gap : 0
                    property bool leaving: false
                    property bool byTimeout: false
                    property real room: 0            // 0 -> 1 on enter, 1 -> 0 after leaving
                    visible: !silenced
                    width: stack.width
                    height: silenced ? 0 : (card.height + gapBelow) * room

                    Component.onCompleted: enter.start()
                    NumberAnimation { id: enter; target: slot; property: "room"; to: 1; duration: 120; easing.type: Easing.OutCubic }

                    // the card is taken apart, the stack closes the gap, then the notification goes
                    function close(expired) {
                        if (leaving) return;
                        leaving = true;
                        byTimeout = expired;
                        card.open = false;
                    }
                    SequentialAnimation {
                        id: leave
                        NumberAnimation { target: slot; property: "room"; to: 0; duration: 120; easing.type: Easing.OutCubic }
                        ScriptAction { script: slot.byTimeout ? slot.n.expire() : slot.n.dismiss() }
                    }

                    NoteCard {
                        id: card
                        app: slot.n.appName || "Notification"
                        icon: root.lineIcon(slot.n)
                        image: root.iconFor(slot.n)
                        title: slot.n.summary || slot.n.appName || ""
                        message: slot.n.body
                        urgency: slot.n.urgency === NotificationUrgency.Critical ? "critical"
                               : slot.n.urgency === NotificationUrgency.Low ? "low" : "normal"
                        timeout: slot.n.expireTimeout > 0 ? slot.n.expireTimeout : 10000    // already in ms
                        onExpired: slot.close(true)
                        onClicked: slot.close(false)
                        onClosed: leave.start()
                    }
                }
            }
        }
    }
}
