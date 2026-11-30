// Colours come from ~/.cache/skwd-theme/quickshell.json, which skwd-theme
// generates from ./theme.json (Catppuccin Mocha) recoloured to the wallpaper.
// The file is watched, so a new wallpaper restyles the bar live.
pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property int fontSize: 13

    readonly property color pill: colors.pill
    readonly property color pillHover: colors.pillHover
    readonly property color pillPressed: colors.pillPressed
    readonly property color fg: colors.fg
    readonly property color dim: colors.dim
    readonly property color accent: colors.accent
    readonly property color accentFg: colors.accentFg
    readonly property color blue: colors.blue
    readonly property color red: colors.red
    readonly property color cyan: colors.cyan
    readonly property color gold: colors.gold
    readonly property color green: colors.green
    readonly property color yellow: colors.yellow
    readonly property color orange: colors.orange

    // Frosted-glass backgrounds for the menus: SwayFX blurs what shows
    // through (layer_effects in the sway config). Kept light, because the
    // windows behind (ghostty) are tinted with these same palette colours,
    // and stacked tints quickly read as a solid colour.
    readonly property color glass: Qt.rgba(accentFg.r, accentFg.g, accentFg.b, 0.45)
    readonly property color glassPill: Qt.rgba(pill.r, pill.g, pill.b, 0.4)
    // Faint light rim, the "edge" of the glass
    readonly property color glassEdge: Qt.rgba(fg.r, fg.g, fg.b, 0.18)

    FileView {
        path: Quickshell.env("HOME") + "/.cache/skwd-theme/quickshell.json"
        watchChanges: true
        onFileChanged: reload()

        // Defaults are plain Mocha, used until skwd-theme has written the file
        JsonAdapter {
            id: colors
            property string pill: "#313244"
            property string pillHover: "#45475a"
            property string pillPressed: "#585b70"
            property string fg: "#cdd6f4"
            property string dim: "#a6adc8"
            property string accent: "#cba6f7"
            property string accentFg: "#1e1e2e"
            property string blue: "#89b4fa"
            property string red: "#f38ba8"
            property string cyan: "#89dceb"
            property string gold: "#f5c2e7"
            property string green: "#a6e3a1"
            property string yellow: "#f9e2af"
            property string orange: "#fab387"
        }
    }
}
