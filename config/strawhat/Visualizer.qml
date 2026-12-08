import QtQuick

// Bars that follow a loudness level: call feed(level) with 0..1
Row {
    id: root
    property int count: 8
    property var values: []
    spacing: 2
    implicitHeight: Theme.iconSize

    function feed(peak) {
        const level = Math.min(1, peak * 1.5);
        const out = [];
        for (let i = 0; i < root.count; i++)
            out.push(level < 0.02 ? 0 : Math.min(1, level * (0.35 + 0.65 * Math.random())));
        root.values = out;
    }

    Repeater {
        model: root.count

        delegate: Rectangle {
            required property int index
            anchors.bottom: parent.bottom
            width: 3
            height: Math.max(3, (root.values[index] ?? 0) * root.height)
            radius: 1.5
            color: Theme.gold
            Behavior on height { NumberAnimation { duration: 90 } }
        }
    }
}
