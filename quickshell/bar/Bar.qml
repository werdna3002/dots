import Quickshell
import Quickshell.I3
import Quickshell.Io
import Quickshell.Services.UPower
import QtQuick

PanelWindow {
    id: bar

    required property var modelData
    screen: modelData

    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: 40
    color: "transparent"

    // Whether this monitor's dashboard is showing; the status pill toggles it
    property bool dashboardOpen: false
    // Whether the media popover (left-click the track) is showing
    property bool mediaOpen: false

    Dashboard {
        screen: bar.screen
        open: bar.dashboardOpen
        onCloseRequested: bar.dashboardOpen = false
    }

    MediaPopup {
        screen: bar.screen
        visible: bar.mediaOpen
        onCloseRequested: bar.mediaOpen = false
    }

    function run(cmd) {
        Quickshell.execDetached(["sh", "-c", cmd]);
    }

    // ── Left: workspaces + scratchpad ────────────────────────────────
    Row {
        anchors.left: parent.left
        anchors.leftMargin: 4
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        Pill {
            hpad: 5
            spacing: 4

            Repeater {
                // Only this monitor's workspaces, in numeric order
                model: I3.workspaces.values
                    .filter(w => w.monitor && w.monitor.name === bar.screen.name)
                    .sort((a, b) => a.number - b.number)

                Rectangle {
                    id: ws
                    required property var modelData
                    readonly property var icons: ({ "1": "", "2": "", "3": "", "4": "", "5": "" })

                    implicitWidth: label.implicitWidth + 20
                    implicitHeight: 22
                    radius: 11
                    color: modelData.focused ? Theme.accent : wsMouse.containsMouse ? Theme.pillHover : "transparent"
                    Behavior on color { ColorAnimation { duration: 150 } }

                    BarText {
                        id: label
                        anchors.centerIn: parent
                        color: ws.modelData.focused ? Theme.accentFg : wsMouse.containsMouse ? Theme.fg : Theme.dim
                        text: ws.modelData.urgent ? ""
                            : ws.modelData.focused ? ""
                            : ws.icons[ws.modelData.name] ?? ""
                    }

                    MouseArea {
                        id: wsMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: I3.dispatch(`workspace "${ws.modelData.name}"`)
                    }
                }
            }
        }

        Pill {
            visible: SysInfo.mode !== "" && SysInfo.mode !== "default"

            BarText {
                color: Theme.red
                font.italic: true
                text: SysInfo.mode
            }
        }

        Pill {
            visible: SysInfo.scratchpad > 0

            BarText {
                color: Theme.yellow
                text: ` ${SysInfo.scratchpad}`

                MouseArea {
                    anchors.fill: parent
                    onClicked: bar.run(`~/.local/bin/scratchpad-menu '${bar.screen.name}'`)
                }
            }
        }
    }

    // ── Center: now playing ──────────────────────────────────────────────
    Pill {
        id: media

        readonly property var player: Media.player
        readonly property bool playing: Media.playing

        anchors.centerIn: parent
        visible: player !== null

        BarText {
            visible: media.player !== null
            leftPadding: 6
            rightPadding: 6
            color: media.playing ? Theme.green : Theme.dim
            font.italic: !media.playing
            text: {
                if (!media.player) return "";
                const track = `${media.player.trackArtist} - ${media.player.trackTitle}`;
                const icon = media.playing ? "" : "\u{f03e4}";
                const full = `${icon} ${track}`;
                return full.length > 45 ? full.slice(0, 44) + "…" : full;
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                onClicked: mouse => {
                    if (mouse.button === Qt.MiddleButton) media.player.previous();
                    else if (mouse.button === Qt.RightButton) media.player.next();
                    else bar.mediaOpen = !bar.mediaOpen;
                }
            }
        }
    }

    // ── Right: hardware drawer, status, clock, power ─────────────────
    Row {
        anchors.right: parent.right
        anchors.rightMargin: 4
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        // Power profile icon; hover slides CPU and memory out to the left
        Pill {
            id: hardware

            HoverHandler { id: hwHover }

            Item {
                implicitWidth: hwHover.hovered ? drawer.implicitWidth : 0
                implicitHeight: drawer.implicitHeight
                clip: true
                Behavior on implicitWidth { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }

                Row {
                    id: drawer
                    anchors.right: parent.right

                    BarText { leftPadding: 6; rightPadding: 6; color: Theme.blue; text: ` ${SysInfo.cpu}%` }
                    BarText { leftPadding: 6; rightPadding: 6; color: Theme.accent; text: `\u{f035b} ${SysInfo.mem}%` }
                }
            }

            BarText {
                readonly property var profiles: PowerProfiles.hasPerformanceProfile
                    ? [PowerProfile.PowerSaver, PowerProfile.Balanced, PowerProfile.Performance]
                    : [PowerProfile.PowerSaver, PowerProfile.Balanced]

                leftPadding: 6
                rightPadding: 6
                color: Theme.yellow
                text: PowerProfiles.profile === PowerProfile.Performance ? ""
                    : PowerProfiles.profile === PowerProfile.PowerSaver ? ""
                    : ""

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        const i = parent.profiles.indexOf(PowerProfiles.profile);
                        PowerProfiles.profile = parent.profiles[(i + 1) % parent.profiles.length];
                    }
                }
            }
        }

        // Network, audio and battery share one pill; clicking it opens the dashboard
        Pill {
            TapHandler {
                onTapped: bar.dashboardOpen = !bar.dashboardOpen
            }

            BarText {
                leftPadding: 6
                rightPadding: 6
                color: SysInfo.net === "disconnected" ? Theme.red : Theme.cyan
                text: SysInfo.net === "wifi" ? "" : SysInfo.net === "ethernet" ? "\u{f0200}" : "\u{f05aa}"
            }

            BarText {
                leftPadding: 6
                rightPadding: 6
                color: SysInfo.muted ? Theme.red : Theme.gold
                text: SysInfo.muted ? "\u{f075f}"
                    : `${SysInfo.volume < 34 ? "\uf026" : SysInfo.volume < 67 ? "\uf027" : "\uf028"} ${SysInfo.volume}%`

                // Wheel only; clicks fall through to the pill's TapHandler
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.NoButton
                    onWheel: wheel => SysInfo.setVolume(SysInfo.volume + (wheel.angleDelta.y > 0 ? 5 : -5))
                }
            }

            BarText {
                readonly property int pct: SysInfo.battery
                readonly property string status: SysInfo.batteryStatus

                visible: pct >= 0
                leftPadding: 6
                rightPadding: 6
                color: pct <= 15 ? Theme.red : pct <= 30 ? Theme.yellow : Theme.green
                text: {
                    if (status === "Charging") return `\u{f0084} ${pct}%`;
                    if (status === "Full") return "";
                    if (status === "Not charging") return "";
                    if (pct <= 15) return `\u{f007a} ${pct}%`;
                    if (pct <= 30) return `\u{f0083} ${pct}%`;
                    const icons = ["", "", "", "", ""];
                    return `${icons[Math.min(4, Math.floor(pct / 20))]} ${pct}%`;
                }
            }
        }

        // Click toggles between time and date, like waybar's format-alt
        Pill {
            id: clockPill
            property bool showDate: false

            SystemClock {
                id: clock
                precision: SystemClock.Minutes
            }

            BarText {
                color: Theme.accent
                font.bold: true
                text: Qt.formatDateTime(clock.date, clockPill.showDate ? "yyyy-MM-dd" : "hh:mm")

                MouseArea {
                    anchors.fill: parent
                    onClicked: clockPill.showDate = !clockPill.showDate
                }
            }
        }

        Rectangle {
            implicitWidth: powerIcon.implicitWidth + 24
            implicitHeight: 30
            radius: 15
            color: powerMouse.containsMouse ? Theme.pillPressed : Theme.pillHover

            BarText {
                id: powerIcon
                anchors.centerIn: parent
                color: powerMouse.containsMouse ? Theme.orange : Theme.red
                text: ""
            }

            MouseArea {
                id: powerMouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: bar.run(`~/.local/bin/power-menu '${bar.screen.name}'`)
            }
        }
    }
}
