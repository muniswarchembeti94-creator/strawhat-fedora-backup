import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Item {
    id: root

    required property var anchorItem

    property bool menuOpen: false
    property double lastHidden: 0

    property int brightness: 11
    property int pendingBrightness: 11
    property bool readingMode: false
    property int warmth: 45

    implicitWidth: 0
    implicitHeight: 0

    function setBrightnessAt(x, width) {
        if (width <= 0) return;
        const next = Math.max(1, Math.min(100, Math.round(x / width * 100)));
        root.pendingBrightness = next;
        root.brightness = next;
        setTimer.restart();
    }

    Process {
        id: brightnessRead
        command: ["sh", "-c", "brightnessctl -m -d intel_backlight | head -n1"]

        stdout: StdioCollector {
            id: brightnessOut
            onStreamFinished: {
                const match = brightnessOut.text.match(/,([0-9]+)%/);
                if (match && !setTimer.running && !brightnessSet.running)
                    root.brightness = Number(match[1]);
            }
        }
    }

    Process {
        id: brightnessSet
        command: ["brightnessctl", "-q", "-d", "intel_backlight", "set", "11%"]

    }

    Timer {
        id: setTimer
        interval: 90
        onTriggered: {
            if (brightnessSet.running) return;

            brightnessSet.command = [
                "brightnessctl", "-q", "-d", "intel_backlight",
                "set", root.pendingBrightness + "%"
            ];
            brightnessSet.running = true;
        }
    }

    Timer {
        interval: 250
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!brightnessRead.running)
                brightnessRead.running = true;
        }
    }

    PopupWindow {
        id: popup

        anchor.item: root.anchorItem
        anchor.edges: Config.layoutMode === "vertical" ? (Edges.Right | Edges.Bottom) : (Theme.barAtTop ? (Edges.Bottom | Edges.Right) : (Edges.Top | Edges.Right))
        anchor.gravity: Config.layoutMode === "vertical" ? (Edges.Right | Edges.Top) : (Theme.barAtTop ? (Edges.Bottom | Edges.Left) : (Edges.Top | Edges.Left))

        visible: root.menuOpen
        color: "transparent"
        implicitWidth: 290
        implicitHeight: panel.implicitHeight
        grabFocus: Config.popupGrabFocus

        onVisibleChanged: {
            if (!visible) root.lastHidden = Date.now();
        }

        Rectangle {
            id: panel
            anchors.fill: parent
            implicitHeight: content.implicitHeight + 28
            radius: 14
            color: Theme.barBackground
            border.width: 0
            border.color: Theme.barBorder

            HoverHandler { id: hover }

            Column {
                id: content
                x: 14
                y: 14
                width: parent.width - 28
                spacing: 13

                Item {
                    width: parent.width
                    height: 25

                    Text {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Display"
                        color: Theme.text
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                    }

                    Text {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: "SCREEN"
                        color: Theme.textSecondary
                        font.pixelSize: 9
                        font.letterSpacing: 1.2
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 1
                    color: Qt.rgba(Theme.outline.r, Theme.outline.g, Theme.outline.b, 0.6)
                }

                // Brightness
                Column {
                    width: parent.width
                    spacing: 9

                    Row {
                        width: parent.width
                        spacing: 7

                        Glyph {
                            anchors.verticalCenter: parent.verticalCenter
                            name: "sun"
                            color: Theme.gold
                        }

                        Text {
                            text: "Brightness"
                            color: Theme.text
                            font.pixelSize: 12
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Item { width: 1; height: 1 }

                        Text {
                            text: root.brightness + "%"
                            color: Theme.gold
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    Item {
                        id: brightnessTrack
                        width: parent.width
                        height: 18

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width
                            height: 5
                            radius: 3
                            color: Theme.surfaceHighest
                        }

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width * root.brightness / 100
                            height: 5
                            radius: 3
                            color: "#78AEEB"
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onPressed: mouse => root.setBrightnessAt(mouse.x, width)
                            onPositionChanged: mouse => {
                                if (pressed)
                                    root.setBrightnessAt(mouse.x, width);
                            }
                        }
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 1
                    color: Qt.rgba(Theme.outline.r, Theme.outline.g, Theme.outline.b, 0.6)
                }

                // Reading mode
                Column {
                    width: parent.width
                    spacing: 9

                    Row {
                        width: parent.width
                        height: 25
                        spacing: 7

                        Glyph {
                            anchors.verticalCenter: parent.verticalCenter
                            name: "moon"
                            color: Theme.gold
                        }

                        Text {
                            text: "Reading mode"
                            color: Theme.text
                            font.pixelSize: 12
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Item { width: 1; height: 1 }

                        Rectangle {
                            width: 38
                            height: 20
                            radius: 10
                            anchors.verticalCenter: parent.verticalCenter
                            color: root.readingMode ? Theme.gold : Theme.surfaceHighest

                            Rectangle {
                                width: 14
                                height: 14
                                radius: 7
                                y: 3
                                x: root.readingMode ? parent.width - width - 3 : 3
                                color: root.readingMode ? Theme.textOnGold : Theme.textSecondary

                                Behavior on x {
                                    NumberAnimation { duration: 130; easing.type: Easing.OutCubic }
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.readingMode = !root.readingMode
                            }
                        }
                    }

                    Column {
                        width: parent.width
                        visible: root.readingMode
                        spacing: 7

                        Row {
                            width: parent.width

                            Text {
                                text: "Warmth"
                                color: Theme.textSecondary
                                font.pixelSize: 11
                            }

                            Item { width: 1; height: 1 }

                            Text {
                                text: root.warmth + "%"
                                color: Theme.gold
                                font.pixelSize: 11
                            }
                        }

                        Item {
                            width: parent.width
                            height: 18

                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width
                                height: 5
                                radius: 3
                                color: Theme.surfaceHighest
                            }

                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width * root.warmth / 100
                                height: 5
                                radius: 3
                                color: Theme.gold
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onPressed: mouse => root.warmth = Math.max(0, Math.min(100, Math.round(mouse.x / width * 100)))
                                onPositionChanged: mouse => {
                                    if (pressed)
                                        root.warmth = Math.max(0, Math.min(100, Math.round(mouse.x / width * 100)));
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // Warm overlay: visible tint, but all pointer input passes through.
    PanelWindow {
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        focusable: false
        color: "transparent"
        visible: root.readingMode && root.warmth > 0

        mask: Region {
            item: tint
            intersection: Intersection.Xor
        }

        Rectangle {
            id: tint
            anchors.fill: parent
            color: "#FFC477"
            opacity: root.readingMode ? root.warmth / 100 * 0.14 : 0
        }
    }

    Timer {
        interval: 1500
        repeat: true
        running: root.menuOpen && !Config.popupGrabFocus
        onTriggered: {
            if (!hover.hovered && !root.anchorItem.hovered)
                root.menuOpen = false;
        }
    }
}
