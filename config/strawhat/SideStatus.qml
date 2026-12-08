import QtQuick
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower

// Vertical status column: each item is an icon with its number under it.
Column {
    id: root
    spacing: 6

    readonly property color dim: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.35)
    readonly property color hoverFill: Qt.rgba(1, 1, 1, 0.08)

    // ---- network ----
    readonly property var devices: Networking.devices?.values ?? []
    readonly property var activeDevice: devices.find(d => d.connected) ?? null
    readonly property bool isWifi: activeDevice !== null && activeDevice.type === DeviceType.Wifi
    readonly property bool isWired: activeDevice !== null && activeDevice.type === DeviceType.Wired
    readonly property var activeNetwork: isWifi
        ? ((activeDevice.networks?.values ?? []).find(n => n.connected) ?? null)
        : null
    readonly property int wifiLevel: activeNetwork
        ? Math.max(1, Math.round(activeNetwork.signalStrength * 3))
        : 1

    // ---- audio ----
    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }

    function bumpVolume(delta) {
        const a = root.sink ? root.sink.audio : null;
        if (!a) return;
        a.volume = Math.max(0, Math.min(1, a.volume + delta));
    }
    function toggleMute() {
        const a = root.sink ? root.sink.audio : null;
        if (a) a.muted = !a.muted;
    }

    // ---- battery ----
    readonly property var battery: {
        const m = UPower.devices;
        const list = m?.values ?? m ?? [];
        return list.find(d => d.isLaptopBattery) ?? null;
    }

    // ---- bluetooth ----
    readonly property bool btOn: Bluetooth.defaultAdapter?.enabled ?? false
    readonly property var btAdapter: Bluetooth.defaultAdapter
    readonly property var btConnected: (btAdapter?.devices?.values ?? []).filter(d => d.connected)

    // tray (for example Spotify)
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 6

        Repeater {
            model: SystemTray.items

            delegate: Item {
                id: trayItem
                required property var modelData
                anchors.horizontalCenter: parent.horizontalCenter
                width: 18
                height: 18

                Image {
                    anchors.fill: parent
                    source: trayItem.modelData.icon
                    sourceSize.width: 36
                    sourceSize.height: 36
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                    smooth: true
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mouse => {
                        if (mouse.button === Qt.LeftButton) trayItem.modelData.activate();
                        else trayItem.modelData.secondaryActivate();
                    }
                }
            }
        }
    }

    // clipboard and bell (visual only for now)
    Glyph { anchors.horizontalCenter: parent.horizontalCenter; name: "clipboard"; opacity: 0.85 }
    Glyph { anchors.horizontalCenter: parent.horizontalCenter; name: "bell"; opacity: 0.85 }

    // cpu
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 1
        Glyph { anchors.horizontalCenter: parent.horizontalCenter; name: "cpu" }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Stats.cpuPercent + "%"
            color: Theme.gold
            font.pixelSize: 11
            font.weight: Font.DemiBold
        }
    }

    // ram
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 1
        Glyph { anchors.horizontalCenter: parent.horizontalCenter; name: "ram" }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Stats.ramPercent + "%"
            color: Theme.gold
            font.pixelSize: 11
            font.weight: Font.DemiBold
        }
    }

    // battery
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: root.battery !== null
        spacing: 1
        BatteryIcon {
            anchors.horizontalCenter: parent.horizontalCenter
            level: root.battery?.percentage ?? 0
            charging: !UPower.onBattery
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Math.round((root.battery?.percentage ?? 0) * 100) + "%"
            color: Theme.gold
            font.pixelSize: 11
            font.weight: Font.DemiBold
        }
    }

    // wifi: click opens the menu, right-click switches Wi-Fi on or off
    Item {
        id: wifiItem
        anchors.horizontalCenter: parent.horizontalCenter
        visible: !root.isWired
        width: 40
        height: 30
        readonly property bool hovered: wifiArea.containsMouse

        Rectangle {
            anchors.fill: parent
            radius: 10
            color: wifiArea.containsMouse ? root.hoverFill : "transparent"
        }
        WifiIcon {
            anchors.centerIn: parent
            color: Theme.gold
            offline: root.activeDevice === null
            level: root.wifiLevel
        }
        MouseArea {
            id: wifiArea
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onClicked: ev => {
                if (ev.button === Qt.RightButton) {
                    Networking.wifiEnabled = !Networking.wifiEnabled;
                } else if (wifiMenu.visible) {
                    wifiMenu.visible = false;
                } else if (Date.now() - wifiMenu.lastHidden > 250) {
                    wifiMenu.visible = true;
                }
            }
        }
    }
    WifiMenu {
        id: wifiMenu
        anchorItem: wifiItem
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: root.isWired
        text: "LAN"
        color: Theme.gold
        font.pixelSize: 11
        font.weight: Font.DemiBold
    }

    // bluetooth: click opens the menu, right-click switches it on or off
    Item {
        id: btItem
        anchors.horizontalCenter: parent.horizontalCenter
        width: 40
        height: 30
        readonly property bool hovered: btArea.containsMouse

        Rectangle {
            anchors.fill: parent
            radius: 10
            color: btArea.containsMouse ? root.hoverFill : "transparent"
        }
        Glyph {
            anchors.centerIn: parent
            name: "bluetooth"
            color: !root.btOn ? root.dim
                 : (root.btConnected.length > 0 ? Theme.gold : Theme.text)
        }
        MouseArea {
            id: btArea
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onClicked: ev => {
                if (ev.button === Qt.RightButton) {
                    if (root.btAdapter) root.btAdapter.enabled = !root.btAdapter.enabled;
                } else if (btMenu.visible) {
                    btMenu.visible = false;
                } else if (Date.now() - btMenu.lastHidden > 250) {
                    btMenu.visible = true;
                }
            }
        }
    }
    BluetoothMenu {
        id: btMenu
        anchorItem: btItem
    }

    // volume: click = mute, scroll = +/-5%
    Item {
        id: volItem
        anchors.horizontalCenter: parent.horizontalCenter
        width: 40
        height: volCol.implicitHeight + 6

        Rectangle {
            anchors.fill: parent
            radius: 10
            color: volArea.containsMouse ? root.hoverFill : "transparent"
        }
        Column {
            id: volCol
            anchors.centerIn: parent
            spacing: 1
            VolumeIcon {
                anchors.horizontalCenter: parent.horizontalCenter
                volume: root.sink?.audio?.volume ?? 0
                muted: root.sink?.audio?.muted ?? false
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: (root.sink?.audio?.muted ?? false) ? "mute"
                      : Math.round((root.sink?.audio?.volume ?? 0) * 100) + "%"
                color: Theme.gold
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }
        }
        MouseArea {
            id: volArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.toggleMute()
            onWheel: w => root.bumpVolume(w.angleDelta.y > 0 ? 0.05 : -0.05)
        }
    }
}
