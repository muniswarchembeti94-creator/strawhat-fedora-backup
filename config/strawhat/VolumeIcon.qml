import QtQuick

Canvas {
    id: root
    property real volume: 0.5      // 0..1
    property bool muted: false
    property color color: Theme.text

    implicitWidth: Theme.iconSize
    implicitHeight: Theme.iconSize

    onVolumeChanged: requestPaint()
    onMutedChanged: requestPaint()
    onColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.clearRect(0, 0, width, height);
        const w = width, h = height;
        ctx.fillStyle = color;
        ctx.beginPath();
        ctx.moveTo(w * 0.10, h * 0.38);
        ctx.lineTo(w * 0.28, h * 0.38);
        ctx.lineTo(w * 0.50, h * 0.18);
        ctx.lineTo(w * 0.50, h * 0.82);
        ctx.lineTo(w * 0.28, h * 0.62);
        ctx.lineTo(w * 0.10, h * 0.62);
        ctx.closePath();
        ctx.fill();

        ctx.lineWidth = Math.max(1.5, h / 12);
        ctx.lineCap = "round";
        ctx.strokeStyle = color;
        if (muted) {
            ctx.beginPath();
            ctx.moveTo(w * 0.64, h * 0.38); ctx.lineTo(w * 0.92, h * 0.62);
            ctx.moveTo(w * 0.92, h * 0.38); ctx.lineTo(w * 0.64, h * 0.62);
            ctx.stroke();
        } else {
            const waves = volume <= 0 ? 0 : (volume < 0.5 ? 1 : 2);
            for (let i = 0; i < waves; i++) {
                ctx.beginPath();
                ctx.arc(w * 0.50, h * 0.50, w * (0.22 + i * 0.18), -Math.PI / 4, Math.PI / 4, false);
                ctx.stroke();
            }
        }
    }
}
