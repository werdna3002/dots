// Quickshell bar modelled on ~/.config/waybar; started by skwd-theme as: qs -c bar
import Quickshell
import Quickshell.Io
import QtQuick

ShellRoot {
    id: root

    // Hidden by ~/.local/bin/glass-fullscreen, so a fake-fullscreen window
    // can cover the whole output (real fullscreen drops the wallpaper/blur)
    property bool barHidden: false

    // An invisible normal window glass-fullscreen tiles in the real
    // window's place while it floats, so the layout keeps its slot
    property bool placeholder: false

    // qs ipc -c bar call bar hide|unhide|toggle ("show" is taken by qs ipc)
    IpcHandler {
        target: "bar"
        function hide(): void { root.barHidden = true }
        function unhide(): void { root.barHidden = false }
        function toggle(): void { root.barHidden = !root.barHidden }
        function hidden(): bool { return root.barHidden }
        function holdSpot(): void { root.placeholder = true }
        function releaseSpot(): void { root.placeholder = false }
    }

    FloatingWindow {
        visible: root.placeholder
        title: "glass-fullscreen-placeholder"
        color: "transparent"
        implicitWidth: 200
        implicitHeight: 200
    }

    // One bar per monitor; bars come and go with hotplugged outputs
    Variants {
        model: Quickshell.screens
        Bar { visible: !root.barHidden }
    }
}
