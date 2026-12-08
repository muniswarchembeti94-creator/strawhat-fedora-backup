import QtQuick

// Reusable interactive wrapper: hover highlight, pointer cursor, click and scroll signals
Item {
    id: root

    default property alias content: row.data
    property bool highlight: true      // draw a hover background
    property bool clickable: true      // pointer cursor
    property int padding: 6
    property int spacing: 6
    readonly property bool hovered: area.containsMouse

    signal clicked(var ev)
    signal wheeled(var ev)

    implicitWidth: row.implicitWidth + padding * 2
    implicitHeight: Theme.pillSize

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: (root.highlight && root.hovered)
            ? Qt.rgba(Theme.gold.r, Theme.gold.g, Theme.gold.b, 0.09)
            : "transparent"
        Behavior on color { ColorAnimation { duration: 100 } }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: root.spacing
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        cursorShape: root.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: m => root.clicked(m)
        onWheel: w => root.wheeled(w)
    }
}
