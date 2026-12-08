import QtQuick
import Quickshell.Services.Mpris

// Music for the side bar: bars, the track name running along the bar, and the controls.
Column {
    id: root
    spacing: 8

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

    onPlayerChanged: console.log("strawhat: music player =", player ? player.identity : "none")
    Component.onCompleted: console.log("strawhat: side music widget loaded, players found:",
                                       (Mpris.players?.values ?? []).length)

    // track name, turned sideways so it reads along the bar
    Item {
        id: vtext
        anchors.horizontalCenter: parent.horizontalCenter
        width: label.implicitHeight
        height: Math.min(label.implicitWidth, 120)

        Text {
            id: label
            width: vtext.height
            x: 0
            y: vtext.height
            rotation: -90
            transformOrigin: Item.TopLeft
            elide: Text.ElideRight
            text: root.title !== ""
                  ? root.title + (root.artist !== "" ? " • " + root.artist : "")
                  : (root.hasPlayer ? (root.player.identity ?? "Player") + " - nothing loaded"
                                    : "Nothing playing")
            color: root.title !== "" ? Theme.text : Theme.textSecondary
            opacity: root.title !== "" ? 1.0 : 0.7
            font.pixelSize: 12
        }
    }

    // controls
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: root.hasPlayer
        spacing: 6

        Glyph {
            anchors.horizontalCenter: parent.horizontalCenter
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
            anchors.horizontalCenter: parent.horizontalCenter
            width: 26; height: 26; radius: 13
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
            anchors.horizontalCenter: parent.horizontalCenter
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
