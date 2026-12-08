pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property int cpuPercent: 0
    property int ramPercent: 0
    property real lastIdle: 0
    property real lastTotal: 0

    FileView { id: stat; path: "/proc/stat" }
    FileView { id: meminfo; path: "/proc/meminfo" }

    function sample() {
        const m = stat.text().match(/^cpu\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)/);
        if (m) {
            const v = m.slice(1).map(Number);
            const idle = v[3] + v[4];
            const cpuTotal = v.reduce((a, b) => a + b, 0);
            const delta = cpuTotal - root.lastTotal;
            if (root.lastTotal > 0 && delta > 0)
                root.cpuPercent = Math.round(100 * (1 - (idle - root.lastIdle) / delta));
            root.lastIdle = idle;
            root.lastTotal = cpuTotal;
        }

        const t = meminfo.text();
        const memTotal = parseInt(t.match(/MemTotal:\s+(\d+)/)?.[1] ?? "0");
        const memAvail = parseInt(t.match(/MemAvailable:\s+(\d+)/)?.[1] ?? "0");
        if (memTotal > 0)
            root.ramPercent = Math.round(100 * (memTotal - memAvail) / memTotal);

        stat.reload();
        meminfo.reload();
    }

    Timer {
        interval: Config.statsIntervalMs
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.sample()
    }
}
