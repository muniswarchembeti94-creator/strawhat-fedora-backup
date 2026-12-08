import QtQuick

// Popout manager. One panel is open at a time; it grows out of the rail at the height of the
// button that opened it, stays inside the straight part of the screen frame, and changes
// size / position smoothly when another button takes over.
//
// Fills the whole rail window; only `maskItem` (the panel body) takes input.
Item {
    id: root

    // geometry of the frame, set by the owner
    property real wallX: 64             // x of the rail wall the panels attach to
    property real inset: 31             // distance from the window top/bottom to the straight part of the wall
    property bool attached: true        // attached (fused with the rail) or detached (floating card)

    property real fillet: 18
    property real corner: 20
    property real pad: 16               // space between the panel edge and its content

    property string current: ""         // requested panel, "" = closed
    property string shown: ""           // last panel opened, kept while the panel closes
    property real anchorY: 0            // y of the button that opened it

    readonly property bool expanded: current !== ""
    property alias maskItem: bodyArea

    // ---- opening / closing ----
    function open(name, cy) {
        hoverTimer.stop()
        closeTimer.stop()
        anchorY = cy
        shown = name
        current = name
    }

    function close() {
        hoverTimer.stop()
        closeTimer.stop()
        current = ""
    }

    // pointer on a button: opens after a short pause (so passing by does nothing),
    // or switches at once if a panel is already open
    property string pendingName: ""
    property real pendingY: 0

    function hoverOpen(name, cy) {
        closeTimer.stop()
        if (current === name) return
        if (current !== "") { open(name, cy); return }
        pendingName = name
        pendingY = cy
        hoverTimer.restart()
    }

    // pointer left a button or the panel: close shortly, unless it reaches the other one
    function scheduleClose() {
        hoverTimer.stop()
        if (current !== "") closeTimer.restart()
    }

    function cancelClose() { closeTimer.stop() }

    Timer { id: hoverTimer; interval: 170; onTriggered: root.open(root.pendingName, root.pendingY) }
    Timer { id: closeTimer; interval: 350; onTriggered: root.close() }

    // ---- which panel, and how big ----
    readonly property Item activePanel: shown === "music" ? music
                                       : (shown === "overview" ? overview : null)

    readonly property real targetW: activePanel ? activePanel.implicitWidth + pad * 2 : 0
    readonly property real targetH: activePanel ? activePanel.implicitHeight + pad * 2 : 0

    // animated, but they snap while the panel is closed (so it never glides in from its old spot)
    property real pw: targetW
    property real ph: targetH
    Behavior on pw { enabled: root.reveal > 0.02; NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
    Behavior on ph { enabled: root.reveal > 0.02; NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

    // top of the panel body: centred on the button, clamped to the straight part of the wall
    readonly property real wantY: anchorY - ph / 2
    readonly property real minTop: inset + (attached ? shape.f : 0)
    readonly property real maxTop: height - inset - (attached ? shape.f : 0) - ph
    property real py: Math.max(minTop, Math.min(maxTop, wantY))
    Behavior on py { enabled: root.reveal > 0.02; NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

    property real reveal: expanded ? 1 : 0
    Behavior on reveal { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }

    // ---- drawing ----
    // The panel is wiped out of the rail: this item clips the full-size shape and grows rightwards.
    Item {
        id: wipe
        x: root.wallX - shape.overlap
        y: root.py - shape.bodyY
        width: Math.round(shape.width * root.reveal)
        height: shape.height
        clip: true
        visible: root.reveal > 0.001

        PopoutShape {
            id: shape
            bodyW: root.pw
            bodyH: root.ph
            fillet: root.fillet
            corner: root.corner
            attached: root.attached
        }

        // the part that takes input and hover (not the empty corners next to the fillets)
        Item {
            id: bodyArea
            x: shape.bodyX
            y: shape.bodyY
            width: Math.max(0, Math.min(root.pw, wipe.width - shape.bodyX))
            height: root.ph

            HoverHandler {
                onHoveredChanged: if (hovered) root.cancelClose(); else root.scheduleClose()
            }
        }

        Item {
            x: shape.bodyX
            y: shape.bodyY
            width: root.pw
            height: root.ph
            opacity: Math.max(0, (root.reveal - 0.35) / 0.65)

            MusicPanel {
                id: music
                x: root.pad
                y: root.pad
                visible: root.shown === "music"
            }

            OverviewPanel {
                id: overview
                x: root.pad
                y: root.pad
                visible: root.shown === "overview"
            }
        }
    }
}
