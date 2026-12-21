import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland

// Overlay that looks like an extension of the sidebar: flush against its right
// edge, vertically centered on the item that opened it (kept inside the frame),
// rounded on the right, with concave curves above and below where it meets the
// sidebar (same curve as the frame corners). Opening slides the whole panel out
// from under the sidebar (one value, `progress`, with a slight overshoot), so it
// looks like it pushes through the bar; closing slides it back in.
// Content is (re)created each time it opens. Closes ~300 ms after the cursor
// is neither on the bar item nor on the overlay.
PanelWindow {
    id: pop
    required property Item target
    property bool targetHovered: false
    property bool open: false
    property Component content
    property bool keyboard: false        // accept keyboard focus when clicked (text fields)
    property bool easeResize: true       // ease the body when the content resizes (off if the content animates itself)
    // content that animates its own width: keep the window at least this wide (content
    // width, without padding) so it isn't resized every frame, only the body drawn in it
    property real reserveW: 0
    readonly property Item loadedItem: loader.item
    readonly property bool hovered: hover.hovered

    readonly property int cut: Theme.radius   // height of the concave joints = corner radius
    readonly property int bodyW: loader.width + 2 * Theme.padding
    readonly property int bodyH: loader.height + 2 * Theme.padding

    screen: target.QsWindow.window ? target.QsWindow.window.screen : null
    anchors { top: true; left: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-overlay"
    WlrLayershell.keyboardFocus: keyboard ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    color: "transparent"
    readonly property int overshootPad: 32 + cut  // room for the overshoot past bodyW (+ a flare into the border)
    implicitWidth: Math.max(bodyW, animW, reserveW > 0 ? reserveW + 2 * Theme.padding : 0) + overshootPad
    implicitHeight: cut + Math.max(bodyH, animH) + cut
    visible: progress > 0
    mask: Region { item: hitArea }

    // 0 = hidden under the sidebar, 1 = fully out (overshoots a little on the way)
    property real progress: open ? 1 : 0
    Behavior on progress { Anim {} }

    // body size, eased when the content resizes while open (clock layers, wifi list...)
    property real animW: bodyW
    property real animH: bodyH
    Behavior on animW { enabled: pop.easeResize && pop.open && pop.progress >= 1; Anim {} }
    Behavior on animH { enabled: pop.easeResize && pop.open && pop.progress >= 1; Anim {} }

    // the animated body, in window coordinates: full height at its final place,
    // only its depth out of the bar changes
    readonly property real curD: Math.max(0, animW * progress)
    readonly property real curTop: cut
    readonly property real curBot: cut + animH
    readonly property real curRd: Math.min(Theme.radius, curD / 2)   // radius along the depth (elliptical)

    // vertical position: centered on the item, body kept between the frame borders
    property real targetCenter: 0
    margins.left: Theme.barWidth
    readonly property real wantTop: targetCenter - (cut + bodyH + cut) / 2
    readonly property real minTop: Theme.frameBorder - cut
    readonly property real maxTop: (screen ? screen.height : 0) - Theme.frameBorder - bodyH - cut
    margins.top: Math.round(Math.max(minTop, Math.min(maxTop, wantTop)))
    // body pushed against the top / bottom border: that right corner flares
    // outward into the border instead of rounding off
    readonly property bool dockTop: wantTop <= minTop
    readonly property bool dockBottom: wantTop >= maxTop

    // only start the leave-timer once the cursor has been on the item/overlay
    // (an overlay opened from a keybind/IPC shouldn't vanish instantly)
    property bool armed: false
    onOpenChanged: {
        armed = open && (targetHovered || hovered);
        if (open) targetCenter = target.mapToItem(null, 0, target.height / 2).y;
    }
    onTargetHoveredChanged: if (open && targetHovered) armed = true
    onHoveredChanged: if (open && hovered) armed = true
    readonly property bool cursorAway: open && armed && !targetHovered && !hovered
    onCursorAwayChanged: cursorAway ? leaveTimer.restart() : leaveTimer.stop()

    Timer {
        id: leaveTimer
        interval: 300
        onTriggered: if (pop.cursorAway) pop.open = false
    }

    // input only on the final panel (not the overshoot padding)
    Item { id: hitArea; width: pop.bodyW; height: pop.cut + pop.bodyH + pop.cut }

    Item {
        anchors.fill: parent
        HoverHandler { id: hover }

        Shape {
            id: shape
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            readonly property real d: pop.curD           // body depth (out of the bar)
            readonly property real r: pop.cut            // along the bar
            readonly property real rd: pop.curRd         // along the depth
            readonly property real t: pop.curTop         // body top
            readonly property real b: pop.curBot         // body bottom

            // fill: body with rounded right corners + the two concave joints
            // along the sidebar, same color as the bar. A right corner against a
            // border becomes a concave flare merging into that border (and the
            // joint there is skipped: it would be inside the border anyway).
            // SVG arcs: "A rx ry 0 0 sweep x y", sweep 1 = clockwise on screen.
            ShapePath {
                strokeWidth: -1
                fillColor: Theme.bg
                PathSvg {
                    path: {
                        const d = shape.d, r = shape.r, rd = shape.rd, t = shape.t, b = shape.b;
                        let p = `M 0 ${t - r}`;
                        if (pop.dockTop)
                            p += ` L ${d + r} ${t - r} L ${d + r} ${t} A ${r} ${r} 0 0 0 ${d} ${t + r}`;
                        else
                            p += ` A ${rd} ${r} 0 0 0 ${rd} ${t} L ${d - rd} ${t} A ${rd} ${r} 0 0 1 ${d} ${t + r}`;
                        p += ` L ${d} ${b - r}`;
                        if (pop.dockBottom)
                            p += ` A ${r} ${r} 0 0 0 ${d + r} ${b} L ${d + r} ${b + r} L 0 ${b + r}`;
                        else
                            p += ` A ${rd} ${r} 0 0 1 ${d - rd} ${b} L ${rd} ${b} A ${rd} ${r} 0 0 0 0 ${b + r}`;
                        return p + " Z";
                    }
                }
            }
        }

        // the revealed part of the body; the content rides its right edge,
        // coming out from under the sidebar with it
        Item {
            x: 0
            y: pop.curTop
            width: pop.curD
            height: Math.max(0, pop.curBot - pop.curTop)
            clip: true

            Loader {
                id: loader
                x: Theme.padding + pop.curD - pop.animW
                y: Theme.padding
                active: pop.open || pop.visible   // keep content during the close animation
                sourceComponent: pop.content
            }
        }
    }
}
