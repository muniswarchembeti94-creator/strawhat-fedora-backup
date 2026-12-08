import QtQuick
import Quickshell.Widgets

// Music popout: cover, title and artist laid out horizontally (never rotated), progress, controls.
Item {
    id: root

    implicitWidth: 320
    implicitHeight: col.implicitHeight

    readonly property var player: MusicState.player

    readonly property real frac: {
        const p = root.player;
        if (!p || !(p.length > 0)) return 0;
        return Math.max(0, Math.min(1, p.position / p.length));
    }

    function fmt(s) {
        if (!(s >= 0)) return "-:--";
        const m = Math.floor(s / 60);
        const r = Math.floor(s % 60);
        return m + ":" + (r < 10 ? "0" : "") + r;
    }

    // position is not pushed by the player: ask for it once a second while it plays
    Timer {
        interval: 1000
        repeat: true
        running: root.visible && MusicState.playing
        onTriggered: if (root.player) root.player.positionChanged()
    }

    // small round control button
    component Ctl: Item {
        id: ctl
        property string glyph: "play"
        property bool primary: false
        property bool enabledState: true
        signal clicked()

        width: primary ? 44 : 34
        height: width
        opacity: enabledState ? 1 : 0.35

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: ctl.primary ? Theme.gold : (m.containsMouse ? Theme.surfaceHigh : "transparent")
            Behavior on color { ColorAnimation { duration: 120 } }
        }
        Glyph {
            anchors.centerIn: parent
            width: 15
            height: 15
            name: ctl.glyph
            color: ctl.primary ? Theme.textOnGold : Theme.text
        }
        MouseArea {
            id: m
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: if (ctl.enabledState) ctl.clicked()
        }
    }

    Column {
        id: col
        width: parent.width
        spacing: 14

        Row {
            id: head
            spacing: 14

            ClippingRectangle {
                id: art
                width: 88
                height: 88
                radius: 16
                color: Theme.surface

                Image {
                    id: img
                    anchors.fill: parent
                    source: MusicState.artUrl
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    sourceSize: Qt.size(176, 176)
                    visible: status === Image.Ready
                }
                Text {
                    anchors.centerIn: parent
                    visible: img.status !== Image.Ready
                    text: "\u266A"
                    color: Theme.textSecondary
                    font.pixelSize: 34
                }
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: col.width - art.width - head.spacing
                spacing: 3

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    text: MusicState.title !== "" ? MusicState.title
                          : (MusicState.hasPlayer ? "Nothing loaded" : "Nothing playing")
                    color: Theme.text
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                }
                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    visible: text !== ""
                    text: MusicState.artist
                    color: Theme.textSecondary
                    font.pixelSize: 12
                }
                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    visible: text !== ""
                    text: MusicState.identity
                    color: Theme.goldDim
                    font.pixelSize: 11
                }
            }
        }

        Column {
            width: parent.width
            spacing: 6

            Rectangle {
                width: parent.width
                height: 4
                radius: 2
                color: Theme.surfaceHighest

                Rectangle {
                    width: parent.width * root.frac
                    height: parent.height
                    radius: 2
                    color: Theme.gold
                }
            }

            Item {
                width: parent.width
                height: posText.implicitHeight

                Text {
                    id: posText
                    text: root.fmt(root.player?.position ?? -1)
                    color: Theme.textSecondary
                    font.pixelSize: 11
                }
                Text {
                    anchors.right: parent.right
                    text: root.fmt(root.player?.length ?? -1)
                    color: Theme.textSecondary
                    font.pixelSize: 11
                }
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 18

            Ctl {
                anchors.verticalCenter: parent.verticalCenter
                glyph: "prev"
                enabledState: root.player?.canGoPrevious ?? false
                onClicked: root.player.previous()
            }
            Ctl {
                anchors.verticalCenter: parent.verticalCenter
                primary: true
                glyph: MusicState.playing ? "pause" : "play"
                enabledState: root.player !== null
                onClicked: {
                    if (MusicState.playing) root.player.pause();
                    else root.player.play();
                }
            }
            Ctl {
                anchors.verticalCenter: parent.verticalCenter
                glyph: "next"
                enabledState: root.player?.canGoNext ?? false
                onClicked: root.player.next()
            }
        }
    }
}
