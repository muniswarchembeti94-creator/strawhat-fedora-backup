pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Finds out which wallpaper is set. Priority: Config.wallpaperPath, then a state file
// that is only read (never written), so it works while another shell manages wallpapers.
Singleton {
    id: root

    property string home: ""
    property string fromState: ""
    readonly property string path: Config.wallpaperPath !== "" ? Config.wallpaperPath : root.fromState

    onPathChanged: console.log("strawhat: wallpaper =", root.path === "" ? "(none found)" : root.path)

    function parse(text) {
        try {
            const j = JSON.parse(text);
            const img = /\.(jpe?g|png|webp|bmp|gif|avif|jxl)$/i;
            if (typeof j.wallpaperPath === "string" && img.test(j.wallpaperPath))
                return j.wallpaperPath;
            // otherwise: first image path under any key that mentions "wallpaper", at any depth
            const found = [];
            const walk = (v, key) => {
                if (typeof v === "string") {
                    if (/wallpaper/i.test(key) && img.test(v)) found.push(v);
                } else if (v && typeof v === "object") {
                    for (const k in v) walk(v[k], /wallpaper/i.test(key) ? key : k);
                }
            };
            walk(j, "");
            if (found.length > 0) return found[0];
        } catch (e) {}
        return "";
    }

    Process {
        running: true
        command: ["printenv", "HOME"]
        stdout: StdioCollector {
            id: homeOut
            onStreamFinished: {
                root.home = homeOut.text.trim();
                console.log("strawhat: reading wallpaper state from", state.path);
            }
        }
    }

    FileView {
        id: state
        path: (root.home !== "" && Config.wallpaperStateFile !== "")
              ? root.home + "/" + Config.wallpaperStateFile : ""
        watchChanges: true
        onFileChanged: this.reload()
        onLoaded: {
            root.fromState = root.parse(state.text());
            if (root.fromState === "")
                console.log("strawhat: no wallpaper path found in", state.path);
        }
    }
}
