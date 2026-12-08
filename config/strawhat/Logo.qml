import QtQuick
import QtQuick.Effects
import Quickshell

// Click toggles the niri overview
Item {
    implicitWidth: Theme.iconSize + 2
    implicitHeight: Theme.iconSize + 2
    opacity: area.containsMouse ? 0.8 : 1.0
    Behavior on opacity { NumberAnimation { duration: 100 } }

    Image {
        id: img
        anchors.fill: parent
        visible: false
        source: Quickshell.iconPath("fedora-logo-icon")
        sourceSize.width: Theme.iconSize * 2
        sourceSize.height: Theme.iconSize * 2
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        smooth: true
    }

    MultiEffect {
        anchors.fill: img
        source: img
        visible: img.status === Image.Ready
        colorization: Config.logoTint ? 1.0 : 0.0
        brightness: Config.logoTint ? Config.logoBrightness : 0.0
        colorizationColor: Theme.gold
    }

    Text {
        anchors.centerIn: parent
        visible: img.status === Image.Error || img.source == ""
        text: "F"
        color: Theme.gold
        font.pixelSize: Theme.fontSize + 2
        font.bold: true
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Niri.action("toggle-overview")
    }
}
