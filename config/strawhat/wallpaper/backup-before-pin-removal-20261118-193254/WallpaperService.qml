pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: root

  property list<string> wallpapers: []
  property var pinnedWallpapers: []
  property string currentWallpaper: ""
  property string backend: "swaybg"

  // Scan all supported wallpaper files (no 200-image limit)
  Process {
    id: scanner
    command: ["sh", "-c",
      'find "$HOME/wallpapers" -maxdepth 1 -type f \\( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" -o -iname "*.avif" \\) 2>/dev/null | sort -u'
    ]
    running: false

    stdout: SplitParser {
      onRead: data => {
        const path = data.trim();
        if (path !== "")
          root.wallpapers = [...root.wallpapers, path];
      }
    }
  }

  // Current wallpaper
  FileView {
    id: configFile
    path: Quickshell.env("HOME") + "/.config/strawhat/wallpaper.conf"

    onTextChanged: {
      const saved = configFile.text().trim();
      if (saved !== "")
        root.currentWallpaper = saved;
    }
  }

  // Persistent pinned wallpaper list
  FileView {
    id: pinsFile
    path: Quickshell.env("HOME") + "/.config/strawhat/pinned-wallpapers.json"
    watchChanges: true
    onFileChanged: this.reload()

    onTextChanged: {
      const raw = pinsFile.text().trim();

      try {
        const parsed = raw === "" ? [] : JSON.parse(raw);
        root.pinnedWallpapers = Array.isArray(parsed)
          ? parsed.filter(path => typeof path === "string")
          : [];
      } catch (e) {
        console.error("Failed to read pinned wallpapers:", e);
      }
    }
  }

  Component.onCompleted: {
    scanner.running = true;
  }

  function isPinned(path) {
    return pinnedWallpapers.indexOf(path) !== -1;
  }

  function togglePinned(path) {
    let next = [...pinnedWallpapers];
    const index = next.indexOf(path);

    if (index === -1)
      next.push(path);
    else
      next.splice(index, 1);

    pinnedWallpapers = next;
    pinsFile.setText(JSON.stringify(next, null, 2) + "\n");
  }

  function rescan() {
    wallpapers = [];
    scanner.running = true;
  }

  function setWallpaper(path) {
    currentWallpaper = path;

    setProcess.command = [
      "sh", "-c",
      "pkill -x swaybg 2>/dev/null || true; swaybg -i \"$1\" -m fill >/dev/null 2>&1 &",
      "sh", path
    ];
    setProcess.running = true;

    saveProcess.command = [
      "sh", "-c",
      'mkdir -p "$HOME/.config/strawhat"; printf "%s" "$1" > "$HOME/.config/strawhat/wallpaper.conf"',
      "sh", path
    ];
    saveProcess.running = true;
  }

  Process {
    id: setProcess
    command: []
    running: false
  }

  Process {
    id: saveProcess
    command: []
    running: false
  }
}
