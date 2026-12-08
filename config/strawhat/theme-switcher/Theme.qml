pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property int currentIndex: 0
    property int previewIndex: -1
    property bool wallpaperFeatureEnabled: true
    property bool wallpaperMode: false
    property var wallpaperTheme: ({})
    property string configFormat: "conf" // "conf" or "lua" — which hyprland.* is active
    property bool themesReady: false

    function tryLoadTheme() {
        if (root.themesReady)
            loadProc.running = true;
    }
    readonly property var current: {
        if (previewIndex >= 0 && previewIndex < themes.length)
            return themes[previewIndex];
        if (wallpaperMode && wallpaperTheme && wallpaperTheme.bgBase)
            return wallpaperTheme;
        return themes[currentIndex];
    }
    readonly property int count: themes.length
    readonly property string currentName: current.name
    readonly property string currentFamily: current.family
    readonly property bool isDark: !isLightColor(current.bgBase)

    function isLightColor(hex) {
        hex = hex.toString().replace("#", "");
        var r = parseInt(hex.substr(0, 2), 16);
        var g = parseInt(hex.substr(2, 2), 16);
        var b = parseInt(hex.substr(4, 2), 16);
        return (0.299 * r + 0.587 * g + 0.114 * b) / 255 > 0.5;
    }

    function applySystemColorScheme(dark) {
        colorSchemeProc.command = ["gsettings", "set",
            "org.gnome.desktop.interface", "color-scheme",
            dark ? "prefer-dark" : "prefer-light"];
        colorSchemeProc.running = true;
    }

    // Reactive color properties — same API as before
    readonly property color bgBase:       current.bgBase
    readonly property color bgSurface:    current.bgSurface
    readonly property color bgHover:      current.bgHover
    readonly property color bgSelected:   current.bgSelected
    readonly property color bgBorder:     current.bgBorder
    readonly property color bgOverlay:    "#88000000"

    readonly property color textPrimary:   current.textPrimary
    readonly property color textSecondary: current.textSecondary
    readonly property color textMuted:     current.textMuted

    readonly property color accentPrimary: current.accentPrimary
    readonly property color accentCyan:    current.accentCyan
    readonly property color accentGreen:   current.accentGreen
    readonly property color accentOrange:  current.accentOrange
    readonly property color accentRed:     current.accentRed

    // Semantic aliases
    readonly property color urgencyLow:      textMuted
    readonly property color urgencyNormal:   accentPrimary
    readonly property color urgencyCritical: accentRed
    readonly property color batteryGood:     accentGreen
    readonly property color batteryWarning:  accentOrange
    readonly property color batteryCritical: accentRed

    function hexToRgba(hex) {
        return "rgba(" + hex.toString().replace("#", "") + "ff)";
    }


    function applyTheme(t) {
        applyGhosttyTheme(t);
        applyKittyTheme(t);
        applyRofiTheme(t);
        applySystemColorScheme(!isLightColor(t.bgBase));
    }

    function applyRofiTheme(t) {
        var config = [
            "* {",
            "    cream: " + t.accentPrimary + ";",
            "    ivory: " + t.textPrimary + ";",
            "    muted: " + t.textMuted + ";",
            "    outline: " + t.bgBorder + "38;",
            "    glass: " + t.bgBase + "FF;",
            "    card: " + t.bgBase + "FF;",
            "    sel-bg: " + t.accentPrimary + "55;",
            "}"
        ].join("\n");

        rofiProc.command = [
            "sh", "-c",
            'mkdir -p "$HOME/.config/rofi"; printf "%s\\n" "$1" > "$HOME/.config/rofi/strawhat-dynamic.rasi"',
            "sh", config
        ];
        rofiProc.running = true;
    }

    function setTheme(index) {
        if (index >= 0 && index < themes.length) {
            wallpaperMode = false;
            currentIndex = index;
            saveProc.command = ["sh", "-c", 'printf "%s" "$1" > "$HOME/.config/strawhat/theme.conf"', "sh", String(index)];
            saveProc.running = true;
            applyTheme(themes[index]);
        }
    }

    function setWallpaperMode(applyCurrentTheme = true) {
        if (!wallpaperFeatureEnabled)
            return;
        wallpaperMode = true;
        saveProc.command = ["sh", "-c", 'printf "%s" wallpaper > "$HOME/.config/strawhat/theme.conf"'];
        saveProc.running = true;
        if (applyCurrentTheme && wallpaperTheme && wallpaperTheme.bgBase)
            applyTheme(wallpaperTheme);
    }

    // Regenerate the wallpaper palette from a given image, then switch to wallpaper
    // mode. set.sh writes wallpaper-theme.json, which the FileView below live-reloads
    // and applies. Without an image this is equivalent to setWallpaperMode().
    function setWallpaperFromImage(img) {
        if (!wallpaperFeatureEnabled)
            return;
        if (img && img.length > 0) {
            generateProc.command = [
                "/usr/bin/python3",
                Quickshell.env("HOME") + "/Projects/strawhat-color-engine/tools/generate_live_theme.py",
                img,
                Quickshell.env("HOME") + "/.config/strawhat/theme-switcher/wallpaper-theme.json"
            ];
            generateProc.running = true;
        }
        setWallpaperMode(false);
    }

    function applyGhosttyTheme(t) {
        var ghosttyBg = t.bgBase;
        if (/^#[0-9a-fA-F]{6}$/.test(t.bgBase)) {
            var r = parseInt(t.bgBase.slice(1, 3), 16);
            var g = parseInt(t.bgBase.slice(3, 5), 16);
            var b = parseInt(t.bgBase.slice(5, 7), 16);
            if (Math.max(r, g, b) < 100) {
                ghosttyBg = "#" + [r + 5, g + 3, b + 2]
                    .map(v => Math.min(255, v).toString(16).padStart(2, "0"))
                    .join("");
            }
        }

        var config = [
            "background = " + ghosttyBg,
            "foreground = " + t.textPrimary,
            "cursor-color = " + t.accentPrimary,
            "cursor-text = " + ghosttyBg,
            "selection-background = " + t.bgSelected,
            "selection-foreground = " + t.textPrimary,
            "palette = 0=" + t.bgSurface,
            "palette = 1=" + t.accentRed,
            "palette = 2=" + t.accentGreen,
            "palette = 3=" + t.accentOrange,
            "palette = 4=" + t.accentPrimary,
            "palette = 5=" + t.accentPrimary,
            "palette = 6=" + t.accentCyan,
            "palette = 7=" + t.textSecondary,
            "palette = 8=" + t.textMuted,
            "palette = 9=" + t.accentRed,
            "palette = 10=" + t.accentGreen,
            "palette = 11=" + t.accentOrange,
            "palette = 12=" + t.accentPrimary,
            "palette = 13=" + t.accentPrimary,
            "palette = 14=" + t.accentCyan,
            "palette = 15=" + t.textPrimary
        ].join("\n");

        ghosttyProc.command = [
            "sh", "-c",
            'mkdir -p "$HOME/.config/ghostty" && printf "%s\\n" "$1" > "$HOME/.config/ghostty/strawhat-dynamic.ghostty" && pkill -USR2 -x ghostty 2>/dev/null || true',
            "sh", config
        ];
        ghosttyProc.running = true;
    }


    function applyKittyTheme(t) {
        var colors = [
            "background " + t.bgBase,
            "foreground " + t.textPrimary,
            "cursor " + t.accentPrimary,
            "cursor_text_color " + t.bgBase,
            "selection_background " + t.bgSelected,
            "selection_foreground " + t.textPrimary,
            "url_color " + t.accentCyan,
            "color0 " + t.bgSurface,
            "color1 " + t.accentRed,
            "color2 " + t.accentGreen,
            "color3 " + t.accentOrange,
            "color4 " + t.accentPrimary,
            "color5 " + t.accentCyan,
            "color6 " + t.accentCyan,
            "color7 " + t.textSecondary,
            "color8 " + t.textMuted,
            "color9 " + t.accentRed,
            "color10 " + t.accentGreen,
            "color11 " + t.accentOrange,
            "color12 " + t.accentPrimary,
            "color13 " + t.accentCyan,
            "color14 " + t.accentCyan,
            "color15 " + t.textPrimary,
            "active_border_color " + t.accentPrimary,
            "inactive_border_color " + t.bgBorder
        ].join("\n");

        kittyProc.command = [
            "sh", "-c",
            'mkdir -p "$HOME/.config/kitty"; printf "%s\\n" "$1" > "$HOME/.config/kitty/current-theme.conf"; pkill -USR1 -x kitty >/dev/null 2>&1 || true',
            "sh", colors
        ];
        kittyProc.running = true;
    }

    Process { id: saveProc; running: false }
    Process { id: generateProc; running: false }
    Process { id: ghosttyProc; running: false }
    Process { id: kittyProc; running: false }
    Process { id: rofiProc; running: false }
    Process { id: colorSchemeProc; running: false }
