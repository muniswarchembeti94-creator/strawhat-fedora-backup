import QtQuick

// Content of the left rail (the shape behind it is drawn by ScreenFrame).
// Everything from the horizontal bar, regrouped:
//   top     logo (hover: overview, click: niri overview) and workspaces
//   middle  clock and date, music (hover: music panel, click: play / pause)
//   bottom  status card: Wi-Fi, Bluetooth, volume, brightness, battery, clipboard
Item {
    id: root

    required property string outputName
    property string current: ""                       // open popout, to highlight its button
    readonly property bool clipboardOpen: status.clipboardOpen

    signal request(string name, real cy)               // click
    signal peek(string name, real cy)                  // pointer entered: open after a short pause
    signal unpeek()                                    // pointer left

    // centre of an item in window coordinates
    function cyOf(item) {
        return item.mapToItem(null, item.width / 2, item.height / 2).y;
    }

    component Divider: Rectangle {
        width: 24
        height: 1
        color: Theme.outline
        opacity: 0.5
    }

    // ---------- top ----------
    Column {
        id: top
        anchors.horizontalCenter: parent.horizontalCenter
        y: 14
        spacing: 10

        RailButton {
            id: logoBtn
            anchors.horizontalCenter: parent.horizontalCenter
            active: root.current === "overview"
            onClicked: Niri.action("toggle-overview")
            onEntered: root.peek("overview", root.cyOf(logoBtn))
            onExited: root.unpeek()

            Logo {
                anchors.centerIn: parent
                scale: 1.15
            }
        }

        Divider { anchors.horizontalCenter: parent.horizontalCenter }

        RailWorkspaces {
            anchors.horizontalCenter: parent.horizontalCenter
            outputName: root.outputName
        }
    }

    // ---------- middle ----------
    Column {
        id: middle
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 10
        // centred, but never on top of the groups above and below it
        y: Math.max(top.y + top.height + 16,
                    Math.min(Math.round((root.height - height) / 2), status.y - height - 16))

        RailClock {
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Divider { anchors.horizontalCenter: parent.horizontalCenter }

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 4

            CavaBars {
                anchors.horizontalCenter: parent.horizontalCenter
                values: CavaState.values
            }

            RailButton {
                id: musicBtn
                anchors.horizontalCenter: parent.horizontalCenter
                active: root.current === "music"
                opacity: MusicState.hasPlayer ? 1 : 0.55

                onClicked: if (MusicState.player) MusicState.player.togglePlaying()
                onEntered: root.peek("music", root.cyOf(musicBtn))
                onExited: root.unpeek()

                Rectangle {
                    anchors.centerIn: parent
                    width: 28
                    height: 28
                    radius: 14
                    color: Theme.gold

                    Glyph {
                        anchors.centerIn: parent
                        width: 14
                        height: 14
                        name: MusicState.playing ? "pause" : "play"
                        color: Theme.textOnGold
                    }
                }
            }
        }
    }

    // ---------- bottom ----------
    RailStatus {
        id: status
        width: parent.width
        wallX: root.width
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12
    }
}
