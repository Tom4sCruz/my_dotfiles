import QtQuick

// Movement / size animation shared by the panels attached to the frame
// (caelestia's expressive spatial curve: quick, slight overshoot, settles).
// Use as `Behavior on x { Anim {} }`; set `effects: true` for fades.
NumberAnimation {
    property bool effects: false
    duration: effects ? Theme.animEffects : Theme.animSpatial
    easing.type: Easing.BezierSpline
    easing.bezierCurve: effects ? Theme.curveEffects : Theme.curveSpatial
}
