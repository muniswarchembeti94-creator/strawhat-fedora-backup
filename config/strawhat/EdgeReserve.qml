import QtQuick
import Quickshell
import Quickshell.Wayland

// Invisible 1px window whose only job is to reserve room on one screen edge.
// The rail window covers the whole screen (frame + rail + popouts), so the work area
// that niri gives to application windows has to be reserved separately.
//
// Technique from ZenoShell (MIT, (c) 2026 Mousa): https://github.com/mohamedmousamm777-eng/ZenoShell
PanelWindow {
    id: win

    property string side: "left"      // left | top | right | bottom
    property int size: 8

    anchors {
        left: side !== "right"
        right: side !== "left"
        top: side !== "bottom"
        bottom: side !== "top"
    }

    implicitWidth: 1
    implicitHeight: 1
    color: "transparent"
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: size

    // no input at all
    mask: Region {}

    // does not match the "strawhat" layer-rule in the niri config
    WlrLayershell.namespace: "hat:reserve"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
}
