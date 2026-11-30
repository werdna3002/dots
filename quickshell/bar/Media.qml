// Picks the MPRIS player the bar and media cards follow: Spotify if it's
// running, otherwise whatever is playing, otherwise the first player.
pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import QtQuick

Singleton {
    readonly property var players: Mpris.players.values
    readonly property var player: players.find(p => p.identity.toLowerCase().includes("spotify"))
        ?? players.find(p => p.isPlaying)
        ?? players[0]
        ?? null
    readonly property bool playing: player?.isPlaying ?? false

    // Cover art as a URL Image can load. Qt here has no TLS backend, so https
    // art (Spotify's) is fetched with curl into ~/.cache and shown from there.
    readonly property string remoteArt: player?.trackArtUrl ?? ""
    property string artUrl: ""

    onRemoteArtChanged: {
        if (!remoteArt.startsWith("https://")) {
            artUrl = remoteArt;
            return;
        }
        const file = `${Quickshell.env("HOME")}/.cache/quickshell-art/${remoteArt.split("/").pop()}`;
        artUrl = "";
        artFetch.target = file;
        artFetch.command = ["sh", "-c", 'test -s "$2" || curl -sfL --create-dirs -o "$2" "$1"', "sh", remoteArt, file];
        artFetch.running = true;
    }

    Process {
        id: artFetch
        property string target
        onExited: code => {
            if (code === 0) Media.artUrl = "file://" + target;
        }
    }

    // MPRIS doesn't push position updates, so poke it once a second while
    // playing; anything bound to player.position then refreshes
    Timer {
        interval: 1000
        repeat: true
        running: Media.playing
        onTriggered: Media.player.positionChanged()
    }
}
