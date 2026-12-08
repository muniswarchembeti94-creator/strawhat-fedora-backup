#!/bin/bash
conf="$HOME/.config/strawhat"
state="$conf/.wall-sig"
theme="$conf/Theme.qml"
log="$conf/theme.log"
mkdir -p "$conf"

python3 - "$theme" "$state" << 'PY'
import re, subprocess, sys
from pathlib import Path

theme = Path(sys.argv[1])
state = Path(sys.argv[2])
home = Path.home()

def parse_ppm(data):
    if not data.startswith(b"P6"):
        return []
    i = 3
    tokens = []
    while len(tokens) < 3 and i < len(data):
        while i < len(data) and data[i] in b" \n\r\t":
            i += 1
        if i < len(data) and data[i] == 35:
            while i < len(data) and data[i] != 10:
                i += 1
            continue
        j = i
        while j < len(data) and data[j] not in b" \n\r\t":
            j += 1
        tokens.append(int(data[i:j]))
        i = j
    w, h, _maxv = tokens
    if i < len(data) and data[i] in b" \n\r\t":
        i += 1
    raw = data[i:i + w * h * 3]
    return [(raw[n], raw[n+1], raw[n+2]) for n in range(0, len(raw) - 2, 3)]

def pixels(path):
    for cmd in (["magick"], ["convert"]):
        try:
            data = subprocess.check_output(cmd + [path, "-resize", "32x32!", "-depth", "8", "ppm:-"], stderr=subprocess.DEVNULL)
            pix = parse_ppm(data)
            if pix:
                return pix
        except Exception:
            pass
    try:
        from PIL import Image
        im = Image.open(path).convert("RGB").resize((32, 32))
        return list(im.getdata())
    except Exception:
        return []

def wallpaper():
    hits = []
    try:
        q = subprocess.check_output(["swww", "query"], text=True, stderr=subprocess.DEVNULL)
        for m in re.findall(r"image:\s*(\S+)", q):
            if Path(m).is_file():
                hits.append(m)
    except Exception:
        pass
    for cmd in Path("/proc").glob("[0-9]*/cmdline"):
        try:
            raw = cmd.read_bytes().replace(b"\x00", b" ").decode(errors="ignore")
        except Exception:
            continue
        if not re.search(r"swaybg|swww|mpvpaper|wpaperd|wbg|hyprpaper|wall", raw, re.I):
            continue
        for m in re.findall(r"(/[^ \"']+\.(?:png|jpe?g|webp))", raw, re.I):
            if Path(m).is_file():
                hits.append(m)
    for p in [home/".config/DankMaterialShell/settings.json", home/".local/state/DankMaterialShell/session.json"]:
        if p.is_file():
            for m in re.findall(r"(/[^\"']+\.(?:png|jpe?g|webp))", p.read_text(errors="ignore"), re.I):
                if Path(m).is_file() and "icon" not in m:
                    hits.append(m)
    if hits:
        hits.sort(key=lambda m: Path(m).stat().st_mtime, reverse=True)
        return hits[0]
    newest = None
    for d in [home/"Pictures", home/".cache/DankMaterialShell", home/".local/share/backgrounds", home/".local/share/wallpapers"]:
        if not d.is_dir():
            continue
        for f in d.rglob("*"):
            if f.suffix.lower() in {".png", ".jpg", ".jpeg", ".webp"} and f.is_file():
                if newest is None or f.stat().st_mtime > newest.stat().st_mtime:
                    newest = f
    return str(newest) if newest else ""

def hx(c):
    return "#{:02x}{:02x}{:02x}".format(*c)

def darken(c, amt):
    return tuple(max(0, min(255, int(v * amt))) for v in c)

def lum(c):
    return 0.2126*c[0] + 0.7152*c[1] + 0.0722*c[2]

wall = wallpaper()
if not wall:
    print("no wallpaper found")
    raise SystemExit(0)
sig = wall + ":" + str(Path(wall).stat().st_mtime_ns)
if state.exists() and state.read_text().strip() == sig:
    print("same wallpaper")
    raise SystemExit(0)
pix = pixels(wall)
if not pix:
    print("could not read", wall)
    raise SystemExit(0)
n = len(pix)
avg = tuple(sum(p[i] for p in pix)//n for i in range(3))
best, score = avg, -1
for r,g,b in pix:
    mx, mn = max(r,g,b), min(r,g,b)
    if mx < 50:
        continue
    sat = (mx-mn)/255
    light = mx/255
    s = sat * (1 - abs(light - 0.62))
    if s > score:
        score, best = s, (r,g,b)
bg = darken(avg, 0.38)
high = tuple(min(255, int(bg[i]*0.65 + best[i]*0.35)) for i in range(3))
on_gold = (26, 18, 12) if lum(best) > 150 else (244, 236, 223)
text2 = tuple(min(255, int(bg[i]*0.25 + 210)) for i in range(3))
colors = {
    "auto-bg": hx(bg),
    "auto-high": hx(high),
    "auto-gold": hx(best),
    "auto-gold2": hx(best),
    "auto-ongold": hx(on_gold),
    "auto-text": "#f4ecdf",
    "auto-text2": hx(text2),
    "auto-outline": hx(best),
}
text = theme.read_text()
for mark, value in colors.items():
    text2s, nsub = re.subn(rf'("{mark}"\))|(#[0-9A-Fa-f]{{6}}" // {mark})', f'{value}" // {mark}', text, count=1)
    # line looks like: readonly property color background: "#16130f" // auto-bg
    text, nsub = re.subn(rf'#[0-9A-Fa-f]{{6}}"( // {mark})', value + r'"\1', text, count=1)
    if nsub != 1:
        print("missing mark", mark)
theme.write_text(text)
state.write_text(sig + "\n")
print("wallpaper", wall)
print("gold", colors["auto-gold"], "bg", colors["auto-bg"])
PY
