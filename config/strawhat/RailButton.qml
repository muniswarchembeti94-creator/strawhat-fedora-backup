import QtQuick

// A rounded button for the rail. Children are centred inside it.
// Like BarButton: left / middle / right clicks and the wheel are reported.
Item {
    id: root

    property bool active: false
    readonly property bool hovered: mouse.containsMouse
    default property alias content: slot.data

    signal clicked(var ev)
    signal wheeled(var ev)
    signal entered()
    signal exited()

    implicitWidth: 40
    implicitHeight: 40

    Rectangle {
        anchors.fill: parent
        radius: 13
        color: root.active ? Qt.rgba(Theme.gold.r, Theme.gold.g, Theme.gold.b, 0.18)
             : (mouse.containsMouse ? Qt.rgba(Theme.gold.r, Theme.gold.g, Theme.gold.b, 0.09) : "transparent")
        Behavior on color { ColorAnimation { duration: 100 } }
    }

    Item {
        id: slot
        anchors.fill: parent
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: m => root.clicked(m)
        onWheel: w => root.wheeled(w)
        onEntered: root.entered()
        onExited: root.exited()
    }
}
