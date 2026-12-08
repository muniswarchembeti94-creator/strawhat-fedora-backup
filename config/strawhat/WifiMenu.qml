import QtQuick
import Quickshell
import Quickshell.Networking
import Quickshell.Io

// Wi-Fi menu: Wi-Fi switch, network list, connect / disconnect / forget, password prompt
PopupWindow {
    id: root

    required property var anchorItem        // the bar button that opens this menu
    property double lastHidden: 0
    property var trying: null               // network we just asked to connect
    property var needPassword: null         // network waiting for a password

    readonly property bool wifiOn: Networking.wifiEnabled
    readonly property bool hardwareBlocked: !Networking.wifiHardwareEnabled
    readonly property var device: (Networking.devices?.values ?? []).find(d => d.type === DeviceType.Wifi) ?? null
    readonly property string view: !root.device ? "none"
                                 : (root.hardwareBlocked ? "blocked" : (!root.wifiOn ? "off" : "on"))

    // Connected first, then saved, then by signal strength
    readonly property var networks: {
        const list = (root.device?.networks?.values ?? []).filter(n => n.name !== "");
        list.sort((a, b) => (b.connected - a.connected) || (b.known - a.known)
                            || (Math.round(b.signalStrength * 10) - Math.round(a.signalStrength * 10))
                            || a.name.localeCompare(b.name));
        return list;
    }

    function levelOf(n) {
        return Math.max(1, Math.round(n.signalStrength * 3));
    }

    function statusOf(n) {
        if (n.stateChanging) return "Working…";
        if (n.connected) return "Connected";
        if (n.known) return "Saved";
        return "";
    }

    function activate(n) {
        root.needPassword = null;
        if (n.connected) {
            n.disconnect();
            return;
        }
        root.trying = n;
        n.connect();
    }

    function submitPassword(psk) {
        const n = root.needPassword;
        if (!n || psk === "") return;
        root.needPassword = null;
        root.trying = n;
        n.connectWithPsk(psk);
    }

    // Typing inside a popup does not work on every setup, so the password is asked with Rofi
    property var pendingNetwork: null

    function askPassword(n) {
        root.pendingNetwork = n;
        root.visible = false;
        askProc.command = ["sh", "-c",
            "exec rofi -dmenu -password -p \"$1\" -config \"$HOME/.config/rofi/config.rasi\" </dev/null",
            "sh", "Wi-Fi password for " + n.name];
        askProc.running = true;
    }

    Process {
        id: askProc
        stdout: StdioCollector {
            id: pwOut
            onStreamFinished: {
                const psk = pwOut.text.replace(/\n$/, "");
                const n = root.pendingNetwork;
                root.pendingNetwork = null;
                if (n && psk !== "") {
                    root.trying = n;
                    n.connectWithPsk(psk);
                }
                if (root.device && !root.visible) root.device.scannerEnabled = false;
            }
        }
    }

    // A saved network connects straight away; a new secured one asks for its password
    Connections {
        target: root.trying
        ignoreUnknownSignals: true
        function onConnectionFailed(reason) {
            if (reason === ConnectionFailReason.NoSecrets)
                root.askPassword(root.trying);
        }
    }

    anchor.item: root.anchorItem
    anchor.edges: Config.layoutMode === "vertical" ? (Edges.Right | Edges.Bottom) : (Theme.barAtTop ? (Edges.Bottom | Edges.Right) : (Edges.Top | Edges.Right))
    anchor.gravity: Config.layoutMode === "vertical" ? (Edges.Right | Edges.Top) : (Theme.barAtTop ? (Edges.Bottom | Edges.Left) : (Edges.Top | Edges.Left))
    grabFocus: Config.popupGrabFocus

    implicitWidth: 320
    implicitHeight: panel.implicitHeight
    color: "transparent"
    visible: false

    onVisibleChanged: {
        // scan only while the menu is open (and while a password is being asked)
        if (root.device && (visible || root.pendingNetwork === null))
            root.device.scannerEnabled = visible;
        if (!visible) {
            root.lastHidden = Date.now();
            root.trying = null;
            root.needPassword = null;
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

            // Header: title + Wi-Fi switch
            Item {
                width: parent.width
                height: 24

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Wi-Fi"
                    color: Theme.text
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 38
                    height: 20
                    radius: 10
                    opacity: root.hardwareBlocked ? 0.4 : 1.0
                    color: root.wifiOn ? Theme.gold : Theme.surfaceHighest
                    Behavior on color { ColorAnimation { duration: 120 } }

                    Rectangle {
                        y: 3
                        x: root.wifiOn ? parent.width - width - 3 : 3
                        width: 14
                        height: 14
                        radius: 7
                        color: root.wifiOn ? Theme.textOnGold : Theme.textSecondary
                        Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        enabled: !root.hardwareBlocked
                        onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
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
                visible: root.view === "none"
                width: parent.width
                text: "No Wi-Fi adapter found"
                color: Theme.textSecondary
                font.pixelSize: Theme.fontSize
                horizontalAlignment: Text.AlignHCenter
            }
            Text {
                visible: root.view === "blocked"
                width: parent.width
                wrapMode: Text.WordWrap
                text: "Wi-Fi is switched off by a hardware switch"
                color: Theme.textSecondary
                font.pixelSize: Theme.fontSize
                horizontalAlignment: Text.AlignHCenter
            }
            Text {
                visible: root.view === "off"
                width: parent.width
                text: "Wi-Fi is off"
                color: Theme.textSecondary
                font.pixelSize: Theme.fontSize
                horizontalAlignment: Text.AlignHCenter
            }
            Text {
                visible: root.view === "on" && root.networks.length === 0
                width: parent.width
                text: "Looking for networks…"
                color: Theme.textSecondary
                font.pixelSize: Theme.fontSize
                horizontalAlignment: Text.AlignHCenter
            }

            // Network list
            ListView {
                id: list
                visible: root.view === "on" && root.networks.length > 0
                width: parent.width
                height: visible ? Math.min(contentHeight, 260) : 0
                clip: true
                spacing: 2
                interactive: contentHeight > height
                model: root.networks

                delegate: Rectangle {
                    id: item
                    required property var modelData

                    width: list.width
                    height: 40
                    radius: 8
                    color: area.containsMouse ? Theme.surfaceHigh : "transparent"

                    WifiIcon {
                        id: sig
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        level: root.levelOf(item.modelData)
                        color: item.modelData.connected ? Theme.gold : Theme.text
                    }

                    Item {
                        id: rightBox
                        anchors.right: parent.right
                        anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        width: 80
                        height: 16

                        Text {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            visible: !forgetText.visible
                            text: root.statusOf(item.modelData)
                            color: item.modelData.connected ? Theme.gold : Theme.textSecondary
                            font.pixelSize: 12
                        }
                        Text {
                            id: forgetText
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            visible: area.containsMouse && item.modelData.known && !item.modelData.connected
                            text: "Forget"
                            color: Theme.error
                            font.pixelSize: 12
                        }
                    }

                    Text {
                        anchors.left: sig.right
                        anchors.leftMargin: 10
                        anchors.right: rightBox.left
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        text: item.modelData.name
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
                    // drawn after the row area, so it receives its own clicks
                    MouseArea {
                        anchors.fill: rightBox
                        enabled: forgetText.visible
                        cursorShape: Qt.PointingHandCursor
                        onClicked: item.modelData.forget()
                    }
                }
            }

            // Password prompt for a new secured network
            Rectangle {
                id: prompt
                visible: root.needPassword !== null
                width: parent.width
                height: visible ? promptCol.implicitHeight + 20 : 0
                radius: 10
                color: Theme.surfaceElevated
                border.width: 1
                border.color: Theme.barBorder

                onVisibleChanged: {
                    if (visible) {
                        field.text = "";
                        field.forceActiveFocus();
                    }
                }

                Column {
                    id: promptCol
                    x: 10
                    y: 10
                    width: parent.width - 20
                    spacing: 8

                    Text {
                        width: parent.width
                        elide: Text.ElideRight
                        text: "Password for " + (root.needPassword ? root.needPassword.name : "")
                        color: Theme.text
                        font.pixelSize: Theme.fontSize
                    }

                    Rectangle {
                        width: parent.width
                        height: 30
                        radius: 8
                        color: Theme.background
                        border.width: 1
                        border.color: field.activeFocus ? Theme.gold : Theme.outline

                        TextInput {
                            id: field
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            verticalAlignment: TextInput.AlignVCenter
                            echoMode: TextInput.Password
                            color: Theme.text
                            selectByMouse: true
                            clip: true
                            font.pixelSize: Theme.fontSize
                            onAccepted: root.submitPassword(field.text)
                            Keys.onEscapePressed: root.needPassword = null
                        }
                    }

                    Row {
                        spacing: 8

                        Rectangle {
                            width: 84
                            height: 28
                            radius: 14
                            color: Theme.gold
                            Text {
                                anchors.centerIn: parent
                                text: "Connect"
                                color: Theme.textOnGold
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.submitPassword(field.text)
                            }
                        }
                        Rectangle {
                            width: 84
                            height: 28
                            radius: 14
                            color: Theme.surfaceHigh
                            Text {
                                anchors.centerIn: parent
                                text: "Cancel"
                                color: Theme.text
                                font.pixelSize: 12
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.needPassword = null
                            }
                        }
                    }
                }
            }
        }
    }
}
