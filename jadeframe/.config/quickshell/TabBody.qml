import QtQuick
import QtQuick.Shapes

// The drawing of a black tab hanging from the top or bottom frame border (used by
// BorderTab, which wraps it in its own window, and by the power menu, which draws
// it inside its full-screen window). It joins the border with concave curves and
// has rounded corners on its far side. Opening slides the whole tab out from under
// the border (one value, `progress`, with a slight overshoot), so it looks like it
// pushes through the frame; closing slides it back in.
// The body is filled from the screen edge, so a fullscreen window (which hides the
// frame) leaves no gap; the joints then move to the screen edge too.
// Fills its parent-given size: give it at least  max(bodyW, animW) + 2 * r  wide and
// frameBorder + max(bodyH, animH) + some overshoot room tall, against the edge.
// Put the content inside it as children; the tab sizes itself to them.
//   edge: "top" | "bottom"
Item {
    id: tab
    property string edge: "top"
    property bool open: false
    property int padding: Theme.padding              // space around the content
    property bool easeResize: true                   // ease the body when the content resizes (off if the content animates itself)
    property var screen: null                        // for the fullscreen check
    default property alias content: body.data
    // the part of the tab that is out (it moves and resizes itself, so a mask
    // `Region { item: revealed }` follows the slide; a mask on the content doesn't,
    // since the content only moves with its parents)
    readonly property alias revealed: clipper

    readonly property bool atTop: edge === "top"
    readonly property int r: Theme.radius
    readonly property real bodyW: body.childrenRect.width + 2 * padding
    readonly property real bodyH: Math.max(2 * r, body.childrenRect.height + 2 * padding)

    // 0 = hidden under the border, 1 = fully out (overshoots a little on the way)
    property real progress: open ? 1 : 0
    Behavior on progress { Anim {} }

    // border thickness where the tab attaches: 0 while a fullscreen window hides the frame
    property real fsProg: Fullscreen.on(screen) ? 1 : 0
    Behavior on fsProg { Anim {} }
    readonly property real t: Theme.frameBorder * (1 - fsProg)

    // body size, eased when the content resizes while open (snaps while closed)
    property real animW: bodyW
    property real animH: bodyH
    Behavior on animW { enabled: tab.easeResize && tab.open && tab.progress >= 1; Anim {} }
    Behavior on animH { enabled: tab.easeResize && tab.open && tab.progress >= 1; Anim {} }

    // revealed depth past the border's inner edge; the span is always the full width
    readonly property real curD: Math.max(0, animH * progress)
    // radius along the depth axis shrinks while there's little depth (elliptical corners)
    readonly property real rd: Math.min(r, curD / 2)

    // drawn for the top edge; flipped vertically for the bottom edge
    Shape {
        id: shape
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        transform: Scale { origin.y: tab.height / 2; yScale: tab.atTop ? 1 : -1 }
        readonly property real l: (tab.width - tab.animW) / 2    // body left
        readonly property real rt: l + tab.animW                 // body right
        readonly property real t: tab.t                          // border's inner edge (joints)
        readonly property real b: t + tab.curD                   // body far edge
        readonly property real r: tab.r                          // along the edge
        readonly property real rd: tab.rd                        // along the depth

        ShapePath {
            strokeWidth: -1
            fillColor: Theme.bg
            // from the screen edge: over the border it's the same black, and with
            // the frame hidden (fullscreen) there's no gap above the tab
            startX: shape.l - shape.r; startY: 0
            PathLine { x: shape.l - shape.r; y: shape.t }
            // left joint (concave), left side, far-left corner
            PathArc { x: shape.l; y: shape.t + shape.rd; radiusX: shape.r; radiusY: shape.rd }
            PathLine { x: shape.l; y: shape.b - shape.rd }
            PathArc { x: shape.l + shape.r; y: shape.b; radiusX: shape.r; radiusY: shape.rd; direction: PathArc.Counterclockwise }
            // far edge, far-right corner, right side, right joint (concave)
            PathLine { x: shape.rt - shape.r; y: shape.b }
            PathArc { x: shape.rt; y: shape.b - shape.rd; radiusX: shape.r; radiusY: shape.rd; direction: PathArc.Counterclockwise }
            PathLine { x: shape.rt; y: shape.t + shape.rd }
            PathArc { x: shape.rt + shape.r; y: shape.t; radiusX: shape.r; radiusY: shape.rd }
            PathLine { x: shape.rt + shape.r; y: 0 }
            PathLine { x: shape.l - shape.r; y: 0 }
        }
    }

    // the revealed part of the body; the content rides its far edge, coming out
    // from under the border with it
    Item {
        id: clipper
        x: shape.l
        width: tab.animW
        height: tab.curD
        y: tab.atTop ? tab.t : tab.height - tab.t - tab.curD
        clip: true

        Item {
            id: body
            // resting place (against the border), pushed back by what isn't out yet
            readonly property real hidden: tab.animH - tab.curD
            x: (tab.animW - tab.bodyW) / 2 + tab.padding
            y: (tab.atTop ? tab.t + tab.padding - hidden
                          : tab.height - tab.t - tab.bodyH + tab.padding + hidden) - clipper.y
            width: childrenRect.width
            height: childrenRect.height
        }
    }
}
