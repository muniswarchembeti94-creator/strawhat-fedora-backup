import QtQuick
import Quickshell

// Stacked: hours over minutes, then day over month.
// Click the date to see the month name over the year; click again to go back.
Column {
    id: root
    spacing: 9
    property bool alt: false

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // time
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: -1

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clock.date, "HH")
            color: Theme.text
            font.family: "monospace"
            font.pixelSize: 16
            font.weight: Font.Bold
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clock.date, "mm")
            color: Theme.text
            font.family: "monospace"
            font.pixelSize: 16
            font.weight: Font.Bold
        }
    }

    // date
    Item {
        anchors.horizontalCenter: parent.horizontalCenter
        implicitWidth: dateStack.implicitWidth + 8
        implicitHeight: dateStack.implicitHeight + 6
        width: implicitWidth
        height: implicitHeight

        Column {
            id: dateStack
            anchors.centerIn: parent
            spacing: -1

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDateTime(clock.date, root.alt ? "MMM" : "dd")
                color: Theme.gold
                font.family: "monospace"
                font.pixelSize: 15
                font.weight: Font.Bold
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDateTime(clock.date, root.alt ? "yy" : "MM")
                color: Theme.gold
                font.family: "monospace"
                font.pixelSize: 15
                font.weight: Font.Bold
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.alt = !root.alt
        }
    }
}
