import QtQuick
import Quickshell.Services.Mpris
import Quickshell.Io

// Music: bars that follow your speakers (PipeWire peak meter, no extra program),
// the track name, and prev / play-pause / next. Clicks go straight to the player.
Row {
    id: root
    spacing: 10

    // the player to show: one that is playing, else one with a track loaded, else the first
    readonly property var player: {
        const list = Mpris.players?.values ?? [];
        return list.find(p => p.isPlaying)
            ?? list.find(p => (p.trackTitle ?? "") !== "")
            ?? list[0] ?? null;
    }
    readonly property bool hasPlayer: player !== null
    readonly property bool playing: player?.isPlaying ?? false
    readonly property string title: player?.trackTitle ?? ""
    readonly property string artist: player?.trackArtist ?? ""
    readonly property bool active: true
    property bool heard: false

    onPlayerChanged: console.log("strawhat: music player =", player ? player.identity : "none")
    Component.onCompleted: console.log("strawhat: music widget loaded, players found:",
                                       (Mpris.players?.values ?? []).length)

    // Real-time CAVA frequency visualizer
    Process {
        id: cava
        running: true
        command: ["sh", "-c", "exec cava -p \"$HOME/.config/strawhat/cava.conf\""]

        stdout: SplitParser {
            onRead: data => {
                bars.values = data.split(";").filter(s => s !== "")
                                  .map(s => Math.min(1, Number(s) / 100));
            }
        }

        stderr: SplitParser {
            onRead: data => console.log("strawhat: cava says:", data)
        }

        onExited: (code, status) =>
            console.log("strawhat: cava stopped, exit code", code)

        onRunningChanged: if (!running) bars.values = []
    }

    CavaBars {
        id: bars
        anchors.verticalCenter: parent.verticalCenter
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, Config.mediaTextMaxWidth ?? 170)
        elide: Text.ElideRight
        text: root.title !== ""
              ? root.title + (root.artist !== "" ? " • " + root.artist : "")
              : (root.hasPlayer ? (root.player.identity ?? "Player") + " - nothing loaded"
                                : "Nothing playing")
        color: root.title !== "" ? Theme.text : Theme.textSecondary
        opacity: root.title !== "" ? 1.0 : 0.7
        font.pixelSize: Theme.fontSize
    }

    Row {
        anchors.verticalCenter: parent.verticalCenter
        visible: root.hasPlayer
        spacing: 8

        Glyph {
            anchors.verticalCenter: parent.verticalCenter
            width: 14; height: 14
            name: "prev"
            opacity: (root.player?.canGoPrevious ?? false) ? 1 : 0.35
            MouseArea {
                anchors.fill: parent
                anchors.margins: -4
                cursorShape: Qt.PointingHandCursor
                onClicked: if (root.player) root.player.previous()
            }
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 24; height: 24; radius: 12
            color: Theme.gold
            Glyph {
                anchors.centerIn: parent
                width: 14; height: 14
                name: root.playing ? "pause" : "play"
                color: Theme.textOnGold
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (!root.player) return;
                    if (root.playing) root.player.pause();
                    else root.player.play();
                }
            }
        }

        Glyph {
            anchors.verticalCenter: parent.verticalCenter
            width: 14; height: 14
            name: "next"
            opacity: (root.player?.canGoNext ?? false) ? 1 : 0.35
            MouseArea {
                anchors.fill: parent
                anchors.margins: -4
                cursorShape: Qt.PointingHandCursor
                onClicked: if (root.player) root.player.next()
            }
        }
    }
}
