// StrawHat vertical shell (stage 2)
import QtQuick
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower

// The status controls of the horizontal bar (Status.qml), laid out for the rail.
// Same data, same clicks (left = menu, right = toggle, wheel = volume) and the same menus.
// The menus are PopupWindows: they open to the right of the rail, bottom-aligned with their button.
Item {
    id: root

    property real wallX: 64          // x of the rail wall (window coordinates)
    property real popupGap: 8        // space between the wall and an opened menu
    readonly property bool clipboardOpen: clipboardMenu.visible

    implicitWidth: 64
    implicitHeight: col.implicitHeight + 10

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

    // ---- Audio ----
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

    // ---- Battery ----
    readonly property var battery: {
        const m = UPower.devices;
        const list = m?.values ?? m ?? [];
        return list.find(d => d.isLaptopBattery) ?? null;
    }

    // ---- Bluetooth ----
    readonly property var btAdapter: Bluetooth.defaultAdapter

    // Put a menu's anchor right of the rail wall, at the height of the button that opens it.
    // Done at click time, so it is always correct.
    function place(proxy, btn) {
        const top = btn.mapToItem(root, 0, 0).y;
        const wallInRoot = root.mapFromItem(null, root.wallX, 0).x;
        proxy.x = wallInRoot + root.popupGap - 1;
        proxy.y = top;
        proxy.height = btn.height;
    }

    // a status button: full rail width, content centred
    component Cell: RailButton {
        anchors.horizontalCenter: parent.horizontalCenter
        implicitWidth: 52
    }

    // small readout under an icon
    component Readout: Text {
        anchors.horizontalCenter: parent.horizontalCenter
        color: Theme.gold
        font.pixelSize: 10
        font.weight: Font.Medium
    }

    // card behind the controls
    Rectangle {
        anchors.fill: col
        anchors.topMargin: -5
        anchors.bottomMargin: -5
        anchors.leftMargin: 0
        anchors.rightMargin: 0
        radius: 18
        color: Theme.surface
    }

    Column {
        id: col
        width: 56
        anchors.horizontalCenter: parent.horizontalCenter
        y: 5
        spacing: 2

        // Wi-Fi: click = menu, right-click = toggle Wi-Fi
        Cell {
            id: wifiBtn
            visible: !root.isWired
            onClicked: ev => {
                if (ev.button === Qt.RightButton) {
                    Networking.wifiEnabled = !Networking.wifiEnabled;
                } else if (wifiMenu.visible) {
                    wifiMenu.visible = false;
                } else if (Date.now() - wifiMenu.lastHidden > 250) {
                    // the 250 ms guard stops the click that dismissed the menu from reopening it
                    root.place(wifiProxy, wifiBtn);
                    wifiMenu.visible = true;
                }
            }

            WifiIcon {
                anchors.centerIn: parent
                color: Theme.text
                offline: root.activeDevice === null
                level: root.wifiLevel
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.isWired
            height: visible ? implicitHeight + 12 : 0
            verticalAlignment: Text.AlignVCenter
            text: "LAN"
            color: Theme.text
            font.pixelSize: 12
            font.weight: Font.DemiBold
        }

        // Bluetooth: click = menu, right-click = toggle adapter
        Cell {
            id: btBtn
            onClicked: ev => {
                if (ev.button === Qt.RightButton) {
                    if (root.btAdapter) root.btAdapter.enabled = !root.btAdapter.enabled;
                } else if (btMenu.visible) {
                    btMenu.visible = false;
                } else if (Date.now() - btMenu.lastHidden > 250) {
                    root.place(btProxy, btBtn);
                    btMenu.visible = true;
                }
            }

            BluetoothIcon { anchors.centerIn: parent }
        }

        // Volume: click = mute, scroll = +/-5%
        Cell {
            id: volBtn
            implicitHeight: 48
            onClicked: root.toggleMute()
            onWheeled: ev => root.bumpVolume(ev.angleDelta.y > 0 ? 0.05 : -0.05)

            Column {
                anchors.centerIn: parent
                spacing: 3

                VolumeIcon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    volume: root.sink?.audio?.volume ?? 0
                    muted: root.sink?.audio?.muted ?? false
                }
                Readout {
                    text: (root.sink?.audio?.muted ?? false) ? "Mute"
                          : Math.round((root.sink?.audio?.volume ?? 0) * 100) + "%"
                }
            }
        }

        // Display: brightness and reading mode
        Cell {
            id: displayBtn
            implicitHeight: 48
            onClicked: {
                root.place(displayProxy, displayBtn);
                displayMenu.menuOpen = !displayMenu.menuOpen;
            }

            Column {
                anchors.centerIn: parent
                spacing: 3

                Glyph {
                    anchors.horizontalCenter: parent.horizontalCenter
                    name: "sun"
                    color: Theme.text
                }
                Readout { text: displayMenu.brightness + "%" }
            }
        }

        // Battery
        Cell {
            id: batBtn
            visible: root.battery !== null
            implicitHeight: 48

            Column {
                anchors.centerIn: parent
                spacing: 3

                BatteryIcon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    level: root.battery?.percentage ?? 0
                    charging: !UPower.onBattery
                }
                Readout { text: Math.round((root.battery?.percentage ?? 0) * 100) + "%" }
            }
        }

        // Clipboard
        Cell {
            id: clipBtn
            visible: Config.showPendingIcons
            onClicked: {
                root.place(clipProxy, clipBtn);
                clipboardMenu.visible = !clipboardMenu.visible;
            }

            Glyph {
                anchors.centerIn: parent
                name: "clipboard"
            }
        }
    }

    // ---- where the menus attach (moved by place() before a menu opens) ----
    Item { id: wifiProxy;    width: 1 }
    Item { id: btProxy;      width: 1 }
    Item { id: displayProxy; width: 1 }
    Item { id: clipProxy;    width: 1 }

    WifiMenu      { id: wifiMenu;      anchorItem: wifiProxy }
    BluetoothMenu { id: btMenu;        anchorItem: btProxy }
    DisplayMenu   { id: displayMenu;   anchorItem: displayProxy }
    ClipboardMenu { id: clipboardMenu; anchorItem: clipProxy }
}
