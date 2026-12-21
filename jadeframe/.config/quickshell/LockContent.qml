import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris

// Everything drawn on a locked screen. `lock` is Lock.qml (shared state).
//   wallpaper (Theme.lockWallpaper), time on the left with the weekday and date
//   under it, and on the right a frosted-glass bar where the password is typed
Rectangle {
    id: root
    required property var lock
    color: "black"

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Image {
        id: wall
        anchors.fill: parent
        source: Theme.lockWallpaper !== "" ? "file://" + Theme.lockWallpaper : ""
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(root.width, root.height)
        asynchronous: false            // there as soon as the screen locks
        cache: true
    }

    // real password lives here, never shown
    TextInput {
        id: input
        visible: false
        focus: true
        echoMode: TextInput.Password
        readOnly: root.lock.status !== ""
        onTextChanged: if (text !== root.lock.password) root.lock.password = text
        Keys.onReturnPressed: root.lock.submit()
        Keys.onEnterPressed: root.lock.submit()
        Keys.onEscapePressed: if (root.lock.status === "") root.lock.password = ""
        // the space that wakes the screen would land in the password: spaces are never typed
        Keys.onSpacePressed: event => event.accepted = true
    }
    Connections {
        target: root.lock
        function onPasswordChanged() {
            if (input.text !== root.lock.password) input.text = root.lock.password;
            root.syncGlyphs();
        }
        function onStatusChanged() {
            if (root.lock.status === "failed") {
                failBlink.restart();
            } else {
                failBlink.stop();
                field.inverted = false;
            }
        }
    }

    ListModel { id: glyphs }
    function syncGlyphs() {
        const n = lock.password.length;
        while (glyphs.count < n) glyphs.append({});
        while (glyphs.count > n) glyphs.remove(glyphs.count - 1);
    }

    // ---- clock (left; a bit above center, over the deep blue sky) ----
    //   MONDAY             small spaced capitals
    //   20:17              large thin 24-hour time
    //   ───────────        thin line
    //   December 21, 2026
    // soft shadow so the white text reads over the bright clouds too (the text
    // itself stays plain: drawn through a layer it came out blurry)
    readonly property string clockFont: "Adwaita Sans"
    SoftShadow { target: block; strength: 0.45 }
    Column {
        id: block
        x: Math.round(root.width * 0.08)             // whole pixels: crisp glyph edges
        y: Math.round(root.height * 0.34 - height / 2)
        spacing: 0

        Text {
            x: 6
            text: Qt.formatDateTime(clock.date, "dddd").toUpperCase()
            color: Qt.rgba(1, 1, 1, 0.92)
            font.family: root.clockFont
            font.pixelSize: 20
            font.weight: Font.DemiBold
            font.letterSpacing: 4
        }
        Item { width: 1; height: 14 }
        // box exactly as tall as the digits (cap top -> baseline): the font's own
        // empty space above and below them would push the weekday and line away
        Item {
            id: timeBox
            width: timeText.width
            height: Math.round(0.727 * timeText.font.pixelSize)    // cap height of Adwaita Sans / Inter
            Text {
                id: timeText
                y: timeBox.height - baselineOffset
                text: Qt.formatDateTime(clock.date, "HH:mm")
                color: Theme.fg
                font.family: root.clockFont
                font.pixelSize: 176
                font.weight: Font.ExtraLight
                font.letterSpacing: -4
            }
        }
        Item { width: 1; height: 20 }
        Rectangle {
            x: 6
            width: timeBox.width + 24
            height: 1
            color: Qt.rgba(1, 1, 1, 0.55)
        }
        Item { width: 1; height: 8 }
        Text {
            x: 6
            text: Qt.formatDateTime(clock.date, "MMMM d, yyyy")
            color: Qt.rgba(1, 1, 1, 0.85)
            font.family: root.clockFont
            font.pixelSize: 22
            font.weight: Font.Light
        }
    }

    // ---- password field: frosted glass bar on the right; glyphs stack top -> bottom ----
    //   light smoky glass = typing/idle, amber tint = authenticating, green = ok, red = wrong
    Item {
        id: field
        property bool inverted: false        // wrong-password blink: clear glass, red outline + glyphs
        anchors.right: parent.right
        anchors.rightMargin: root.width * 0.1
        anchors.verticalCenter: parent.verticalCenter
        width: 60
        height: root.height * 0.6

        Glass { anchors.fill: parent; backdrop: wall; ox: field.x; oy: field.y; radius: Theme.radius }

        // tint + outline (carries the state colors)
        Rectangle {
            anchors.fill: parent
            radius: Theme.radius
            color: root.lock.status === "auth" ? Qt.rgba(1, 0.75, 0, 0.55)                   // amber
                 : root.lock.status === "failed" ? (field.inverted ? Qt.rgba(1, 1, 1, 0.08)
                                                                   : Qt.rgba(0.85, 0.12, 0.35, 0.6))   // red
                 : root.lock.status === "success" ? Qt.rgba(0.11, 0.84, 0.62, 0.55)            // green
                 : Qt.rgba(0.04, 0.05, 0.1, 0.14)                                               // idle: light smoky glass
            Behavior on color { enabled: root.lock.status !== "failed"; ColorAnimation { duration: 120 } }
            border.width: field.inverted ? 2 : 0        // outline only for the wrong-password blink
            border.color: Theme.red
        }

        SoftShadow { target: glyphBox; strength: 0.5; offset: 1 }
        Item {
            id: glyphBox
            anchors.fill: parent
            clip: true
            Column {
                anchors.top: parent.top
                anchors.topMargin: 14
                anchors.left: parent.left
                anchors.right: parent.right
                spacing: 2
                Repeater {
                    model: glyphs
                    MatrixGlyph {
                        color: field.inverted ? Theme.red : Theme.fg
                        width: field.width
                        horizontalAlignment: Text.AlignHCenter
                    }
                }
            }
        }

        // red -> 2 blinks -> red; total = failReset in Lock.qml (1350 ms)
        SequentialAnimation {
            id: failBlink
            PauseAnimation { duration: 300 }
            PropertyAction { target: field; property: "inverted"; value: true }
            PauseAnimation { duration: 250 }
            PropertyAction { target: field; property: "inverted"; value: false }
            PauseAnimation { duration: 250 }
            PropertyAction { target: field; property: "inverted"; value: true }
            PauseAnimation { duration: 250 }
            PropertyAction { target: field; property: "inverted"; value: false }
        }
    }

    SoftShadow { target: batteryText; visible: batteryText.visible }
    Text {
        id: batteryText
        anchors.left: parent.left
        anchors.leftMargin: root.edge
        anchors.verticalCenter: powerRow.verticalCenter
        visible: Battery.available
        text: Battery.label
        color: Battery.color
        font.family: Theme.font
        font.pixelSize: 18
        font.weight: Font.DemiBold
    }

    readonly property int edge: 40                 // distance of the bottom row from the left/right screen edges

    // ---- bottom-right: reboot + power off (frosted circles; fill with their color on hover) ----
    Row {
        id: powerRow
        anchors.right: parent.right
        anchors.rightMargin: root.edge
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 6           // same gap as the timer pill under the border (TimerPill.topGap)
        spacing: 12
        Repeater {
            model: [
                { action: "reboot",   icon: 0xf0709, ink: Theme.green },
                { action: "poweroff", icon: 0xf0425, ink: Theme.red }
            ]
            Item {
                id: pb
                required property var modelData
                required property int index
                width: 46
                height: 46
                // position in wallpaper coordinates, for the glass
                readonly property real wx: powerRow.x + x
                readonly property real wy: powerRow.y + y
                Glass { anchors.fill: parent; backdrop: wall; ox: pb.wx; oy: pb.wy; radius: width / 2 }
                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: pbMouse.containsMouse ? pb.modelData.ink : Qt.rgba(0.04, 0.05, 0.1, 0.18)
                    Behavior on color { ColorAnimation { duration: 120 } }
                }
                Text {
                    anchors.centerIn: parent
                    text: Theme.g(pb.modelData.icon)
                    color: pbMouse.containsMouse ? Theme.bg : pb.modelData.ink
                    Behavior on color { ColorAnimation { duration: 120 } }
                    font.family: Theme.font
                    font.pixelSize: 20
                }
                MouseArea {
                    id: pbMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.lock.power(pb.modelData.action)
                }
            }
        }
    }

    // ---- bottom-center: what's playing (only while something plays or is paused) ----
    // playing (spotify first) -> spotify -> anything; same pick as the clock popup's player
    readonly property var player: {
        const ps = Mpris.players.values;
        if (!ps || ps.length === 0) return null;
        const spot = p => ((p.identity || "") + (p.dbusName || "")).toLowerCase().includes("spotify");
        const playing = ps.filter(p => p.isPlaying);
        return playing.find(spot) ?? playing[0] ?? ps.find(spot) ?? ps[0];
    }
    readonly property bool mediaShown: player !== null
        && (player.isPlaying || player.playbackState === MprisPlaybackState.Paused)
    Item {
        id: media
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: powerRow.verticalCenter
        width: Math.round(mediaRow.width + 2 * 8 + 8)
        height: 40
        opacity: root.mediaShown ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 200 } }

        Glass { anchors.fill: parent; backdrop: wall; ox: media.x; oy: media.y; radius: height / 2 }
        Rectangle { anchors.fill: parent; radius: height / 2; color: Qt.rgba(0.04, 0.05, 0.1, 0.18) }

        SoftShadow { target: mediaRow; strength: 0.4; offset: 1 }
        Row {
            id: mediaRow
            x: 16
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Theme.g(0xf075a)                    // music note
                color: Theme.fg
                font.family: Theme.font
                font.pixelSize: 16
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, 420)
                elide: Text.ElideRight
                text: {
                    const p = root.player;
                    if (!p) return "";
                    const t = p.trackTitle || p.identity || "Audio";
                    return p.trackArtist ? t + "  ·  " + p.trackArtist : t;
                }
                color: Theme.fg
                font.family: root.clockFont
                font.pixelSize: 15
            }
            // play / pause
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 30
                height: 30
                radius: 15
                color: playMouse.containsMouse ? Theme.fg : Qt.rgba(1, 1, 1, 0.85)
                Text {
                    anchors.centerIn: parent
                    text: Theme.g(root.player && root.player.isPlaying ? 0xf03e4 : 0xf040a)   // pause / play
                    color: Theme.bg
                    font.family: Theme.font
                    font.pixelSize: 16
                }
                MouseArea {
                    id: playMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (root.player) root.player.togglePlaying()
                }
            }
        }
    }

    Component.onCompleted: { syncGlyphs(); input.forceActiveFocus(); }
}
