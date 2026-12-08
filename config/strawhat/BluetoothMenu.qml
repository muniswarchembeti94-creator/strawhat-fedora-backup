import QtQuick
import Quickshell
import Quickshell.Bluetooth

// Bluetooth menu: adapter switch, device list, connect / disconnect / pair, scan
PopupWindow {
    id: root

    required property var anchorItem        // the bar button that opens this menu
    property double lastHidden: 0

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool powered: adapter?.enabled ?? false

    // Connected first, then paired, then the rest (unpaired only while scanning)
    readonly property var devices: {
        const a = root.adapter;
        const all = (a?.devices?.values ?? []).filter(d => d.paired || d.connected || a.discovering);
        all.sort((x, y) => (y.connected - x.connected) || (y.paired - x.paired)
                           || (x.name || x.address).localeCompare(y.name || y.address));
        return all;
    }

    function statusOf(d) {
        if (d.connected)
            return d.batteryAvailable ? "Connected · " + Math.round(d.battery * 100) + "%" : "Connected";
        if (d.paired) return "Paired";
        return "Pair";
    }

    function activate(d) {
        if (d.connected) d.connected = false;
        else if (d.paired) d.connected = true;
        else d.pair();
    }

    anchor.item: root.anchorItem
    anchor.edges: Config.layoutMode === "vertical" ? (Edges.Right | Edges.Bottom) : (Theme.barAtTop ? (Edges.Bottom | Edges.Right) : (Edges.Top | Edges.Right))
    anchor.gravity: Config.layoutMode === "vertical" ? (Edges.Right | Edges.Top) : (Theme.barAtTop ? (Edges.Bottom | Edges.Left) : (Edges.Top | Edges.Left))
    grabFocus: Config.popupGrabFocus

    implicitWidth: 300
    implicitHeight: panel.implicitHeight
    color: "transparent"
    visible: false

    onVisibleChanged: {
        if (!visible) {
            root.lastHidden = Date.now();
            if (root.adapter && root.adapter.discovering)
                root.adapter.discovering = false;
        }
    }

    // Fallback close when focus grab is turned off in Config: close after the pointer leaves
    Timer {
        interval: 1500
        repeat: true
        running: root.visible && !Config.popupGrabFocus
        onTriggered: {
            if (!hover.hovered && !root.anchorItem.hovered) root.visible = false;
        }
    }

    Rectangle {
        id: panel
        anchors.fill: parent
        implicitHeight: col.implicitHeight + 28
        radius: 14
        color: Theme.barBackground
        border.width: 0
        border.color: Theme.barBorder

        HoverHandler { id: hover }

        Column {
            id: col
            x: 14
            y: 14
            width: parent.width - 28
            spacing: 10

            // Header: title + power switch
            Item {
                width: parent.width
                height: 24

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Bluetooth"
                    color: Theme.text
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                }

                Rectangle {
                    id: power
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 38
                    height: 20
                    radius: 10
                    color: root.powered ? Theme.gold : Theme.surfaceHighest
                    Behavior on color { ColorAnimation { duration: 120 } }

                    Rectangle {
                        y: 3
                        x: root.powered ? parent.width - width - 3 : 3
                        width: 14
                        height: 14
                        radius: 7
                        color: root.powered ? Theme.textOnGold : Theme.textSecondary
                        Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        enabled: root.adapter !== null
                        onClicked: root.adapter.enabled = !root.adapter.enabled
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: Qt.rgba(Theme.outline.r, Theme.outline.g, Theme.outline.b, 0.7)
            }

            // States
            Text {
                visible: root.adapter === null
                width: parent.width
                text: "No Bluetooth adapter found"
                color: Theme.textSecondary
                font.pixelSize: Theme.fontSize
                horizontalAlignment: Text.AlignHCenter
            }
            Text {
                visible: root.adapter !== null && !root.powered
                width: parent.width
                text: "Bluetooth is off"
                color: Theme.textSecondary
                font.pixelSize: Theme.fontSize
                horizontalAlignment: Text.AlignHCenter
            }
            Text {
                visible: root.powered && root.devices.length === 0
                width: parent.width
                wrapMode: Text.WordWrap
                text: "No devices yet. Press Scan to look for nearby devices."
                color: Theme.textSecondary
                font.pixelSize: Theme.fontSize
                horizontalAlignment: Text.AlignHCenter
            }

            // Device list
            ListView {
                id: list
                visible: root.powered && root.devices.length > 0
                width: parent.width
                height: visible ? Math.min(contentHeight, 260) : 0
                clip: true
                spacing: 2
                interactive: contentHeight > height
                model: root.devices

                delegate: Rectangle {
                    id: item
                    required property var modelData

                    width: list.width
                    height: 40
                    radius: 8
                    color: area.containsMouse ? Theme.surfaceHigh : "transparent"

                    Item {
                        id: iconBox
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        width: 20
                        height: 20

                        Image {
                            id: img
                            anchors.fill: parent
                            source: item.modelData.icon ? Quickshell.iconPath(item.modelData.icon) : ""
                            sourceSize.width: 40
                            sourceSize.height: 40
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                            visible: status === Image.Ready
                        }
                        Glyph {
                            anchors.centerIn: parent
                            visible: img.status !== Image.Ready
                            name: "bluetooth"
                            color: Theme.textSecondary
                        }
                    }

                    Text {
                        id: statusText
                        anchors.right: parent.right
                        anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.statusOf(item.modelData)
                        color: item.modelData.connected ? Theme.gold : Theme.textSecondary
                        font.pixelSize: 12
                    }

                    Text {
                        anchors.left: iconBox.right
                        anchors.leftMargin: 10
                        anchors.right: statusText.left
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        text: item.modelData.name || item.modelData.address
                        color: Theme.text
                        font.pixelSize: Theme.fontSize
                    }

                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.activate(item.modelData)
                    }
                }
            }

            // Scan button
            Rectangle {
                visible: root.powered
                width: parent.width
                height: 30
                radius: 15
                color: scanArea.containsMouse ? Theme.surfaceHighest : Theme.surfaceHigh
                border.width: (root.adapter?.discovering ?? false) ? 1 : 0
                border.color: Theme.gold

                Text {
                    anchors.centerIn: parent
                    text: (root.adapter?.discovering ?? false) ? "Scanning… (click to stop)" : "Scan for devices"
                    color: (root.adapter?.discovering ?? false) ? Theme.gold : Theme.text
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
                MouseArea {
                    id: scanArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.adapter.discovering = !root.adapter.discovering
                }
            }
        }
    }
}
