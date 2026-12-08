import QtQuick
import Quickshell.Io
import Quickshell.Services.Mpris

// Music: always visible. Cava bars react to any sound; the track and controls appear
// when a media player is found, otherwise it says "Nothing playing".
Row {
    id: root
    spacing: 10

    // true  = cava always runs, so the bars react to any sound (a little background work)
    // false = cava runs only while a media player is playing
    property bool cavaAlways: true

    readonly property var player: {
        const list = Mpris.players?.values ?? [];
        return list.find(p => p.isPlaying) ?? list[0] ?? null;
    }
    readonly property bool hasPlayer: player !== null
    readonly property bool playing: player?.isPlaying ?? false
    readonly property bool active: true          // the bar always shows this widget

    onPlayerChanged: console.log("strawhat: music player =", player ? player.identity : "none")
    Component.onCompleted: console.log("strawhat: music widget loaded, players found:",
                                       (Mpris.players?.values ?? []).length)

    // Visualizer
    Process {
        id: cava
        running: root.cavaAlways || root.playing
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
        onExited: (code, status) => console.log("strawhat: cava stopped, exit code", code)
        onRunningChanged: if (!running) bars.values = []
    }

    CavaBars {
        id: bars
        anchors.verticalCenter: parent.verticalCenter
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, Config.mediaTextMaxWidth)
        elide: Text.ElideRight
        text: root.hasPlayer
              ? (root.player?.trackTitle ?? "")
                + (root.player?.trackArtist ? " • " + root.player.trackArtist : "")
              : "Nothing playing"
        color: root.hasPlayer ? Theme.text : Theme.textSecondary
        opacity: root.hasPlayer ? 1.0 : 0.7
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
                enabled: root.player?.canGoPrevious ?? false
                cursorShape: Qt.PointingHandCursor
                onClicked: root.player.previous()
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
                onClicked: root.player?.togglePlaying()
            }
        }

        Glyph {
            anchors.verticalCenter: parent.verticalCenter
            width: 14; height: 14
            name: "next"
            opacity: (root.player?.canGoNext ?? false) ? 1 : 0.35
            MouseArea {
                anchors.fill: parent
                enabled: root.player?.canGoNext ?? false
                cursorShape: Qt.PointingHandCursor
                onClicked: root.player.next()
            }
        }
    }
}
