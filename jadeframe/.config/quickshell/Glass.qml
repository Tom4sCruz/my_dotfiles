import QtQuick
import QtQuick.Effects

// Frosted glass: the part of `backdrop` under this item, blurred and cut to a rounded
// rectangle. ox/oy = this item's position in backdrop coordinates (given by the user:
// a mapped position would not follow anchors/layout changes on its own).
// Put a translucent Rectangle (the tint) on top of it.
Item {
    id: g
    required property Item backdrop
    property real ox: 0
    property real oy: 0
    property real radius: 0
    readonly property int m: 40          // extra backdrop around the shape, so the blur has no dark edges

    ShaderEffectSource {
        id: behind
        sourceItem: g.backdrop
        sourceRect: Qt.rect(g.ox - g.m, g.oy - g.m, g.width + 2 * g.m, g.height + 2 * g.m)
        visible: false
    }
    Item {
        anchors.fill: parent
        layer.enabled: true
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: mask
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1.0
        }
        MultiEffect {
            x: -g.m
            y: -g.m
            width: g.width + 2 * g.m
            height: g.height + 2 * g.m
            source: behind
            autoPaddingEnabled: false
            blurEnabled: true
            blur: 1.0
            blurMax: 48
            saturation: -0.1
        }
    }
    Item {
        id: mask
        anchors.fill: parent
        visible: false
        layer.enabled: true
        Rectangle { anchors.fill: parent; radius: g.radius; color: "black" }
    }
}
