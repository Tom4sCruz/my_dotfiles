import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// Everything drawn on a locked screen. `lock` is Lock.qml (shared state).
//   wallpaper (Theme.lockWallpaper), a large clock on the left, the date and the password
//   slots under it; battery bottom left, player and power buttons bottom right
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

    // darker towards the left, so the text reads over any wallpaper
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "#b3000000" }
            GradientStop { position: 0.62; color: "#00000000" }
        }
    }

    // sizes follow the screen height (the design is 900 px tall)
    readonly property real u: height / 900
    readonly property int leftX: Math.round(96 * u)

    // ---- clock: hours over minutes, filling the left half ----
    Column {
        id: big
        x: Math.round(84 * root.u)
        y: Math.round(120 * root.u)
        Repeater {
            model: [Qt.formatDateTime(clock.date, "HH"), Qt.formatDateTime(clock.date, "mm")]
            // box as tall as the digits plus a gap: the font's own line space would push the rows apart
            Item {
                required property string modelData
                width: digits.implicitWidth
                height: Math.round(200 * root.u)
                Text {
                    id: digits
                    y: Math.round(180 * root.u) - baselineOffset
                    text: parent.modelData
                    color: Theme.focus
                    font.family: Theme.wide
                    font.variableAxes: Theme.wideAxes(900, 125)
                    font.weight: Font.Black
                    font.pixelSize: Math.round(250 * root.u)
                    font.letterSpacing: -10 * root.u
                    font.features: ({ "tnum": 1 })
                }
            }
        }
    }
    WideText {
        x: root.leftX
        y: Math.round(560 * root.u)
        text: Qt.formatDateTime(clock.date, "dddd, d MMMM")
        color: "#ffffff"
        font.pixelSize: Math.round(26 * root.u)
    }

    // ---- password: one slot per character, a thin cross while empty ----
    //   lime glyphs while typing, amber = checking, green = ok, red = wrong (blinks twice)
    readonly property color stateInk: lock.status === "auth" ? Theme.amber
        : lock.status === "failed" ? (field.inverted ? Theme.bg : Theme.redText)
        : lock.status === "success" ? Theme.green : Theme.focus
    Row {
        id: field
        property bool inverted: false            // wrong-password blink: red slots, black glyphs
        readonly property int shownMax: 20       // longer passwords: only the last ones are drawn
        x: root.leftX
        y: Math.round(666 * root.u)
        spacing: 6
        Repeater {
            model: Math.max(9, Math.min(field.shownMax, glyphs.count))
            Rectangle {
                id: cell
                required property int index
                readonly property bool used: index < glyphs.count
                width: 37                        // odd, so the 1 px cross sits in the exact middle
                height: 47
                radius: Theme.radiusSmall
                color: field.inverted ? Theme.red : "#0b0b0e"
                // empty: a thin cross, like a free inventory slot
                Item {
                    id: cross
                    readonly property color ink: field.inverted ? Theme.bg : "#6a6a76"
                    anchors.centerIn: parent
                    width: 11; height: 11
                    visible: !cell.used
                    Rectangle { y: 5; width: 11; height: 1; color: cross.ink }
                    Rectangle { x: 5; width: 1; height: 11; color: cross.ink }
                }
                Loader {
                    anchors.centerIn: parent
                    active: cell.used
                    sourceComponent: MatrixGlyph { color: root.stateInk; font.pixelSize: 22 }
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
    StyledText {
        x: root.leftX
        y: field.y + field.height + 18
        text: root.lock.status === "auth" ? "Checking" : root.lock.status === "failed" ? "Wrong password"
            : root.lock.status === "success" ? "Welcome back" : "Type your password"
        color: "#ffffff"
        font.pixelSize: 14
    }

    // ---- bottom left: battery ----
    readonly property int edge: 40                 // distance of the bottom row from the screen edges
    Row {
        x: root.leftX
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.edge
        height: 38
        spacing: 9
        visible: Battery.available
        LineIcon { anchors.verticalCenter: parent.verticalCenter; name: Battery.icon; size: 22; color: Battery.color }
        WideText { anchors.verticalCenter: parent.verticalCenter; text: Battery.pct + "%"; color: Battery.color; font.pixelSize: 15 }
    }

    // ---- bottom right: what's playing, reboot, power off (both have to be held) ----
    Row {
        anchors.right: parent.right
        anchors.rightMargin: root.edge
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.edge
        spacing: 14

        FloatPanel {
            visible: root.mediaShown
            width: mediaRow.width + 14 + 4
            height: 38
            Row {
                id: mediaRow
                x: 14
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10
                LineIcon { anchors.verticalCenter: parent.verticalCenter; name: "music"; size: 18; color: Theme.dim }
                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, 380)
                    elide: Text.ElideRight
                    text: {
                        const p = root.player;
                        if (!p) return "";
                        const t = p.trackTitle || p.identity || "Audio";
                        return p.trackArtist ? t + "  ·  " + p.trackArtist : t;
                    }
                }
                BlockButton {
                    implicitHeight: 30
                    icon: root.player && root.player.isPlaying ? "pause" : "play"
                    iconSize: 16
                    onClicked: if (root.player) root.player.togglePlaying()
                }
            }
        }
        BlockButton { implicitHeight: 38; kind: "hold"; icon: "reboot"; text: "Reboot"; onClicked: root.lock.power("reboot") }
        BlockButton { implicitHeight: 38; kind: "hold"; icon: "power"; text: "Power off"; onClicked: root.lock.power("poweroff") }
    }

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

    Component.onCompleted: { syncGlyphs(); input.forceActiveFocus(); }
}
