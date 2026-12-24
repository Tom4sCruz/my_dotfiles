import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Quickshell.Widgets

ColumnLayout {
    id: media
    spacing: 8

    readonly property int artSize: 170

    function isSpotify(p) {
        return (p.identity || "").toLowerCase().includes("spotify")
            || (p.dbusName || "").toLowerCase().includes("spotify");
    }

    // playing (spotify first) -> spotify -> anything
    readonly property var player: {
        const ps = Mpris.players.values;
        if (!ps || ps.length === 0) return null;
        const playing = ps.filter(p => p.isPlaying);
        return playing.find(isSpotify) ?? playing[0] ?? ps.find(isSpotify) ?? ps[0];
    }

    // album art, clipped to rounded corners
    ClippingRectangle {
        Layout.preferredWidth: media.artSize
        Layout.preferredHeight: media.artSize
        radius: Theme.radiusSmall
        color: Theme.panel

        Image {
            id: art
            anchors.fill: parent
            source: media.player ? (media.player.trackArtUrl || "") : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: true
            sourceSize.width: media.artSize * 2
            sourceSize.height: media.artSize * 2
            visible: status === Image.Ready
        }
        LineIcon {
            anchors.centerIn: parent
            visible: art.status !== Image.Ready
            name: "music"
            size: 52
            weight: 1.4
            color: Theme.dim
        }
    }

    WideText {
        text: media.player ? (media.player.trackTitle || "Unknown title") : "Nothing playing"
        font.pixelSize: 13
        elide: Text.ElideRight
        Layout.preferredWidth: media.artSize
    }
    StyledText {
        text: media.player ? (media.player.trackArtist || media.player.identity || "") : ""
        visible: text !== ""
        color: Theme.dim
        font.pixelSize: 12
        elide: Text.ElideRight
        Layout.preferredWidth: media.artSize
    }

    RowLayout {
        Layout.preferredWidth: media.artSize
        spacing: 8

        BlockButton {
            kind: "quiet"; icon: "prev"
            enabled: media.player !== null && media.player.canGoPrevious
            onClicked: media.player.previous()
        }
        BlockButton {
            Layout.fillWidth: true
            icon: media.player && media.player.isPlaying ? "pause" : "play"
            enabled: media.player !== null && media.player.canTogglePlaying
            onClicked: media.player.togglePlaying()
        }
        BlockButton {
            kind: "quiet"; icon: "next"
            enabled: media.player !== null && media.player.canGoNext
            onClicked: media.player.next()
        }
    }
}
