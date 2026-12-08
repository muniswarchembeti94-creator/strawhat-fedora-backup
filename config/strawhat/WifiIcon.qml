import QtQuick
Item {
    id: root
    property color color: Theme.gold
    property bool offline: false
    property int level: 3
    implicitWidth: Theme.iconSize
    implicitHeight: Theme.iconSize
    Canvas {
        id: pen
        anchors.fill: parent
        property color ink: root.offline
            ? Qt.rgba(root.color.r, root.color.g, root.color.b, 0.35)
            : root.color
        onInkChanged: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            ctx.strokeStyle = ink;
            ctx.fillStyle = ink;
            ctx.lineWidth = 1.7;
            ctx.lineCap = "round";
            const cx = width * 0.5;
            const cy = height * 0.74;
            ctx.beginPath();
            ctx.arc(cx, cy, 1.4, 0, Math.PI * 2);
            ctx.fill();
            const rings = Math.max(1, Math.min(3, root.level));
            for (let i = 1; i <= rings; i++) {
                ctx.beginPath();
                ctx.arc(cx, cy, width * (0.14 + i * 0.16), Math.PI * 1.16, Math.PI * 1.84);
                ctx.stroke();
            }
        }
    }
}
