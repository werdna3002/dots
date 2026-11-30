// Notification centre data, read from mako (it stays the notification
// daemon, so bluebubbles-mako keeps working). Polled while the sidebar is
// open via refresh().
//
// mako can't delete history entries, so "clearing" just hides them here:
// clearedUpTo hides every id at or below it, hidden holds single dismissals.
pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property var active: []    // still on screen in mako
    property var history: []   // expired / dismissed in mako
    property int clearedUpTo: 0
    property var hidden: ({})

    // Newest first, active ones on top, minus anything cleared here
    readonly property var items: active.map(n => Object.assign({ live: true }, n))
        .concat(history.map(n => Object.assign({ live: false }, n)))
        .filter(n => n.id > clearedUpTo && !hidden[n.id])

    function refresh() {
        if (!proc.running) proc.running = true;
    }

    function dismiss(n) {
        if (n.live) Quickshell.execDetached(["makoctl", "dismiss", "-n", String(n.id)]);
        hidden = Object.assign({}, hidden, { [n.id]: true });
    }

    function clearAll() {
        Quickshell.execDetached(["makoctl", "dismiss", "--all"]);
        clearedUpTo = Math.max(0, ...active.concat(history).map(n => n.id));
        hidden = {};
    }

    // Only live notifications can still run their default action
    function invoke(n) {
        if (n.live && n.actions && "default" in n.actions)
            Quickshell.execDetached(["makoctl", "invoke", "-n", String(n.id), "default"]);
    }

    Process {
        id: proc
        command: ["sh", "-c", 'printf \'{"active":\'; makoctl list -j; printf \',"history":\'; makoctl history -j; printf "}"']
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const data = JSON.parse(text);
                    root.active = data.active;
                    root.history = data.history;
                    // mako restarted and ids began again from 1
                    const maxId = Math.max(0, ...data.active.concat(data.history).map(n => n.id));
                    if (maxId < root.clearedUpTo) root.clearedUpTo = 0;
                } catch (e) {}
            }
        }
    }
}
