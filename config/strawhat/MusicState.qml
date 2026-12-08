pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// The player the rail and the music panel talk about: one that is playing, else one with a
// track loaded, else the first one. (Same selection rule SideMusic.qml uses.)
Singleton {
    id: root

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
    readonly property string artUrl: player?.trackArtUrl ?? ""
    readonly property string identity: player?.identity ?? ""
}
