import QtQuick
import Quickshell

Row {
    id: root
    spacing: 8
    visible: Niri.focusedAppId !== ""

    readonly property var entry: Niri.focusedAppId !== ""
        ? DesktopEntries.heuristicLookup(Niri.focusedAppId) : null

    Image {
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.iconSize
        height: Theme.iconSize
        sourceSize.width: Theme.iconSize * 2
        sourceSize.height: Theme.iconSize * 2
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        smooth: true
        source: root.entry?.icon ? Quickshell.iconPath(root.entry.icon) : ""
        visible: status === Image.Ready
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: root.entry?.name ?? Niri.focusedAppId
        color: Theme.text
        font.pixelSize: Theme.fontSize
        font.weight: Font.Medium
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, Config.titleMaxWidth)
        elide: Text.ElideRight
        text: Niri.focusedTitle
        color: Theme.textSecondary
        font.pixelSize: Theme.fontSize
    }
}
