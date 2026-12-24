import QtQuick

// Movement / size animation: quick start, soft landing, no overshoot.
// Use as `Behavior on x { Anim {} }`; set `effects: true` for fades.
NumberAnimation {
    property bool effects: false
    duration: effects ? Theme.animEffects : Theme.animSpatial
    easing.type: Easing.BezierSpline
    easing.bezierCurve: effects ? Theme.curveEffects : Theme.curveSpatial
}
