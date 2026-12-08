import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root
    implicitWidth: bat.visible ? bat.implicitWidth + Theme.iconSize + 8 : Theme.iconSize + 4
    implicitHeight: Theme.iconSize + 4
    property bool powered: false
    property bool connected: false
    property int battery: -1
    property bool open: false
    property string status: "Scan, then tap the earbuds"

    function readInfo(text) {
        root.powered = text.indexOf("Powered: yes") >= 0 || root.powered
        root.connected = text.indexOf("Connected: yes") >= 0
        var m = text.match(/Battery Percentage:.*\((\d+)\)/)
        root.battery = m ? parseInt(m[1]) : -1
        if (text.indexOf("CONNECT_FAIL") >= 0)
            root.status = "Not connected. Open the case and tap the earbuds again."
        else if (root.connected)
            root.status = root.battery >= 0 ? ("Connected  ·  " + root.battery + "%") : "Connected"
        else if (text.indexOf("Paired: yes") >= 0)
            root.status = "Paired only. Tap the earbuds again."
        pen.requestPaint()
    }
    function readDevices(text) {
        devices.clear()
        var lines = text.trim().split("\n")
        for (var i = 0; i < lines.length; i++) {
            var parts = lines[i].split(" ")
            if (parts[0] !== "Device" || parts.length < 3)
                continue
            if (!/^[0-9A-Fa-f:]{17}$/.test(parts[1]))
                continue
            devices.append({ mac: parts[1], name: parts.slice(2).join(" ") })
        }
    }

    ListModel { id: devices }

    Process {
        id: query
        command: ["bash", "-lc", "bluetoothctl show; echo '---'; mac=$(bluetoothctl devices Connected | awk '/^Device /{print $2; exit}'); if [ -n \"$mac\" ]; then bluetoothctl info \"$mac\"; fi"]
        stdout: StdioCollector { id: queryOut; onStreamFinished: root.readInfo(queryOut.text) }
    }
    Process {
        id: scan
        command: ["bash", "-lc", "bluetoothctl power on; bluetoothctl --timeout 8 scan on >/dev/null; bluetoothctl scan off >/dev/null; bluetoothctl devices"]
        stdout: StdioCollector {
            id: scanOut
            onStreamFinished: {
                root.readDevices(scanOut.text)
                root.status = devices.count ? "Tap the earbuds" : "Nothing found. Open the case and scan again."
            }
        }
    }
    Process {
        id: connect
        stdout: StdioCollector { id: connectOut; onStreamFinished: { root.readInfo(connectOut.text); query.running = true } }
    }
    Timer {
        interval: 4000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!query.running) query.running = true
    }

    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 3
        Canvas {
            id: pen
            width: Theme.iconSize
            height: Theme.iconSize
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                var ink = root.connected ? Theme.text : (root.powered ? Theme.text : Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.35))
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.6
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(width * 0.34, height * 0.28)
                ctx.lineTo(width * 0.70, height * 0.64)
                ctx.lineTo(width * 0.50, height * 0.84)
                ctx.lineTo(width * 0.50, height * 0.16)
                ctx.lineTo(width * 0.70, height * 0.36)
                ctx.lineTo(width * 0.34, height * 0.72)
                ctx.stroke()
            }
        }
        Text {
            id: bat
            visible: root.connected && root.battery >= 0
            text: root.battery + "%"
            color: Theme.gold
            font.pixelSize: 11
            font.weight: Font.DemiBold
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.open = !root.open
    }

    PopupWindow {
        visible: root.open
        implicitWidth: 270
        implicitHeight: 280
        color: "transparent"
        anchor.item: root
        anchor.rect.x: -220
        anchor.rect.y: root.height + 8
        anchor.rect.width: root.width
        anchor.rect.height: 1
        Rectangle {
            anchors.fill: parent
            radius: 14
            color: Qt.rgba(0.07, 0.2, 0.4, 0.96)
            border.width: 1
            border.color: Qt.rgba(0.75, 0.9, 1, 0.4)
            Column {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 8
                Text { width: 240; wrapMode: Text.WordWrap; text: root.status; color: Theme.text; font.pixelSize: 13; font.weight: Font.DemiBold }
                Rectangle {
                    width: 90
                    height: 28
                    radius: 8
                    color: Theme.gold
                    Text { anchors.centerIn: parent; text: scan.running ? "Scanning" : "Scan"; color: "#0B1213"; font.pixelSize: 12 }
                    MouseArea {
                        anchors.fill: parent
                        enabled: !scan.running && !connect.running
                        cursorShape: Qt.PointingHandCursor
                        onClicked: { root.status = "Scanning..."; devices.clear(); scan.running = true }
                    }
                }
                Flickable {
                    width: 240
                    height: 160
                    contentHeight: list.height
                    clip: true
                    Column {
                        id: list
                        width: 240
                        spacing: 4
                        Repeater {
                            model: devices
                            delegate: Rectangle {
                                required property string mac
                                required property string name
                                width: 240
                                height: 28
                                radius: 6
                                color: Qt.rgba(1, 1, 1, 0.08)
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.left: parent.left
                                    anchors.leftMargin: 8
                                    width: 220
                                    elide: Text.ElideRight
                                    text: name
                                    color: Theme.text
                                    font.pixelSize: 12
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    enabled: !connect.running
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        root.status = "Connecting..."
                                        connect.command = ["bash", "-lc", "exec \"$HOME/.config/strawhat/bt-connect.sh\" " + mac]
                                        connect.running = true
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
