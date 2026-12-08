#!/bin/bash
conf="$HOME/.config/strawhat"
out="$conf/Palette.qml"
python3 - "$out" << 'PY'
import json, os, re, subprocess, sys
from pathlib import Path

out = Path(sys.argv[1])
home = Path.home()

def hex_ok(s):
    return isinstance(s, str) and re.fullmatch(r"#?[0-9A-Fa-f]{6}", s.strip()) is not None

def norm(s):
    s = s.strip()
    return s if s.startswith("#") else "#" + s

def darken(h, amt=0.45):
    h = norm(h)[1:]
    r, g, b = int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)
    r, g, b = (max(0, min(255, int(c * amt))) for c in (r, g, b))
    return f"#{r:02x}{g:02x}{b:02x}"

def take(v):
    if hex_ok(str(v)):
        return norm(str(v))
    if isinstance(v, dict):
        for key in ("dark", "default"):
            if key in v:
                got = take(v[key])
                if got:
                    return got
        if hex_ok(str(v.get("hex", ""))):
            return norm(str(v["hex"]))
    return None

def absorb(node, bag, dark_only=False):
    if isinstance(node, dict):
        if dark_only and "dark" in node and isinstance(node["dark"], dict) and any(take(x) for x in node["dark"].values()):
            absorb(node["dark"], bag)
            return
        for k, v in node.items():
            got = take(v)
            if got and k not in ("hex",):
                bag.setdefault(str(k), got)
            elif isinstance(v, (dict, list)):
                absorb(v, bag)
    elif isinstance(node, list):
        for v in node:
            absorb(v, bag)

def load_json(path):
    try:
        return json.loads(Path(path).read_text())
    except Exception:
        return None

bag = {}
for candidate in [
    home / ".cache/DankMaterialShell/dms-colors.json",
    home / ".local/state/DankMaterialShell/dms-colors.json",
]:
    data = load_json(candidate) if candidate.is_file() else None
    if not data:
        continue
    absorb(data, bag, dark_only=True)
    if bag.get("primary"):
        break

if not bag.get("primary"):
    for css in [home / ".config/gtk-4.0/dank-colors.css", home / ".config/gtk-3.0/dank-colors.css"]:
        if not css.is_file():
            continue
        for name, value in re.findall(r"@define-color\s+([A-Za-z0-9_]+)\s+(#[0-9A-Fa-f]{6})", css.read_text(errors="ignore")):
            bag.setdefault(name, value)
        if bag.get("primary"):
            break

def wallpaper():
    try:
        q = subprocess.check_output(["swww", "query"], text=True, stderr=subprocess.DEVNULL)
        m = re.search(r"image:\s*(\S+)", q)
        if m and Path(m.group(1)).is_file():
            return m.group(1)
    except Exception:
        pass
    for cmd in Path("/proc").glob("[0-9]*/cmdline"):
        try:
            raw = cmd.read_bytes().replace(b"\x00", b" ").decode(errors="ignore")
        except Exception:
            continue
        if not re.search(r"swaybg|mpvpaper|wpaperd|wbg", raw):
            continue
        m = re.search(r"(/[^ ]+\.(?:png|jpe?g|webp|bmp))", raw, re.I)
        if m and Path(m.group(1)).is_file():
            return m.group(1)
    for p in [home / ".config/DankMaterialShell/settings.json", home / ".local/state/DankMaterialShell/session.json"]:
        if not p.is_file():
            continue
        for m in re.findall(r"(/[^\"']+\.(?:png|jpe?g|webp))", p.read_text(errors="ignore"), re.I):
            if Path(m).is_file():
                return m
    return ""

if not bag.get("primary"):
    wall = wallpaper()
    if wall and subprocess.call(["bash", "-lc", "command -v matugen >/dev/null"]) == 0:
        try:
            raw = subprocess.check_output(["matugen", "image", wall, "--json", "hex", "--mode", "dark"], text=True, stderr=subprocess.DEVNULL)
            absorb(json.loads(raw), bag, dark_only=True)
        except Exception as e:
            print("matugen failed:", e, file=sys.stderr)

primary = bag.get("primary") or "#e4b15a"
surface = bag.get("surface_container") or bag.get("surface") or bag.get("background") or "#151210"
bg = darken(surface, 0.8)
high = bag.get("surface_container_high") or bag.get("surface_variant") or darken(primary, 0.38)
text = bag.get("on_surface") or bag.get("surfaceText") or "#f4ecdf"
text2 = bag.get("on_surface_variant") or "#d4c6ae"
on_primary = bag.get("on_primary") or bag.get("primaryText") or "#1a120c"
outline = bag.get("outline") or primary

qml = f"""pragma Singleton
import QtQuick
import Quickshell
Singleton {{
    readonly property color background: "{bg}"
    readonly property color surfaceHigh: "{high}"
    readonly property color gold: "{primary}"
    readonly property color textOnGold: "{on_primary}"
    readonly property color text: "{text}"
    readonly property color textSecondary: "{text2}"
    readonly property color outline: "{outline}"
}}
"""
old = out.read_text() if out.exists() else ""
if old != qml:
    out.write_text(qml)
    print("updated", primary, "on", bg)
else:
    print("unchanged")
PY
