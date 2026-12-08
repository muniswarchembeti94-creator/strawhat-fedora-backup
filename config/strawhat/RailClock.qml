// StrawHat vertical shell (stage 2)
import QtQuick
import Quickshell

// The horizontal bar's clock, stacked: hours over minutes, then weekday over day.
// Click to switch the date to month over year, like the horizontal bar's long date.
Item {
    id: root

    property bool longDate: false

    implicitWidth: 52
    implicitHeight: col.implicitHeight + 14

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Rectangle {
        anchors.fill: parent
        radius: 13
        color: mouse.containsMouse ? Qt.rgba(Theme.gold.r, Theme.gold.g, Theme.gold.b, 0.09) : "transparent"
        Behavior on color { ColorAnimation { duration: 100 } }
    }

    Column {
        id: col
        anchors.centerIn: parent
        spacing: 7

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: -2

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDateTime(clock.date, "HH")
                color: Theme.text
                font.pixelSize: 17
                font.weight: Font.DemiBold
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDateTime(clock.date, "mm")
                color: Theme.text
                font.pixelSize: 17
                font.weight: Font.DemiBold
            }
        }

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 0

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDateTime(clock.date, root.longDate ? "MMM" : "ddd")
                color: Theme.textSecondary
                font.pixelSize: 11
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDateTime(clock.date, root.longDate ? "yyyy" : "d")
                color: Theme.gold
                font.pixelSize: root.longDate ? 11 : 15
                font.weight: Font.DemiBold
            }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.longDate = !root.longDate
    }
}
