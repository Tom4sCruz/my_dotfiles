import QtQuick
import QtQuick.Effects

// A soft dark shadow of `target`, drawn behind it. The target itself is NOT turned
// into a texture (a layer on text makes it blurry with colored fringes): this copies
// it into a hidden texture and draws only the blurred black copy.
// Declare it before the target (same parent) so it sits underneath.
Item {
    id: sh
    required property Item target
    property real strength: 0.55          // shadow opacity
    property real offset: 2               // px down

    x: target.x
    y: target.y + offset
    width: target.width
    height: target.height

    ShaderEffectSource {
        id: tex
        sourceItem: sh.target
        visible: false
    }
    MultiEffect {
        anchors.fill: parent
        source: tex
        brightness: -1.0                  // black, keeps the shape's alpha
        blurEnabled: true
        blur: 0.7
        blurMax: 24
        opacity: sh.strength
    }
}
