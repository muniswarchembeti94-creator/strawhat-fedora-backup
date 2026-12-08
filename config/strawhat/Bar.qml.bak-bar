import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: bar
    required property var modelData
    screen: modelData

    anchors {
        left: true
        right: true
        top: true
    }

    margins {
        left: 8
        right: 8
        top: 2
    }

    exclusionMode: ExclusionMode.Auto
    implicitHeight: 38
    color: "transparent"

    WlrLayershell.namespace: "strawhat:bar"
    WlrLayershell.keyboardFocus: status.clipboardOpen ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    Rectangle {
        anchors.fill: parent
        radius: 13
        color: "#E60B1213"
        border.width: 0
        border.color: "transparent"

        // LEFT: Fedora logo + workspaces
        Row {
            anchors.left: parent.left
            anchors.leftMargin: 15
            anchors.verticalCenter: parent.verticalCenter
            spacing: 13

            Logo {
                anchors.verticalCenter: parent.verticalCenter
            }

            Rectangle {
                width: 1
                height: 20
                color: "#80648E75"
                anchors.verticalCenter: parent.verticalCenter
            }

            Workspaces {
                anchors.verticalCenter: parent.verticalCenter
                outputName: bar.screen.name
            }

            FocusedWindow {
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        // CENTRE: Balanced around the clock
        Item {
            id: centreGroup
            anchors.centerIn: parent
            width: centreRow.implicitWidth
            height: parent.height

            Row {
                id: centreRow
                anchors.centerIn: parent
                spacing: 24

                Loader {
                    id: musicLoader
                    source: "Music.qml"
                    anchors.verticalCenter: parent.verticalCenter
                }

                Clock {
                    id: centreClock
                    anchors.verticalCenter: parent.verticalCenter
                }

                Loader {
                    id: weatherLoader
                    source: "WeatherWidget.qml"
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }

        // RIGHT: System components
        Status { id: status
            anchors.right: parent.right
            anchors.rightMargin: 15
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
