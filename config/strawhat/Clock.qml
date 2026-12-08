import QtQuick
import Quickshell

// Time (24 hour) and date. Click the date to switch between "Tue 3" and the full
// date with month and year.
Row {
    id: root
    spacing: 9
    property bool longDate: false

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    BarButton {
        anchors.verticalCenter: parent.verticalCenter
        onClicked: root.longDate = !root.longDate
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, root.longDate ? "dddd, d MMMM yyyy" : "dddd, d MMM")
            color: Theme.text
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }
    }


    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: Qt.formatDateTime(clock.date, "HH:mm")
        color: Theme.text
        font.pixelSize: 15
        font.weight: Font.DemiBold
    }
}
