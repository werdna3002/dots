// Now-playing card: cover art, title/artist, seekable progress and
// prev / play-pause / next. Used by MediaPopup and the dashboard.
import QtQuick

Rectangle {
    id: card

    readonly property var player: Media.player
    // Set by the owner while the card is actually on screen; runs cava
    property bool visualiserActive: false

    function fmt(secs) {
        secs = Math.max(0, Math.floor(secs));
        return `${Math.floor(secs / 60)}:${String(secs % 60).padStart(2, "0")}`;
    }

    implicitHeight: content.implicitHeight + 24
    radius: 14
    color: Theme.glassPill

    Column {
        id: content
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        // Round cover with the spectrum ring, title and artist underneath
        CoverVisualiser {
            anchors.horizontalCenter: parent.horizontalCenter
            active: card.visualiserActive
        }

        Column {
            width: parent.width
            spacing: 2

            BarText {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                font.bold: true
                font.pixelSize: 15
                text: card.player?.trackTitle || "Nothing playing"
            }
            BarText {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                color: Theme.dim
                text: card.player?.trackArtist ?? ""
            }
            BarText {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                color: Theme.dim
                font.pixelSize: 11
                text: card.player?.identity ?? ""
            }
        }

        // Progress; click or drag to seek when the player allows it
        Column {
            visible: (card.player?.lengthSupported ?? false) && card.player.length > 0
            width: parent.width
            spacing: 2

            DashSlider {
                width: parent.width
                value: card.player ? Math.min(1, card.player.position / card.player.length) : 0
                fillColor: Media.playing ? Theme.green : Theme.dim
                onMoved: v => {
                    if (card.player?.canSeek) card.player.position = v * card.player.length;
                }
            }

            Item {
                width: parent.width
                height: elapsed.implicitHeight

                BarText {
                    id: elapsed
                    color: Theme.dim
                    font.pixelSize: 11
                    text: card.fmt(card.player?.position ?? 0)
                }
                BarText {
                    anchors.right: parent.right
                    color: Theme.dim
                    font.pixelSize: 11
                    text: card.fmt(card.player?.length ?? 0)
                }
            }
        }

        // Transport buttons
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 16

            Repeater {
                model: [
                    { icon: "\u{f04ae}", enabled: card.player?.canGoPrevious ?? false, action: () => card.player.previous() },
                    { icon: Media.playing ? "\u{f03e4}" : "\u{f040a}", enabled: card.player?.canTogglePlaying ?? false, action: () => card.player.togglePlaying() },
                    { icon: "\u{f04ad}", enabled: card.player?.canGoNext ?? false, action: () => card.player.next() },
                ]

                Rectangle {
                    id: btn
                    required property var modelData
                    required property int index
                    readonly property bool main: index === 1

                    width: main ? 40 : 32
                    height: width
                    radius: width / 2
                    color: main ? Theme.accent : btnMouse.containsMouse ? Theme.pillHover : "transparent"
                    opacity: modelData.enabled ? 1 : 0.4
                    anchors.verticalCenter: parent.verticalCenter

                    BarText {
                        anchors.centerIn: parent
                        text: btn.modelData.icon
                        color: btn.main ? Theme.accentFg : Theme.fg
                        font.pixelSize: btn.main ? 20 : 16
                    }

                    MouseArea {
                        id: btnMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: btn.modelData.enabled
                        onClicked: btn.modelData.action()
                    }
                }
            }
        }
    }
}
