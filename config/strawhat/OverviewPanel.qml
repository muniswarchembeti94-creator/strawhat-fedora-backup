// StrawHat vertical shell (stage 2)
import QtQuick
import Quickshell

// Opened from the logo: what the horizontal bar showed on its left (the focused window)
// plus the CPU and RAM readouts.
Item {
    id: root

    implicitWidth: 272
    implicitHeight: col.implicitHeight

    readonly property var entry: Niri.focusedAppId !== ""
        ? DesktopEntries.heuristicLookup(Niri.focusedAppId) : null

    component Meter: Column {
        id: meter
        property string label: ""
        property int value: 0
        width: parent.width
        spacing: 6

        Item {
            width: parent.width
            height: lbl.implicitHeight

            Text {
                id: lbl
                text: meter.label
                color: Theme.textSecondary
                font.pixelSize: 12
            }
            Text {
                anchors.right: parent.right
                text: meter.value + "%"
                color: Theme.gold
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }
        }

        Rectangle {
            width: parent.width
            height: 5
            radius: 3
            color: Theme.surfaceHighest

            Rectangle {
                width: parent.width * Math.max(0, Math.min(1, meter.value / 100))
                height: parent.height
                radius: 3
                color: Theme.gold
                Behavior on width { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
            }
        }
    }

    Column {
        id: col
        width: parent.width
        spacing: 16

        // focused window
        Row {
            spacing: 12
            width: parent.width

            Rectangle {
                id: iconBox
                width: 42
                height: 42
                radius: 12
                color: Theme.surface

                Image {
                    anchors.centerIn: parent
                    width: 26
                    height: 26
                    sourceSize.width: 52
                    sourceSize.height: 52
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                    smooth: true
                    source: root.entry?.icon ? Quickshell.iconPath(root.entry.icon) : ""
                    visible: status === Image.Ready
                }
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - iconBox.width - 12
                spacing: 2

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    text: Niri.focusedAppId === "" ? "No focused window"
                          : (root.entry?.name ?? Niri.focusedAppId)
                    color: Theme.text
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                }
                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    visible: text !== ""
                    text: Niri.focusedTitle
                    color: Theme.textSecondary
                    font.pixelSize: 12
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 1
            color: Theme.outline
            opacity: 0.5
        }

        Meter { label: "CPU"; value: Stats.cpuPercent }
        Meter { label: "Memory"; value: Stats.ramPercent }
    }
}
