// StrawHat vertical shell (stage 2)
import QtQuick

// The horizontal bar's workspace numbers with the gold underline, stacked top to bottom.
// Click to switch, scroll to move between workspaces.
Item {
    id: root

    required property string outputName
    property real lastWheel: 0

    implicitWidth: 44
    implicitHeight: col.implicitHeight

    Column {
        id: col
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 2

        Repeater {
            model: Niri.workspacesFor(root.outputName)

            delegate: Item {
                id: ws
                required property var modelData
                readonly property bool active: modelData.is_active
                readonly property bool urgent: modelData.is_urgent

                width: 44
                height: 30

                Rectangle {
                    anchors.fill: parent
                    radius: 10
                    color: area.containsMouse ? Qt.rgba(Theme.gold.r, Theme.gold.g, Theme.gold.b, 0.09) : "transparent"
                    Behavior on color { ColorAnimation { duration: 100 } }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 5
                    text: ws.modelData.idx
                    color: ws.urgent ? Theme.red : (ws.active ? Theme.text : Theme.textSecondary)
                    font.pixelSize: 13
                    font.weight: ws.active ? Font.DemiBold : Font.Normal
                }

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 23
                    width: ws.active ? 14 : 0
                    height: 2
                    radius: 1
                    color: Theme.gold
                    Behavior on width { NumberAnimation { duration: 140 } }
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Niri.focusWorkspace(ws.modelData.idx)
                }
            }
        }
    }

    // wheel only: clicks fall through to the numbers
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        onWheel: w => {
            const now = Date.now();
            if (now - root.lastWheel < 150) return;
            root.lastWheel = now;
            Niri.action(w.angleDelta.y < 0 ? "focus-workspace-down" : "focus-workspace-up");
        }
    }
}
