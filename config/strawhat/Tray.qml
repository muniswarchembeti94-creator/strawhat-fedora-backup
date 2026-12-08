import QtQuick
import Quickshell
import Quickshell.Services.SystemTray

Row {
    spacing: 8

    Repeater {
        model: SystemTray.items

        delegate: Item {
            id: entry
            required property var modelData

            anchors.verticalCenter: parent.verticalCenter
            width: Theme.iconSize
            height: Theme.iconSize

            Image {
                anchors.fill: parent
                source: entry.modelData.icon
                sourceSize.width: Theme.iconSize * 2
                sourceSize.height: Theme.iconSize * 2
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                smooth: true
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                cursorShape: Qt.PointingHandCursor
                onClicked: mouse => {
                    if (mouse.button === Qt.LeftButton) entry.modelData.activate();
                    else entry.modelData.secondaryActivate();
                }
            }
        }
    }
}