Process {
        id: loadProc
        command: ["sh", "-c", "cat $HOME/.config/strawhat/theme.conf 2>/dev/null"]
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                const raw = text.trim();
                if (raw === "wallpaper" && root.wallpaperFeatureEnabled) {
                    root.wallpaperMode = true;
                    if (root.wallpaperTheme && root.wallpaperTheme.bgBase)
                        root.applyTheme(root.wallpaperTheme);
                    else
                        // wallpaper-theme.json missing/empty yet — show a visible
                        // default until a wallpaper hook regenerates it (the FileView
                        // re-applies once wallpaperTheme populates).
                        root.applyTheme(root.themes[0]);
                    return;
                }
                const idx = parseInt(raw);
                if (!isNaN(idx) && idx >= 0 && idx < root.themes.length) {
                    root.wallpaperMode = false;
                    root.currentIndex = idx;
                    root.applyTheme(root.themes[idx]);
                } else if (raw === "wallpaper") {
                    // Persisted wallpaper choice but the feature is disabled —
                    // fall back to the curated default.
                    root.wallpaperMode = false;
                    root.applyTheme(root.themes[root.currentIndex]);
                }
            }
        }
    }

    // Live-reloads the wallpaper-generated palette. When in wallpaper mode, a new
    // wallpaper (and a fresh wallpaper-theme.json) repaints the shell instantly.
    FileView {
        id: wallpaperThemeFile
        path: Quickshell.env("HOME") + "/.config/strawhat/theme-switcher/wallpaper-theme.json"
        watchChanges: true

        // True only for live, on-disk rewrites (set.sh executed) — not the initial
        // load at startup. A fresh palette means a new wallpaper was set, so we
        // switch the switcher into wallpaper mode rather than just repainting.
        property bool liveChange: false
        onFileChanged: { liveChange = true; reload(); }

        onTextChanged: {
            const raw = wallpaperThemeFile.text();
            if (!raw) return;
            try {
                root.wallpaperTheme = JSON.parse(raw);
                if (wallpaperThemeFile.liveChange && root.wallpaperTheme.bgBase)
                    root.setWallpaperMode();
                else if (root.wallpaperMode && root.wallpaperTheme.bgBase)
                    root.applyTheme(root.wallpaperTheme);
            } catch (e) {
                console.error("Failed to parse wallpaper-theme.json:", e);
            } finally {
                wallpaperThemeFile.liveChange = false;
            }
        }
    }

    FileView {
        id: themesFile
        path: Quickshell.env("HOME") + "/.config/strawhat/theme-switcher/themes.json"
        onTextChanged: {
            const raw = themesFile.text();
            if (!raw) return;
            try {
                root.themes = JSON.parse(raw);
                root.themesReady = true;
                root.tryLoadTheme();
            } catch (e) {
                console.error("Failed to parse themes.json:", e);
            }
        }
    }

    property var themes: [
        {
            name: "Night", family: "Tokyo Night",
            bgBase: "#1a1b26", bgSurface: "#24283b", bgHover: "#1e2235",
            bgSelected: "#283457", bgBorder: "#32364a",
            textPrimary: "#c0caf5", textSecondary: "#a9b1d6", textMuted: "#565f89",
            accentPrimary: "#7aa2f7", accentCyan: "#7dcfff",
            accentGreen: "#9ece6a", accentOrange: "#ff9e64", accentRed: "#f7768e"
        }
    ]
}
