import QtQuick

// Reads the current wallpaper at very low resolution and turns it into the bar palette.
// Backgrounds take the tint of the wallpaper's dark areas; the accent comes from its
// main colour. Muted wallpapers give muted colours. Only works when the wallpaper changes.
Item {
    id: root
    width: 64
    height: 36
    opacity: 0

    readonly property string src: WallpaperSource.path
    readonly property string url: src !== "" ? encodeURI("file://" + src) : ""
    property string loaded: ""

    onUrlChanged: root.load()
    Component.onCompleted: root.load()

    function load() {
        if (!Config.autoTheme) {
            Palette.reset();
            return;
        }
        if (root.url === "") return;
        if (root.loaded !== "") canvas.unloadImage(root.loaded);
        root.loaded = root.url;
        canvas.loadImage(root.url);
    }

    function analyse(px, count) {
        const B = 36;                                   // hue buckets of 10 degrees
        const wt = new Array(B).fill(0), sat = new Array(B).fill(0);
        const hx = new Array(B).fill(0), hy = new Array(B).fill(0);
        let total = 0;
        let dkx = 0, dky = 0, dkSat = 0, dkN = 0;       // dark pixels: tint for the backgrounds

        for (let i = 0; i < count; i++) {
            const o = i * 4;
            if (px[o + 3] < 200) continue;
            const r = px[o] / 255, g = px[o + 1] / 255, b = px[o + 2] / 255;
            const mx = Math.max(r, g, b), mn = Math.min(r, g, b);
            const d = mx - mn, l = (mx + mn) / 2;
            if (d < 0.02) continue;
            const s = d / (1 - Math.abs(2 * l - 1));
            let h;
            if (mx === r) h = ((g - b) / d + 6) % 6;
            else if (mx === g) h = (b - r) / d + 2;
            else h = (r - g) / d + 4;
            h *= 60;

            if (l >= 0.05 && l <= 0.30) {
                dkx += Math.cos(h * Math.PI / 180);
                dky += Math.sin(h * Math.PI / 180);
                dkSat += s;
                dkN++;
            }

            if (l < 0.14 || l > 0.9 || s < 0.2) continue;   // ignore near-black, near-white, grey
            const w = s * (1 - Math.abs(2 * l - 1));        // favour vivid, mid-light pixels
            const k = Math.floor(h / 10) % B;
            wt[k] += w;
            sat[k] += s * w;
            hx[k] += Math.cos(h * Math.PI / 180) * w;
            hy[k] += Math.sin(h * Math.PI / 180) * w;
            total += w;
        }

        if (total < 3) {                                    // grey wallpaper: keep the default colours
            Palette.reset();
            return;
        }

        const win = k => {
            const a = (k + B - 1) % B, c = (k + 1) % B;
            return { w: wt[a] + wt[k] + wt[c], s: sat[a] + sat[k] + sat[c],
                     x: hx[a] + hx[k] + hx[c], y: hy[a] + hy[k] + hy[c] };
        };

        let best = 0, bw = -1;
        for (let k = 0; k < B; k++) {
            const v = win(k).w;
            if (v > bw) { bw = v; best = k; }
        }
        let second = -1, sw = 0;
        for (let k = 0; k < B; k++) {
            const dist = Math.min((k - best + B) % B, (best - k + B) % B);
            if (dist < 5) continue;
            const v = win(k).w;
            if (v > sw) { sw = v; second = k; }
        }

        const clamp = (v, lo, hi) => Math.max(lo, Math.min(hi, v));
        const toHue = p => (Math.atan2(p.y, p.x) * 180 / Math.PI + 360) % 360;
        const p1 = win(best);
        const hue1 = toHue(p1), sat1 = p1.s / p1.w;
        const s1 = clamp(sat1, 0.28, 0.82);
        const accentL = s1 >= 0.5 ? 0.62 : 0.62 + (0.5 - s1) * 0.5;   // muted colours get lighter

        let bgHue = hue1, bgSat = 0.2;
        if (dkN > 20) {
            bgHue = (Math.atan2(dky, dkx) * 180 / Math.PI + 360) % 360;
            bgSat = clamp(dkSat / dkN, 0.14, 0.32);
        }

        let hue2, accent2;
        if (second >= 0 && sw > bw * 0.25) {
            const p2 = win(second);
            hue2 = toHue(p2);
            accent2 = Qt.hsla(hue2 / 360, clamp(p2.s / p2.w, 0.4, 0.75), 0.50, 1);
        } else {
            hue2 = bgHue;                                   // no second colour: tint of the dark hue
            accent2 = Qt.hsla(bgHue / 360, clamp(bgSat + 0.1, 0.2, 0.4), 0.62, 1);
        }

        const bh = bgHue / 360, h1 = hue1 / 360, h2 = hue2 / 360;
        Palette.apply({
            accent: Qt.hsla(h1, s1, accentL, 1),
            accent2: accent2,
            bg: Qt.hsla(bh, bgSat * 0.9, 0.085, 1),
            surface: Qt.hsla(bh, bgSat * 0.85, 0.115, 1),
            elevated: Qt.hsla(bh, bgSat * 0.8, 0.15, 1),
            high: Qt.hsla(bh, bgSat * 0.8, 0.19, 1),
            highest: Qt.hsla(bh, bgSat * 0.8, 0.23, 1),
            outline: Qt.hsla(h2, 0.30, 0.28, 1),
            container2: Qt.hsla(h2, 0.30, 0.18, 1),
            text: Qt.hsla(h1, 0.30, 0.90, 1),
            textDim: Qt.hsla(h1, 0.18, 0.72, 1)
        });
        console.log("strawhat: palette from wallpaper: accent hue", Math.round(hue1),
                    "sat", sat1.toFixed(2), "| background hue", Math.round(bgHue));
    }

    Canvas {
        id: canvas
        width: 64
        height: 36
        renderTarget: Canvas.Image
        onImageLoaded: requestPaint()
        onPaint: {
            if (root.loaded === "" || !isImageLoaded(root.loaded)) return;
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.drawImage(root.loaded, 0, 0, width, height);
            const px = ctx.getImageData(0, 0, width, height).data;
            root.analyse(px, width * height);
            unloadImage(root.loaded);
        }
    }
}
