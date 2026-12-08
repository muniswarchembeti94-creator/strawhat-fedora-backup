import QtQuick

Row {
    id: root

    required property string outputName
    spacing: 9

    Repeater {
        model: Niri.workspacesFor(root.outputName)

        delegate: Item {
            id: workspace

            required property var modelData

            readonly property bool active: modelData.is_active

            width: 18
            height: 25

            Text {
                anchors {
                    top: parent.top
                    topMargin: 3
                    horizontalCenter: parent.horizontalCenter
                }

                width: parent.width
                height: 16

                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter

                text: workspace.modelData.idx
                color: workspace.active ? Theme.text : Theme.textSecondary

                font.pixelSize: 12
                font.weight: Font.Normal
            }

            Rectangle {
                anchors {
                    horizontalCenter: parent.horizontalCenter
                    top: parent.top
                    topMargin: 20
                }

                width: workspace.active ? 13 : 0
                height: 2
                radius: 1
                color: Theme.gold

                Behavior on width {
                    NumberAnimation { duration: 140 }
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Niri.focusWorkspace(workspace.modelData.idx)
            }
        }
    }
}
