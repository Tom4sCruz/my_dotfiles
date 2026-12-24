import QtQuick
import QtQuick.Shapes
import "icons.js" as Icons

// One-stroke icon with square ends, drawn on a 24 px grid and scaled to `size`.
Item {
    id: root
    property string name: "box"
    property color color: "white"
    property real size: 20
    property real weight: 1.8
    implicitWidth: size; implicitHeight: size
    Shape {
        width: 24; height: 24
        scale: root.size / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: root.color; strokeWidth: root.weight; fillColor: "transparent"
            capStyle: ShapePath.SquareCap; joinStyle: ShapePath.MiterJoin
            PathSvg { path: Icons.path(root.name) }
        }
    }
}
