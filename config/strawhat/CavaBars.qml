import QtQuick

Row {
    id: root
    property var values: []     // 0..1 per bar
    spacing: 2
    height: Theme.iconSize

    Repeater {
        model: Config.cavaBars

        delegate: Rectangle {
            required property int index
            anchors.bottom: parent.bottom
            width: 2
            height: Math.max(2, (root.values[index] ?? 0) * root.height)
            radius: 1
            color: Theme.gold
        }
    }
}
