import QtQuick

// Vertical slider with an on/off button joined underneath (same style as the
// wifi/bluetooth button+panel pairs): e.g. volume + mute, night light + on/off.
Column {
    id: pair
    property alias value: slider.value
    property alias fillColor: slider.fillColor
    readonly property alias pressed: slider.pressed
    property string icon: ""             // shown on the button
    property bool on: false
    property alias onColor: button.onColor       // button fill while on
    property alias onFg: button.onFg             // button icon color while on
    property bool available: true
    signal moved(real v)
    signal toggled()
    spacing: 3

    VSlider {
        id: slider
        width: pair.width
        height: pair.height - button.height - pair.spacing
        joinedBottom: true
        enabled: pair.available
        onMoved: v => pair.moved(v)
    }
    SquareButton {
        id: button
        width: pair.width
        height: pair.width
        topLeftRadius: 0
        topRightRadius: 0
        icon: pair.icon
        on: pair.on
        available: pair.available
        onClicked: pair.toggled()
    }
}
