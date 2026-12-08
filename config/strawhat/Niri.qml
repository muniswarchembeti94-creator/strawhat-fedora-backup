pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // ---- Workspaces ----
    property var workspaces: []
    property bool queryAgain: false

    // ---- Focused window ----
    property string focusedAppId: ""
    property string focusedTitle: ""
    property bool focusedAgain: false

    function workspacesFor(outputName) {
        return workspaces
            .filter(w => w.output === outputName)
            .sort((a, b) => a.idx - b.idx);
    }

    function focusWorkspace(idx) {
        focusProc.running = false;
        focusProc.command = ["niri", "msg", "action", "focus-workspace", String(idx)];
        focusProc.running = true;
    }

    // Run any niri action by name, e.g. "toggle-overview"
    function action(name) {
        focusProc.running = false;
        focusProc.command = ["niri", "msg", "action", name];
        focusProc.running = true;
    }

    function refresh() {
        if (query.running) { root.queryAgain = true; return; }
        query.running = true;
    }

    function refreshFocused() {
        if (focusedQuery.running) { root.focusedAgain = true; return; }
        focusedQuery.running = true;
    }

    function applyFocused(w) {
        root.focusedAppId = w?.app_id ?? "";
        root.focusedTitle = w?.title ?? "";
    }

    function handleEvent(data) {
        if (data.startsWith('{"Workspace')) {
            if (!data.startsWith('{"WorkspaceActiveWindow'))
                refresh();
        } else if (data.startsWith('{"WindowOpenedOrChanged')) {
            try {
                const w = JSON.parse(data).WindowOpenedOrChanged.window;
                if (w.is_focused) applyFocused(w);
            } catch (e) {}
        } else if (data.startsWith('{"WindowFocusChanged')
                   || data.startsWith('{"WindowClosed')
                   || data.startsWith('{"WindowsChanged')) {
            focusDebounce.restart();
        }
    }

    Process { id: focusProc }

    Process {
        id: query
        command: ["niri", "msg", "--json", "workspaces"]
        stdout: StdioCollector {
            id: collector
            onStreamFinished: {
                try {
                    root.workspaces = JSON.parse(collector.text);
                } catch (e) {
                    console.warn("strawhat: could not parse workspaces:", e);
                }
            }
        }
        onRunningChanged: {
            if (!running && root.queryAgain) { root.queryAgain = false; running = true; }
        }
    }

    Process {
        id: focusedQuery
        command: ["niri", "msg", "--json", "focused-window"]
        stdout: StdioCollector {
            id: focusedCollector
            onStreamFinished: {
                let w = null;
                try { w = JSON.parse(focusedCollector.text); } catch (e) {}
                root.applyFocused(w);
            }
        }
        onRunningChanged: {
            if (!running && root.focusedAgain) { root.focusedAgain = false; running = true; }
        }
    }

    Timer {
        id: focusDebounce
        interval: 50
        onTriggered: root.refreshFocused()
    }

    // Long-lived event stream: only wakes us when niri reports something
    Process {
        id: events
        command: ["niri", "msg", "--json", "event-stream"]
        running: true
        stdout: SplitParser {
            onRead: data => root.handleEvent(data)
        }
        onRunningChanged: if (!running) restartTimer.start()
    }

    Timer {
        id: restartTimer
        interval: 2000
        onTriggered: events.running = true
    }
}
