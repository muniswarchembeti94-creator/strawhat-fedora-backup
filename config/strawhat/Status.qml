import QtQuick
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import Quickshell.Io

Row {
    id: root
    readonly property bool clipboardOpen: clipboardMenu.visible
    spacing: 10

    readonly property color dim: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.35)

    // ---- Network ----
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
    readonly property string wifiName: activeNetwork?.name ?? ""

    // ---- Audio ----
    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
    property bool volumeFlash: false

    function bumpVolume(delta) {
        const a = root.sink ? root.sink.audio : null;
        if (!a) return;
        a.volume = Math.max(0, Math.min(1, a.volume + delta));
        root.volumeFlash = true;
        flashTimer.restart();
    }
    function toggleMute() {
        const a = root.sink ? root.sink.audio : null;
        if (a) a.muted = !a.muted;
    }
    Timer {
        id: flashTimer
        interval: 1200
        onTriggered: root.volumeFlash = false
    }

    // ---- Battery ----
    readonly property var battery: {
        const m = UPower.devices;
        const list = m?.values ?? m ?? [];
        return list.find(d => d.isLaptopBattery) ?? null;
    }

    // ---- Bluetooth ----
    readonly property bool btOn: Bluetooth.defaultAdapter?.enabled ?? false
    readonly property var btAdapter: Bluetooth.defaultAdapter
    readonly property var btConnected: (btAdapter?.devices?.values ?? []).filter(d => d.connected)
    readonly property string btLabel: {
        if (!root.btAdapter) return "No adapter";
        if (!root.btOn) return "Off";
        const list = root.btConnected;
        if (list.length === 0) return "On";
        const d = list[0];
        let s = d.name || d.deviceName;
        if (d.batteryAvailable) s += " " + Math.round(d.battery * 100) + "%";
        if (list.length > 1) s += " +" + (list.length - 1);
        return s;
    }

    BarButton {
        id: clipboardBtn
        anchors.verticalCenter: parent.verticalCenter
        visible: Config.showPendingIcons
        padding: 2
        spacing: 0
        onClicked: clipboardMenu.visible = !clipboardMenu.visible

        Glyph {
            anchors.verticalCenter: parent.verticalCenter
            name: "clipboard"
        }
    }

    ClipboardMenu {
        id: clipboardMenu
        anchorItem: clipboardBtn
    }

    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5
        Glyph { anchors.verticalCenter: parent.verticalCenter; name: "cpu"; color: "#f0e6cc" }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Stats.cpuPercent + "%"
            color: Theme.gold
            font.pixelSize: Theme.fontSize
        }
    }

    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5
        Glyph { anchors.verticalCenter: parent.verticalCenter; name: "ram"; color: "#f0e6cc" }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Stats.ramPercent + "%"
            color: Theme.gold
            font.pixelSize: Theme.fontSize
        }
    }

    Row {
        anchors.verticalCenter: parent.verticalCenter
        visible: root.battery !== null
        spacing: 6

        BatteryIcon {
            anchors.verticalCenter: parent.verticalCenter
            level: root.battery?.percentage ?? 0
            charging: !UPower.onBattery
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Math.round((root.battery?.percentage ?? 0) * 100) + "%"
            color: Theme.gold
            font.pixelSize: Theme.fontSize
        }
    }

    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5

        // Wifi: click opens the menu, right-click toggles Wi-Fi, hover shows the network name
        BarButton {
            id: wifiBtn
            padding: 2
            anchors.verticalCenter: parent.verticalCenter
            visible: !root.isWired
            spacing: 4
            onClicked: ev => {
                if (ev.button === Qt.RightButton) {
                    Networking.wifiEnabled = !Networking.wifiEnabled;
                } else if (wifiMenu.visible) {
                    wifiMenu.visible = false;
                } else if (Date.now() - wifiMenu.lastHidden > 250) {
                    // the 250 ms guard stops the click that dismissed the menu from reopening it
                    wifiMenu.visible = true;
                }
            }

            WifiIcon {
            anchors.verticalCenter: parent.verticalCenter
            visible: !root.isWired
            color: "#f0e6cc"
            offline: root.activeDevice === null
            level: root.wifiLevel
        }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: wifiBtn.hovered && !wifiMenu.visible && root.wifiName !== ""
                width: visible ? implicitWidth : 0
                text: root.wifiName
                color: Theme.gold
                font.pixelSize: Theme.fontSize
            }
        }
        WifiMenu {
            id: wifiMenu
            anchorItem: wifiBtn
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.isWired
            width: visible ? implicitWidth : 0
            text: "LAN"
            color: "#f0e6cc"
            font.pixelSize: Theme.fontSize - 1
            font.weight: Font.DemiBold
        }

        // Bluetooth: click opens the menu, right-click toggles the adapter, hover shows the device
        BarButton {
            id: btBtn
            padding: 2
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            onClicked: ev => {
                if (ev.button === Qt.RightButton) {
                    if (root.btAdapter) root.btAdapter.enabled = !root.btAdapter.enabled;
                } else if (btMenu.visible) {
                    btMenu.visible = false;
                } else if (Date.now() - btMenu.lastHidden > 250) {
                    // the 250 ms guard stops the click that dismissed the menu from reopening it
                    btMenu.visible = true;
                }
            }

            BluetoothIcon { anchors.verticalCenter: parent.verticalCenter }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: btBtn.hovered && !btMenu.visible
                width: visible ? Math.min(implicitWidth, 200) : 0
                elide: Text.ElideRight
                text: root.btLabel
                color: Theme.gold
                font.pixelSize: Theme.fontSize
            }
        }
        BluetoothMenu {
            id: btMenu
            anchorItem: btBtn
        }

        // Volume: click = mute, scroll = +/-5%, hover or scroll shows the percentage
        BarButton {
            id: volBtn
            padding: 2
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            onClicked: root.toggleMute()
            onWheeled: ev => root.bumpVolume(ev.angleDelta.y > 0 ? 0.05 : -0.05)

            VolumeIcon {
                anchors.verticalCenter: parent.verticalCenter
                volume: root.sink?.audio?.volume ?? 0
                muted: root.sink?.audio?.muted ?? false
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: (root.sink?.audio?.muted ?? false) ? "Muted"
                      : Math.round((root.sink?.audio?.volume ?? 0) * 100) + "%"
                color: Theme.gold
                font.pixelSize: Theme.fontSize
            }
        }
        // Display: brightness and reading mode
        BarButton {
            id: displayBtn
            padding: 2
            anchors.verticalCenter: parent.verticalCenter
            onClicked: {
                displayMenu.menuOpen = !displayMenu.menuOpen;
            }

            Glyph {
                anchors.verticalCenter: parent.verticalCenter
                name: "sun"
                color: "#f0e6cc"
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: displayMenu.brightness + "%"
                color: Theme.gold
                font.pixelSize: Theme.fontSize
            }
        }

        DisplayMenu {
            id: displayMenu
            anchorItem: displayBtn
        }

    }
}
