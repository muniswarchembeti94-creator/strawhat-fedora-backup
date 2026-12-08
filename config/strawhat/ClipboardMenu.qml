import QtQuick
import Quickshell
import Quickshell.Io

PopupWindow {
    id: root

    required property var anchorItem
    property var entries: []
    property string searchText: ""

    readonly property var filteredEntries: {
        const q = root.searchText.trim().toLowerCase();
        if (q === "") return root.entries;
        return root.entries.filter(e => e.preview.toLowerCase().includes(q));
    }

    function refresh() {
        if (!listProc.running)
            listProc.running = true;
    }

    function copyEntry(line) {
        copyProc.command = [
            "/usr/bin/sh", "-c",
            "printf '%s\\n' \"$1\" | /usr/bin/cliphist decode | /usr/bin/wl-copy",
            "sh", line
        ];
        copyProc.running = true;
        root.visible = false;
    }

    anchor.item: root.anchorItem
    anchor.edges: Config.layoutMode === "vertical" ? (Edges.Right | Edges.Bottom) : (Theme.barAtTop ? (Edges.Bottom | Edges.Right) : (Edges.Top | Edges.Right))
    anchor.gravity: Config.layoutMode === "vertical" ? (Edges.Right | Edges.Top) : (Theme.barAtTop ? (Edges.Bottom | Edges.Left) : (Edges.Top | Edges.Left))
    grabFocus: true

    implicitWidth: 340
    implicitHeight: panel.implicitHeight
    color: "transparent"
    visible: false

    onVisibleChanged: {
        if (visible) {
            root.searchText = "";
            root.refresh();
            Qt.callLater(function() { searchField.forceActiveFocus(); });
        }
    }

    Timer {
        interval: 1500
        repeat: true
        running: root.visible
        onTriggered: root.refresh()
    }

    Process {
        id: listProc
        command: ["/usr/bin/cliphist", "list"]

        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.split("\n").filter(line => line.length > 0);
                root.entries = lines.map(line => {
                    const tab = line.indexOf("\t");
                    return {
                        raw: line,
                        preview: tab >= 0 ? line.slice(tab + 1) : line
                    };
                });
            }
        }
    }

    Process {
        id: copyProc
    }

    Process {
        id: wipeProc
        command: ["/usr/bin/cliphist", "wipe"]
        onExited: {
            root.entries = [];
            root.refresh();
            Qt.callLater(function() { searchField.forceActiveFocus(); });
        }
    }

    Rectangle {
        id: panel
        anchors.fill: parent
        implicitHeight: col.implicitHeight + 28
        radius: 14
        color: Theme.barBackground
        border.width: 0
        border.color: Theme.barBorder

        HoverHandler { id: hover }

        Column {
            id: col
            x: 14
            y: 14
            width: parent.width - 28
            spacing: 10

            Item {
                width: parent.width
                height: 24

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Clipboard"
                    color: Theme.text
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 54
                    height: 24
                    radius: 12
                    color: clearArea.containsMouse ? Theme.surfaceHighest : Theme.surfaceHigh
                    visible: root.entries.length > 0

                    Text {
                        anchors.centerIn: parent
                        text: "Clear"
                        color: Theme.gold
                        font.pixelSize: 11
                    }

                    MouseArea {
                        id: clearArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: wipeProc.running = true
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: Qt.rgba(Theme.outline.r, Theme.outline.g, Theme.outline.b, 0.7)
            }

            Rectangle {
                width: parent.width
                height: 34
                radius: 8
                color: Theme.background
                border.width: 1
                border.color: searchField.activeFocus ? Theme.gold : Theme.outline

                TextInput {
                    id: searchField
                    focus: true
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.text
                    selectByMouse: true
                    clip: true
                    font.pixelSize: Theme.fontSize
                    // placeholder removed for Qt compatibility
                    onTextChanged: root.searchText = text
                    Keys.onEscapePressed: root.visible = false
                }
            }

            Text {
                visible: root.entries.length === 0
                width: parent.width
                text: "No clipboard history yet"
                color: Theme.textSecondary
                font.pixelSize: Theme.fontSize
                horizontalAlignment: Text.AlignHCenter
            }

            Text {
                visible: root.entries.length > 0 && root.filteredEntries.length === 0
                width: parent.width
                text: "No matching entries"
                color: Theme.textSecondary
                font.pixelSize: Theme.fontSize
                horizontalAlignment: Text.AlignHCenter
            }

            ListView {
                id: list
                visible: root.filteredEntries.length > 0
                width: parent.width
                height: visible ? Math.min(contentHeight, 280) : 0
                clip: true
                spacing: 2
                interactive: contentHeight > height
                model: root.filteredEntries

                delegate: Rectangle {
                    required property var modelData
                    width: list.width
                    height: 40
                    radius: 8
                    color: entryArea.containsMouse ? Theme.surfaceHigh : "transparent"

                    Text {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                        text: modelData.preview
                        color: Theme.text
                        font.pixelSize: Theme.fontSize
                    }

                    MouseArea {
                        id: entryArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.copyEntry(modelData.raw)
                    }
                }
            }
        }
    }
}
