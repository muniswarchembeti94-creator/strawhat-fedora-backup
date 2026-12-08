import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Item {
    id: root

    property var panelWindow
    property string kind: "volume"
    property real volume: 50
    property real brightness: 21
    property bool muted: false
    property bool active: false

    property real lastVolume: -1
    property real lastBrightness: -1

    function showHud(type) {
        kind = type;
        console.log("HUD SHOW:", type);
        console.log("HUD SHOW:", type);
        active = true;
        hideTimer.restart();
    }

    function readLine(line) {
        if (line.startsWith("V:")) {
            const match = line.match(/Volume:\s*([0-9.]+)/);
            if (!match) return;

            const next = Math.round(Number(match[1]) * 100);
            muted = line.includes("[MUTED]");

            if (lastVolume >= 0 && next !== lastVolume)
                showHud("volume");

            lastVolume = next;
            volume = next;
        }

        if (line.startsWith("B:")) {
            const match = line.match(/,([0-9]+)%/);
            if (!match) return;

            const next = Number(match[1]);

            if (lastBrightness >= 0 && next !== lastBrightness)
                showHud("brightness");

            lastBrightness = next;
            brightness = next;
        }
    }

    Process {
        running: true
        command: [
            "sh", "-c",
            "while :; do printf 'V:%s\\n' \"$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null)\"; printf 'B:%s\\n' \"$(brightnessctl -m 2>/dev/null | head -n1)\"; sleep 0.25; done"
        ]

        stdout: SplitParser {
            onRead: data => root.readLine(data)
        }
    }

    Timer {
        id: hideTimer
        interval: 1000
        onTriggered: {
            console.log("HUD TIMER FIRED");
            root.active = false;
        }
    }


    PanelWindow {
        screen: root.panelWindow.screen

        anchors {
            top: true
            right: true
        }

        margins {
            top: 45
            right: 14
        }

        implicitWidth: 155
        implicitHeight: 42

        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "strawhat:hud"

        color: "transparent"
        visible: true

        Rectangle {
            anchors.fill: parent
            radius: 11
            color: "#F2122223"
            border.width: 1
            border.color: "#476455"

            opacity: root.active ? 1 : 0
            scale: root.active ? 1 : 0.94

            Behavior on opacity {
                NumberAnimation {
                    duration: 180
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on scale {
                NumberAnimation {
                    duration: 180
                    easing.type: Easing.OutCubic
                }
            }

            Row {
                anchors.fill: parent
                anchors.leftMargin: 11
                anchors.rightMargin: 11
                spacing: 8

                Text {
                    width: 19
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.kind === "volume"
                          ? (root.muted ? "󰖁" : "󰕾")
                          : "󰃠"
                    color: "#AFBE95"
                    font.pixelSize: 17
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 5
                    width: parent.width - 55

                    Row {
                        width: parent.width

                        Text {
                            text: root.kind === "volume"
                                  ? "VOLUME" : "BRIGHTNESS"
                            color: "#C8CAA1"
                            font.pixelSize: 9
                            font.bold: true
                        }

                        Item {
                            width: 1
                            height: 1
                        }

                        Text {
                            anchors.right: parent.right
                            text: (root.kind === "volume"
                                   ? root.volume : root.brightness) + "%"
                            color: "#AFBE95"
                            font.pixelSize: 11
                            font.bold: true
                        }
                    }

                    Rectangle {
                        id: track
                        width: parent.width
                        height: 4
                        radius: 2
                        color: "#263B38"

                        Rectangle {
                            width: track.width *
                                   (root.kind === "volume"
                                    ? root.volume : root.brightness) / 100
                            height: parent.height
                            radius: 2
                            color: "#96B38A"

                            Behavior on width {
                                NumberAnimation {
                                    duration: 160
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
