// Spectrum data for the round cover visualiser. Runs its own cava (with
// cava-ring.conf) only while a visualiser is on screen and music is playing,
// so it costs nothing when the popup and sidebar are closed.
pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    // Visualisers bump this while they're showing
    property int users: 0
    // Bar heights, 0..1
    property var values: []

    readonly property bool running: users > 0 && Media.playing
    onRunningChanged: if (!running) values = []

    Process {
        running: root.running
        command: ["cava", "-p", Quickshell.shellDir + "/cava-ring.conf"]
        stdout: SplitParser {
            onRead: line => {
                root.values = line.split(";").filter(v => v !== "").map(v => v / 1000);
            }
        }
    }
}
