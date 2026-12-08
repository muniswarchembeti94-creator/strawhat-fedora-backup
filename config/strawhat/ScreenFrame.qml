import QtQuick
import QtQuick.Shapes

// The rail and the thin edges of the screen as ONE shape: the whole screen minus a rounded
// "hole" where the application windows live. Filled with the theme background, so it
// follows the wallpaper engine.
Shape {
    id: root

    property real railW: 64            // width of the rail on the left
    property real edge: 7              // thickness of the frame on the other three sides
    property real radius: 24           // corner radius of the hole
    property color fillColor: Theme.background

    preferredRendererType: Shape.CurveRenderer

    readonly property real hx: railW
    readonly property real hy: edge
    readonly property real hw: Math.max(0, width - railW - edge)
    readonly property real hh: Math.max(0, height - edge * 2)
    readonly property real r: Math.max(0, Math.min(radius, hw / 2, hh / 2))

    ShapePath {
        fillColor: root.fillColor
        strokeWidth: -1
        fillRule: ShapePath.OddEvenFill

        // whole screen
        startX: 0; startY: 0
        PathLine { x: root.width; y: 0 }
        PathLine { x: root.width; y: root.height }
        PathLine { x: 0; y: root.height }
        PathLine { x: 0; y: 0 }

        // the hole
        PathMove { x: root.hx + root.r; y: root.hy }
        PathLine { x: root.hx + root.hw - root.r; y: root.hy }
        PathArc { x: root.hx + root.hw; y: root.hy + root.r; radiusX: root.r; radiusY: root.r; direction: PathArc.Clockwise }
        PathLine { x: root.hx + root.hw; y: root.hy + root.hh - root.r }
        PathArc { x: root.hx + root.hw - root.r; y: root.hy + root.hh; radiusX: root.r; radiusY: root.r; direction: PathArc.Clockwise }
        PathLine { x: root.hx + root.r; y: root.hy + root.hh }
        PathArc { x: root.hx; y: root.hy + root.hh - root.r; radiusX: root.r; radiusY: root.r; direction: PathArc.Clockwise }
        PathLine { x: root.hx; y: root.hy + root.r }
        PathArc { x: root.hx + root.r; y: root.hy; radiusX: root.r; radiusY: root.r; direction: PathArc.Clockwise }
    }
}
