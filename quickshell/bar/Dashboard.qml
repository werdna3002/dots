// Sidebar dashboard, opened by clicking the network/volume/battery pill.
// Laid out after caelestia-shell's sidebar: a full-height panel that slides
// in from the right edge with a profile header, quick settings, media,
// resources, a calendar and a notification centre. Colours all come from
// Theme, so it follows the wallpaper palette like the bar does.
//
// How it works: this is a full-screen, fully transparent layer-shell surface
// on the Overlay layer. The panel sits against the right edge; a click
// anywhere else lands on the transparent background and closes it. That's
// the usual way to get "click outside to dismiss" on Sway, since
// Quickshell's focus-grab helper only works on Hyprland.
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.UPower
import QtQuick
import QtQuick.Controls

PanelWindow {
    id: dash

    // Bound by Bar.qml; closeRequested asks it to flip this back to false
    property bool open: false
    signal closeRequested()

    // 0 = hidden off the right edge, 1 = fully in. The window stays mapped
    // until the slide-out finishes.
    property real shown: open ? 1 : 0
    Behavior on shown { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
    visible: shown > 0

    onOpenChanged: if (open) Notifications.refresh()

    // Cover the whole output
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    color: "transparent"

    // Don't reserve space (windows stay put), draw above the bar, and take
    // the keyboard so Escape works
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-dashboard"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    // Click-outside catcher; also receives Escape
    MouseArea {
        anchors.fill: parent
        focus: true
        onClicked: dash.closeRequested()
        Keys.onEscapePressed: dash.closeRequested()
    }

    // Keep notifications and uptime fresh while open
    Timer {
        interval: 2000
        repeat: true
        running: dash.open
        onTriggered: {
            Notifications.refresh();
            uptimeFile.reload();
        }
    }

    FileView {
        id: uptimeFile
        path: "/proc/uptime"
    }

    // ── Reusable pieces ──────────────────────────────────────────────

    // Rounded section background
    component Section: Rectangle {
        default property alias content: sectionCol.data
        property alias spacing: sectionCol.spacing

        width: parent.width
        implicitHeight: sectionCol.implicitHeight + 24
        radius: 16
        color: Theme.glassPill

        Column {
            id: sectionCol
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10
        }
    }

    // Small heading inside a section
    component Heading: BarText {
        color: Theme.dim
        font.pixelSize: 11
        font.bold: true
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 1
    }

    // Info tile (icon + title + subtitle), two per row
    component Tile: Rectangle {
        id: tile
        property string icon
        property string title
        property string subtitle
        property color tint: Theme.fg

        width: (card.contentWidth - 10) / 2
        height: 56
        radius: 14
        color: Theme.glassPill

        Row {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 12
            spacing: 10

            BarText {
                anchors.verticalCenter: parent.verticalCenter
                text: tile.icon
                color: tile.tint
                font.pixelSize: 20
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter

                BarText { text: tile.title; font.bold: true }
                BarText {
                    text: tile.subtitle
                    color: Theme.dim
                    font.pixelSize: 11
                    // Long Wi-Fi names get cut off instead of overflowing
                    width: tile.width - 54
                    elide: Text.ElideRight
                }
            }
        }
    }

    // Slider row: icon, slider, percentage
    component SliderRow: Row {
        id: sliderRow
        property string icon
        property color tint
        property int pct
        signal iconClicked()
        signal moved(int pct)

        width: parent.width
        spacing: 10

        BarText {
            anchors.verticalCenter: parent.verticalCenter
            width: 20
            text: sliderRow.icon
            color: sliderRow.tint
            font.pixelSize: 16

            MouseArea {
                anchors.fill: parent
                onClicked: sliderRow.iconClicked()
            }
        }

        DashSlider {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 20 - 44 - parent.spacing * 2
            value: sliderRow.pct / 100
            fillColor: sliderRow.tint
            onMoved: v => sliderRow.moved(Math.round(v * 100))
        }

        BarText {
            anchors.verticalCenter: parent.verticalCenter
            width: 44
            horizontalAlignment: Text.AlignRight
            text: `${sliderRow.pct}%`
        }
    }

    // Labelled resource bar (CPU, memory, battery)
    component ResourceBar: Column {
        id: res
        property string icon
        property string label
        property int pct
        property color tint

        width: parent.width
        spacing: 4

        Item {
            width: parent.width
            height: resLabel.implicitHeight

            BarText {
                id: resLabel
                text: `${res.icon}  ${res.label}`
                color: res.tint
            }
            BarText {
                anchors.right: parent.right
                text: `${res.pct}%`
                color: Theme.dim
            }
        }

        Rectangle {
            width: parent.width
            height: 6
            radius: 3
            color: Theme.pillHover

            Rectangle {
                width: parent.width * Math.max(0, Math.min(1, res.pct / 100))
                height: parent.height
                radius: parent.radius
                color: res.tint
                Behavior on width { NumberAnimation { duration: 300 } }
            }
        }
    }

    // ── The panel ────────────────────────────────────────────────────
    Rectangle {
        id: card

        readonly property real contentWidth: width - 32

        // Below the 40px bar, full height, slid by `shown`
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.topMargin: 46
        anchors.bottomMargin: 6
        anchors.rightMargin: 4 - (1 - dash.shown) * (width + 8)
        opacity: dash.shown

        width: 380
        radius: 20
        color: Theme.glass             // translucent darkest palette colour, blurred by SwayFX
        border.color: Theme.glassEdge
        border.width: 1
        clip: true

        // Swallow clicks on the panel so they don't reach the catcher behind
        MouseArea { anchors.fill: parent }

        Flickable {
            anchors.fill: parent
            anchors.margins: 16
            contentHeight: content.implicitHeight
            boundsBehavior: Flickable.StopAtBounds
            clip: true

            Column {
                id: content
                width: parent.width
                spacing: 12

                // ── Header: avatar, user, uptime, clock ──────────────
                SystemClock {
                    id: clock
                    precision: SystemClock.Minutes
                }

                Item {
                    width: parent.width
                    height: 64

                    // ~/.face if there is one, otherwise the first letter
                    Rectangle {
                        id: avatar
                        width: 56
                        height: 56
                        radius: 28
                        anchors.verticalCenter: parent.verticalCenter
                        color: Theme.accent
                        clip: true

                        BarText {
                            anchors.centerIn: parent
                            visible: face.status !== Image.Ready
                            text: (Quickshell.env("USER") ?? "?").charAt(0).toUpperCase()
                            color: Theme.accentFg
                            font.pixelSize: 24
                            font.bold: true
                        }

                        Image {
                            id: face
                            anchors.fill: parent
                            source: "file://" + Quickshell.env("HOME") + "/.face"
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                        }
                    }

                    Column {
                        anchors.left: avatar.right
                        anchors.leftMargin: 12
                        anchors.verticalCenter: parent.verticalCenter

                        BarText {
                            text: Quickshell.env("USER") ?? ""
                            font.bold: true
                            font.pixelSize: 16
                        }
                        BarText {
                            color: Theme.dim
                            font.pixelSize: 11
                            text: {
                                const secs = parseFloat(uptimeFile.text()) || 0;
                                const h = Math.floor(secs / 3600);
                                const m = Math.floor(secs % 3600 / 60);
                                return `\u{f0954} up ${h > 0 ? h + "h " : ""}${m}m`;
                            }
                        }
                    }

                    Column {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter

                        BarText {
                            anchors.right: parent.right
                            text: Qt.formatDateTime(clock.date, "hh:mm")
                            color: Theme.accent
                            font.pixelSize: 28
                            font.bold: true
                        }
                        BarText {
                            anchors.right: parent.right
                            text: Qt.formatDateTime(clock.date, "ddd, MMM d")
                            color: Theme.dim
                        }
                    }
                }

                // ── Network and battery tiles ────────────────────────
                Row {
                    spacing: 10

                    Tile {
                        icon: SysInfo.net === "wifi" ? "\uf1eb" : SysInfo.net === "ethernet" ? "\u{f0200}" : "\u{f05aa}"
                        tint: SysInfo.net === "disconnected" ? Theme.red : Theme.cyan
                        title: SysInfo.net === "wifi" ? "Wi-Fi" : SysInfo.net === "ethernet" ? "Ethernet" : "Offline"
                        subtitle: SysInfo.net === "wifi" ? SysInfo.ssid : SysInfo.net === "ethernet" ? "Connected" : "No connection"
                    }

                    Tile {
                        icon: SysInfo.batteryStatus === "Charging" ? "\u{f0084}" : "\uf240"
                        tint: SysInfo.battery <= 15 ? Theme.red : SysInfo.battery <= 30 ? Theme.yellow : Theme.green
                        title: `${SysInfo.battery}%`
                        subtitle: SysInfo.batteryStatus
                    }
                }

                // ── Volume, brightness, power profile ────────────────
                Section {
                    Heading { text: "Controls" }

                    // Click the speaker icon to mute/unmute
                    SliderRow {
                        icon: SysInfo.muted ? "\u{f075f}" : "\uf028"
                        tint: SysInfo.muted ? Theme.dim : Theme.gold
                        pct: SysInfo.volume
                        onIconClicked: SysInfo.toggleMute()
                        onMoved: p => SysInfo.setVolume(p)
                    }

                    // Hidden until brightnessctl reports a value
                    SliderRow {
                        visible: SysInfo.brightness >= 0
                        icon: ""
                        tint: Theme.yellow
                        pct: SysInfo.brightness
                        onMoved: p => SysInfo.setBrightness(p)
                    }

                    // One button per profile, current one highlighted
                    Row {
                        width: parent.width
                        spacing: 6

                        Repeater {
                            model: [
                                { profile: PowerProfile.PowerSaver, icon: "\uf06c", label: "Saver" },
                                { profile: PowerProfile.Balanced, icon: "\uf24e", label: "Balanced" },
                                { profile: PowerProfile.Performance, icon: "\uf0e7", label: "Perf" },
                            ]

                            Rectangle {
                                required property var modelData
                                readonly property bool active: PowerProfiles.profile === modelData.profile

                                width: (parent.width - 12) / 3
                                height: 34
                                radius: 17
                                color: active ? Theme.accent : Theme.pillHover
                                // Some machines have no performance profile
                                opacity: modelData.profile !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile ? 1 : 0.4
                                Behavior on color { ColorAnimation { duration: 150 } }

                                BarText {
                                    anchors.centerIn: parent
                                    text: `${parent.modelData.icon} ${parent.modelData.label}`
                                    color: parent.active ? Theme.accentFg : Theme.fg
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    enabled: parent.opacity === 1
                                    onClicked: PowerProfiles.profile = parent.modelData.profile
                                }
                            }
                        }
                    }
                }

                // ── Now playing dropdown ─────────────────────────────
                // The header shows the track; clicking it slides the full
                // media card open. Hidden with no MPRIS player.
                Column {
                    id: mediaDrop
                    property bool open: false

                    visible: Media.player !== null
                    width: parent.width

                    Rectangle {
                        width: parent.width
                        height: 40
                        radius: 14
                        color: dropMouse.containsMouse ? Theme.pillHover : Theme.glassPill
                        Behavior on color { ColorAnimation { duration: 150 } }

                        BarText {
                            id: dropIcon
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: 12
                            text: Media.playing ? "\u{f075a}" : "\u{f03e4}"
                            color: Media.playing ? Theme.green : Theme.dim
                            font.pixelSize: 16
                        }

                        BarText {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: dropIcon.right
                            anchors.leftMargin: 10
                            anchors.right: chevron.left
                            anchors.rightMargin: 10
                            elide: Text.ElideRight
                            text: Media.player ? `${Media.player.trackTitle} — ${Media.player.trackArtist}` : ""
                        }

                        BarText {
                            id: chevron
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.right: parent.right
                            anchors.rightMargin: 12
                            text: ""
                            color: Theme.dim
                            rotation: mediaDrop.open ? 180 : 0
                            Behavior on rotation { NumberAnimation { duration: 200 } }
                        }

                        MouseArea {
                            id: dropMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: mediaDrop.open = !mediaDrop.open
                        }
                    }

                    // Body: clipped and animated between 0 and the card's height
                    Item {
                        width: parent.width
                        height: mediaDrop.open ? mediaCard.implicitHeight + 8 : 0
                        clip: true
                        Behavior on height { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

                        MediaCard {
                            id: mediaCard
                            y: 8
                            width: parent.width
                            visualiserActive: dash.visible && mediaDrop.open
                        }
                    }
                }

                // ── Resources ────────────────────────────────────────
                Section {
                    Heading { text: "Resources" }

                    ResourceBar { icon: "\uf4bc"; label: "CPU"; pct: SysInfo.cpu; tint: Theme.blue }
                    ResourceBar { icon: "\u{f035b}"; label: "Memory"; pct: SysInfo.mem; tint: Theme.accent }
                    ResourceBar {
                        visible: SysInfo.battery >= 0
                        icon: "\uf240"
                        label: "Battery"
                        pct: SysInfo.battery
                        tint: SysInfo.battery <= 15 ? Theme.red : SysInfo.battery <= 30 ? Theme.yellow : Theme.green
                    }
                }

                // ── Calendar ─────────────────────────────────────────
                Section {
                    id: calendar
                    // Month being shown; arrows move it, clicking the title resets
                    property date month: new Date(clock.date.getFullYear(), clock.date.getMonth(), 1)

                    function shift(n) {
                        month = new Date(month.getFullYear(), month.getMonth() + n, 1);
                    }

                    Item {
                        width: parent.width
                        height: monthTitle.implicitHeight

                        BarText {
                            id: monthTitle
                            anchors.centerIn: parent
                            text: Qt.formatDate(calendar.month, "MMMM yyyy")
                            font.bold: true

                            MouseArea {
                                anchors.fill: parent
                                onClicked: calendar.month = new Date(clock.date.getFullYear(), clock.date.getMonth(), 1)
                            }
                        }
                        BarText {
                            anchors.left: parent.left
                            leftPadding: 6
                            rightPadding: 6
                            text: ""
                            color: Theme.dim
                            MouseArea { anchors.fill: parent; onClicked: calendar.shift(-1) }
                        }
                        BarText {
                            anchors.right: parent.right
                            leftPadding: 6
                            rightPadding: 6
                            text: ""
                            color: Theme.dim
                            MouseArea { anchors.fill: parent; onClicked: calendar.shift(1) }
                        }
                    }

                    DayOfWeekRow {
                        width: parent.width
                        delegate: BarText {
                            required property string shortName
                            text: shortName.slice(0, 2)
                            color: Theme.dim
                            font.pixelSize: 11
                            horizontalAlignment: Text.AlignHCenter
                        }
                    }

                    MonthGrid {
                        width: parent.width
                        // Always six rows of 30px cells
                        height: 6 * 30 + 5 * spacing
                        month: calendar.month.getMonth()
                        year: calendar.month.getFullYear()
                        spacing: 2

                        delegate: Rectangle {
                            required property var model
                            readonly property bool today: model.today

                            implicitHeight: 30
                            radius: 15
                            color: today ? Theme.accent : "transparent"

                            BarText {
                                anchors.centerIn: parent
                                text: parent.model.day
                                color: parent.today ? Theme.accentFg
                                    : parent.model.month === calendar.month.getMonth() ? Theme.fg : Theme.pillPressed
                                font.bold: parent.today
                            }
                        }
                    }
                }

                // ── Notifications (from mako) ────────────────────────
                Section {
                    Item {
                        width: parent.width
                        height: clearBtn.height

                        Heading {
                            anchors.verticalCenter: parent.verticalCenter
                            text: Notifications.items.length > 0 ? `Notifications · ${Notifications.items.length}` : "Notifications"
                        }

                        Rectangle {
                            id: clearBtn
                            visible: Notifications.items.length > 0
                            anchors.right: parent.right
                            width: clearLabel.implicitWidth + 20
                            height: 26
                            radius: 13
                            color: clearMouse.containsMouse ? Theme.pillPressed : Theme.pillHover

                            BarText {
                                id: clearLabel
                                anchors.centerIn: parent
                                text: "\u{f0e8b} Clear"
                                font.pixelSize: 11
                            }

                            MouseArea {
                                id: clearMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: Notifications.clearAll()
                            }
                        }
                    }

                    BarText {
                        visible: Notifications.items.length === 0
                        width: parent.width
                        topPadding: 8
                        bottomPadding: 8
                        horizontalAlignment: Text.AlignHCenter
                        text: "\u{f009b}  All caught up"
                        color: Theme.dim
                    }

                    Repeater {
                        model: Notifications.items

                        Rectangle {
                            id: notif
                            required property var modelData
                            readonly property string iconName: modelData.app_icon ?? ""
                            readonly property string iconSource: iconName.startsWith("/") ? "file://" + iconName
                                : iconName !== "" ? Quickshell.iconPath(iconName, true) : ""

                            width: parent.width
                            height: notifRow.implicitHeight + 20
                            radius: 12
                            color: notifMouse.containsMouse ? Theme.pillPressed : Theme.pillHover
                            // Urgent ones get a red edge
                            border.width: modelData.urgency === "critical" ? 1 : 0
                            border.color: Theme.red

                            MouseArea {
                                id: notifMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: Notifications.invoke(notif.modelData)
                            }

                            Row {
                                id: notifRow
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: 10
                                spacing: 10

                                // App icon from the icon theme, or a bell
                                Item {
                                    width: 28
                                    height: 28

                                    Image {
                                        id: notifIcon
                                        anchors.fill: parent
                                        source: notif.iconSource
                                        sourceSize.width: 56
                                        sourceSize.height: 56
                                        asynchronous: true
                                    }
                                    BarText {
                                        anchors.centerIn: parent
                                        visible: notifIcon.status !== Image.Ready
                                        text: "\u{f009a}"
                                        color: notif.modelData.live ? Theme.accent : Theme.dim
                                        font.pixelSize: 18
                                    }
                                }

                                Column {
                                    width: parent.width - 28 - 20 - parent.spacing * 2
                                    spacing: 2

                                    BarText {
                                        width: parent.width
                                        elide: Text.ElideRight
                                        color: Theme.dim
                                        font.pixelSize: 10
                                        text: notif.modelData.app_name ?? notif.modelData.desktop_entry ?? "Notification"
                                    }
                                    BarText {
                                        width: parent.width
                                        elide: Text.ElideRight
                                        font.bold: true
                                        textFormat: Text.PlainText
                                        text: notif.modelData.summary ?? ""
                                    }
                                    BarText {
                                        visible: text !== ""
                                        width: parent.width
                                        wrapMode: Text.Wrap
                                        maximumLineCount: 3
                                        elide: Text.ElideRight
                                        color: Theme.dim
                                        font.pixelSize: 12
                                        textFormat: Text.PlainText
                                        text: notif.modelData.body ?? ""
                                    }
                                }

                                // Dismiss
                                BarText {
                                    width: 20
                                    text: "\u{f0156}"
                                    color: closeMouse.containsMouse ? Theme.red : Theme.dim
                                    horizontalAlignment: Text.AlignHCenter

                                    MouseArea {
                                        id: closeMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: Notifications.dismiss(notif.modelData)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
