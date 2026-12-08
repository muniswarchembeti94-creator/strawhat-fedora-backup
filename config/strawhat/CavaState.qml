// StrawHat vertical shell (stage 2)
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Audio bars for the rail: same cava command and parsing as Music.qml in the horizontal bar.
// Only starts when the vertical layout first reads `values`.
Singleton {
    id: root

    property var values: []

    Process {
        running: true
        command: ["sh", "-c", "exec cava -p \"$HOME/.config/strawhat/cava.conf\""]

        stdout: SplitParser {
            onRead: data => {
                root.values = data.split(";").filter(s => s !== "")
                                  .map(s => Math.min(1, Number(s) / 100));
            }
        }

        stderr: SplitParser {
            onRead: data => console.log("strawhat: cava says:", data)
        }

        onRunningChanged: if (!running) root.values = []
    }
}
