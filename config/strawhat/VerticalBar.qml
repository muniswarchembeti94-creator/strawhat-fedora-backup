import QtQuick
import Quickshell
import Quickshell.Wayland

// Vertical layout, one per screen.
//
// One window covers the whole screen and draws the frame, the rail and the popouts. Only the
// rail and the open popout take input (see `mask`); everything else falls through to the
// windows underneath. Four invisible 1px windows reserve the work area for niri.
Scope {
    id: root

    required property var modelData

    // look
    readonly property int railW: 64
    readonly property int frameEdge: 7
    readonly property int holeRadius: 24
    readonly property bool popoutsAttached: true

    EdgeReserve { screen: root.modelData; side: "left";   size: root.railW }
    EdgeReserve { screen: root.modelData; side: "top";    size: root.frameEdge }
    EdgeReserve { screen: root.modelData; side: "right";  size: root.frameEdge }
    EdgeReserve { screen: root.modelData; side: "bottom"; size: root.frameEdge }

    PanelWindow {
        id: win
        screen: root.modelData

        anchors {
            top: true
            left: true
            right: true
            bottom: true
        }

        color: "transparent"
        exclusionMode: ExclusionMode.Normal
        exclusiveZone: -1      // cover the whole screen, ignoring the zones reserved above

        // not matched by the "strawhat" layer-rule in the niri config (it would blur and round the whole screen)
        WlrLayershell.namespace: "hat:rail"
        // only while the clipboard menu is open (its search box needs the keyboard)
        WlrLayershell.keyboardFocus: rail.clipboardOpen ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

        mask: Region {
            Region { item: rail }
            Region { item: popouts.maskItem }
        }

        ScreenFrame {
            anchors.fill: parent
            railW: root.railW
            edge: root.frameEdge
            radius: root.holeRadius
        }

        PopoutHost {
            id: popouts
            anchors.fill: parent
            wallX: root.railW
            inset: root.frameEdge + root.holeRadius
            attached: root.popoutsAttached
        }

        Rail {
            id: rail
            anchors {
                left: parent.left
                top: parent.top
                bottom: parent.bottom
            }
            width: root.railW
            outputName: root.modelData.name
            current: popouts.current

            onRequest: (name, cy) => popouts.open(name, cy)
            onPeek: (name, cy) => popouts.hoverOpen(name, cy)
            onUnpeek: popouts.scheduleClose()
        }
    }
}
