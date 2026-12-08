import QtQuick
import QtQuick.Shapes

// Background of a popout.
//   attached: fused with the rail. Where it meets the rail wall it flares out with two concave
//             curves (fillets), so rail and panel read as a single piece.
//   detached: a floating rounded card, `gap` pixels away from the rail.
// Local x = 0 is `overlap` pixels INSIDE the rail, so no hairline can show at the join.
Item {
    id: root

    property real bodyW: 300
    property real bodyH: 200
    property real fillet: 18
    property real corner: 20
    property real overlap: 3
    property real gap: 10
    property bool attached: true
    property color fillColor: Theme.background
    property color edgeColor: Theme.barBorder

    readonly property real f: Math.min(fillet, bodyH / 2)
    readonly property real c: Math.min(corner, bodyW / 2, bodyH / 2)

    // where the content box sits inside this item
    readonly property real bodyX: attached ? overlap : overlap + gap
    readonly property real bodyY: attached ? f : 0

    width: bodyX + bodyW
    height: bodyH + (attached ? 2 * f : 0)

    Shape {
        anchors.fill: parent
        visible: root.attached
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: root.fillColor
            strokeWidth: -1

            startX: 0; startY: 0
            PathLine { x: root.overlap; y: 0 }
            // top fillet: wall -> top edge of the panel
            PathArc { x: root.overlap + root.f; y: root.f; radiusX: root.f; radiusY: root.f; direction: PathArc.Counterclockwise }
            PathLine { x: root.overlap + root.bodyW - root.c; y: root.f }
            PathArc { x: root.overlap + root.bodyW; y: root.f + root.c; radiusX: root.c; radiusY: root.c; direction: PathArc.Clockwise }
            PathLine { x: root.overlap + root.bodyW; y: root.f + root.bodyH - root.c }
            PathArc { x: root.overlap + root.bodyW - root.c; y: root.f + root.bodyH; radiusX: root.c; radiusY: root.c; direction: PathArc.Clockwise }
            PathLine { x: root.overlap + root.f; y: root.f + root.bodyH }
            // bottom fillet: bottom edge of the panel -> wall
            PathArc { x: root.overlap; y: root.bodyH + 2 * root.f; radiusX: root.f; radiusY: root.f; direction: PathArc.Counterclockwise }
            PathLine { x: 0; y: root.bodyH + 2 * root.f }
            PathLine { x: 0; y: 0 }
        }
    }

    Rectangle {
        visible: !root.attached
        x: root.bodyX
        y: 0
        width: root.bodyW
        height: root.bodyH
        radius: root.c
        color: root.fillColor
        border.width: 1
        border.color: root.edgeColor
    }
}
