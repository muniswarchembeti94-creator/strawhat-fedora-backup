import QtQuick

// Vertical battery like the DMS bar: level fills from the bottom, bolt when charging
Canvas {
    id: root
    property real level: 1.0       // 0..1
    property bool charging: false
    property color color: Theme.text
    readonly property color fillColor: root.color

    implicitWidth: 12
    implicitHeight: Theme.iconSize

    onLevelChanged: requestPaint()
    onChargingChanged: requestPaint()
    onColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    function rr(ctx, x, y, w, h, r) {
        ctx.moveTo(x + r, y);
        ctx.lineTo(x + w - r, y);
        ctx.arc(x + w - r, y + r, r, -Math.PI / 2, 0, false);
        ctx.lineTo(x + w, y + h - r);
        ctx.arc(x + w - r, y + h - r, r, 0, Math.PI / 2, false);
        ctx.lineTo(x + r, y + h);
        ctx.arc(x + r, y + h - r, r, Math.PI / 2, Math.PI, false);
        ctx.lineTo(x, y + r);
        ctx.arc(x + r, y + r, r, Math.PI, 1.5 * Math.PI, false);
        ctx.closePath();
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.clearRect(0, 0, width, height);
        ctx.save();
        ctx.scale(width / 12, height / 18);
        const lvl = Math.min(1, Math.max(0, root.level));

        ctx.lineWidth = 1.3;
        ctx.strokeStyle = root.color;
        ctx.fillStyle = root.color;
        ctx.beginPath(); root.rr(ctx, 1, 3, 10, 14, 2); ctx.stroke();
        ctx.fillRect(4, 1.2, 4, 1.8);

        const fh = (14 - 3.6) * lvl;
        ctx.fillStyle = root.fillColor;
        ctx.fillRect(2.8, 17 - 1.8 - fh, 6.4, fh);

        if (root.charging) {
            ctx.fillStyle = Theme.background;
            ctx.beginPath();
            ctx.moveTo(6.8, 5.8); ctx.lineTo(3.8, 10.6); ctx.lineTo(5.8, 10.6);
            ctx.lineTo(5.2, 14.6); ctx.lineTo(8.4, 9.4); ctx.lineTo(6.4, 9.4);
            ctx.closePath();
            ctx.fill();
        }
        ctx.restore();
    }
}
