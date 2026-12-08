import QtQuick

// One small icon set, drawn on an 18x18 grid, so all icons share size and stroke
Canvas {
    id: root
    property string name: ""
    property color color: Theme.text

    implicitWidth: Theme.iconSize
    implicitHeight: Theme.iconSize

    onNameChanged: requestPaint()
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

    function cloud(ctx) {
        ctx.beginPath();
        ctx.moveTo(7.9, 11.3);  ctx.arc(5.2, 11.3, 2.7, 0, 2 * Math.PI, false);
        ctx.moveTo(12.7, 8.7);  ctx.arc(9, 8.7, 3.7, 0, 2 * Math.PI, false);
        ctx.moveTo(15.7, 11.3); ctx.arc(13, 11.3, 2.7, 0, 2 * Math.PI, false);
        ctx.rect(5.2, 11.3, 7.8, 2.7);
        ctx.fill();
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.clearRect(0, 0, width, height);
        ctx.save();
        ctx.scale(width / 18, height / 18);
        ctx.strokeStyle = color;
        ctx.fillStyle = color;
        ctx.lineWidth = 1.5;
        ctx.lineCap = "round";
        ctx.lineJoin = "round";

        switch (name) {
        case "cpu": {
            ctx.beginPath(); root.rr(ctx, 4.5, 4.5, 9, 9, 1.5); ctx.stroke();
            ctx.beginPath(); root.rr(ctx, 7.3, 7.3, 3.4, 3.4, 0.6); ctx.stroke();
            ctx.beginPath();
            for (const p of [7, 9, 11]) {
                ctx.moveTo(p, 2);    ctx.lineTo(p, 4.5);
                ctx.moveTo(p, 13.5); ctx.lineTo(p, 16);
                ctx.moveTo(2, p);    ctx.lineTo(4.5, p);
                ctx.moveTo(13.5, p); ctx.lineTo(16, p);
            }
            ctx.stroke();
            break;
        }
        case "ram": {
            ctx.beginPath(); root.rr(ctx, 2, 5, 14, 8, 1.5); ctx.stroke();
            ctx.beginPath();
            for (const p of [5, 9, 13]) { ctx.moveTo(p, 13); ctx.lineTo(p, 15.5); }
            ctx.stroke();
            ctx.fillRect(4.5, 7.5, 2.5, 3);
            ctx.fillRect(7.75, 7.5, 2.5, 3);
            ctx.fillRect(11, 7.5, 2.5, 3);
            break;
        }
        case "bell": {
            ctx.beginPath();
            ctx.moveTo(3.5, 12.5);
            ctx.bezierCurveTo(5, 11.5, 5.2, 10, 5.2, 8);
            ctx.bezierCurveTo(5.2, 5.5, 7, 4, 9, 4);
            ctx.bezierCurveTo(11, 4, 12.8, 5.5, 12.8, 8);
            ctx.bezierCurveTo(12.8, 10, 13, 11.5, 14.5, 12.5);
            ctx.closePath();
            ctx.stroke();
            ctx.beginPath(); ctx.moveTo(9, 2.5); ctx.lineTo(9, 4); ctx.stroke();
            ctx.beginPath(); ctx.arc(9, 14.6, 1.3, 0, Math.PI, false); ctx.stroke();
            break;
        }
        case "clipboard": {
            ctx.beginPath(); root.rr(ctx, 4, 3.5, 10, 12, 1.5); ctx.stroke();
            ctx.beginPath(); root.rr(ctx, 6.5, 2, 5, 3, 1); ctx.fill();
            ctx.beginPath();
            ctx.moveTo(6.5, 9);  ctx.lineTo(11.5, 9);
            ctx.moveTo(6.5, 12); ctx.lineTo(11.5, 12);
            ctx.stroke();
            break;
        }
        case "bluetooth": {
            ctx.beginPath();
            ctx.moveTo(5.5, 5.5);
            ctx.lineTo(12.5, 11.5);
            ctx.lineTo(9, 15);
            ctx.lineTo(9, 3);
            ctx.lineTo(12.5, 6.5);
            ctx.lineTo(5.5, 12.5);
            ctx.stroke();
            break;
        }
        case "prev": {
            ctx.fillRect(4, 4.5, 1.8, 9);
            ctx.beginPath(); ctx.moveTo(14, 4.5); ctx.lineTo(7, 9); ctx.lineTo(14, 13.5); ctx.closePath(); ctx.fill();
            break;
        }
        case "next": {
            ctx.fillRect(12.2, 4.5, 1.8, 9);
            ctx.beginPath(); ctx.moveTo(4, 4.5); ctx.lineTo(11, 9); ctx.lineTo(4, 13.5); ctx.closePath(); ctx.fill();
            break;
        }
        case "play": {
            ctx.beginPath(); ctx.moveTo(6, 4); ctx.lineTo(14, 9); ctx.lineTo(6, 14); ctx.closePath(); ctx.fill();
            break;
        }
        case "pause": {
            ctx.fillRect(5.5, 4.5, 2.6, 9);
            ctx.fillRect(9.9, 4.5, 2.6, 9);
            break;
        }
        case "sun": {
            ctx.beginPath(); ctx.arc(9, 9, 3, 0, 2 * Math.PI, false); ctx.stroke();
            ctx.beginPath();
            for (let i = 0; i < 8; i++) {
                const a = i * Math.PI / 4;
                ctx.moveTo(9 + 5 * Math.cos(a), 9 + 5 * Math.sin(a));
                ctx.lineTo(9 + 7 * Math.cos(a), 9 + 7 * Math.sin(a));
            }
            ctx.stroke();
            break;
        }
        case "moon": {
            ctx.beginPath();
            ctx.arc(9.5, 9, 4.6, 0.25 * Math.PI, 1.25 * Math.PI, false);
            ctx.lineWidth = 3.4;
            ctx.stroke();
            break;
        }
        case "cloud": {
            root.cloud(ctx);
            break;
        }
        case "rain": {
            ctx.save(); ctx.translate(0, -2); root.cloud(ctx); ctx.restore();
            ctx.beginPath();
            ctx.moveTo(6, 13.5);   ctx.lineTo(5, 16);
            ctx.moveTo(9.5, 13.5); ctx.lineTo(8.5, 16);
            ctx.moveTo(13, 13.5);  ctx.lineTo(12, 16);
            ctx.stroke();
            break;
        }
        case "snow": {
            ctx.save(); ctx.translate(0, -2); root.cloud(ctx); ctx.restore();
            for (const p of [[6, 14.8], [9, 16], [12, 14.8]]) {
                ctx.beginPath(); ctx.arc(p[0], p[1], 0.9, 0, 2 * Math.PI, false); ctx.fill();
            }
            break;
        }
        case "storm": {
            ctx.save(); ctx.translate(0, -2); root.cloud(ctx); ctx.restore();
            ctx.beginPath();
            ctx.moveTo(9.8, 12.5); ctx.lineTo(7.2, 15.2); ctx.lineTo(9, 15.2);
            ctx.lineTo(8.2, 17.4); ctx.lineTo(11, 14.4); ctx.lineTo(9.2, 14.4);
            ctx.closePath();
            ctx.fill();
            break;
        }
        }
        ctx.restore();
    }
}
