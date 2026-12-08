import QtQuick

// Vertical dots; the workspace you are on is a tall pill.
// Click a dot to switch; scroll over them to move between workspaces.
Item {
    id: root
    required property string outputName
    property real lastWheel: 0

    implicitWidth: 26
    implicitHeight: col.implicitHeight

    Column {
        id: col
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 0

        Repeater {
            model: Niri.workspacesFor(root.outputName)

            delegate: Item {
                id: dot
                required property var modelData
                readonly property bool active: modelData.is_active
                readonly property bool urgent: modelData.is_urgent

                anchors.horizontalCenter: parent.horizontalCenter
                width: 26
                height: (active ? 24 : 8) + 10

                Behavior on height {
                    NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: dot.active ? 8 : (area.containsMouse ? 10 : 8)
                    height: dot.active ? 24 : (area.containsMouse ? 10 : 8)
                    radius: width / 2
                    color: dot.active ? Theme.gold
                         : (dot.urgent ? "#e0524a"
                         : (area.containsMouse ? Theme.textSecondary
                         : Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.28)))
                    Behavior on color { ColorAnimation { duration: 120 } }
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Niri.focusWorkspace(dot.modelData.idx)
                }
            }
        }
    }

    // Wheel only: passes clicks through to the dots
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
