// Round cover art with a ring of spectrum bars around it, after
// caelestia-shell's CoverVisualiser. The owner sets `active` while it's
// actually on screen; only then does cava run.
import QtQuick
import QtQuick.Effects

Item {
    id: vis

    property bool active: false
    property real artSize: 130
    property real barLength: 26     // longest a bar can grow
    property real gap: 6            // space between the cover and the bars

    implicitWidth: artSize + (gap + barLength) * 2
    implicitHeight: implicitWidth

    // Register with Cava while showing
    property bool counted: false
    onActiveChanged: sync()
    Component.onCompleted: sync()
    Component.onDestruction: if (counted) Cava.users--

    function sync() {
        if (active && !counted) { Cava.users++; counted = true; }
        else if (!active && counted) { Cava.users--; counted = false; }
    }

    // ── Spectrum ring ────────────────────────────────────────────────
    Canvas {
        id: ring
        anchors.fill: parent

        // Repaint on every cava frame and when the palette changes
        Connections {
            target: Cava
            function onValuesChanged() { ring.requestPaint(); }
        }
        Connections {
            target: Theme
            function onAccentChanged() { ring.requestPaint(); }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();

            const values = Cava.values;
            const count = values.length || 64;
            const cx = width / 2;
            const cy = height / 2;
            const inner = vis.artSize / 2 + vis.gap;

            ctx.lineCap = "round";
            ctx.lineWidth = Math.max(2, (2 * Math.PI * inner / count) * 0.55);
            ctx.strokeStyle = String(Theme.accent);

            for (let i = 0; i < count; i++) {
                // Start at the top and go clockwise
                const angle = (i / count) * 2 * Math.PI - Math.PI / 2;
                const len = Math.max(1, (values[i] ?? 0) * vis.barLength);
                const cos = Math.cos(angle);
                const sin = Math.sin(angle);

                ctx.globalAlpha = 0.45 + 0.55 * Math.min(1, (values[i] ?? 0) * 1.5);
                ctx.beginPath();
                ctx.moveTo(cx + cos * inner, cy + sin * inner);
                ctx.lineTo(cx + cos * (inner + len), cy + sin * (inner + len));
                ctx.stroke();
            }
        }
    }

    // ── Round cover ──────────────────────────────────────────────────
    Rectangle {
        anchors.centerIn: parent
        width: vis.artSize
        height: vis.artSize
        radius: width / 2
        color: Theme.pillHover

        // Fallback note icon while there's no art (or it's loading)
        BarText {
            anchors.centerIn: parent
            visible: art.status !== Image.Ready
            text: "\u{f075a}"
            color: Theme.dim
            font.pixelSize: 48
        }
    }

    Image {
        id: art
        anchors.centerIn: parent
        width: vis.artSize
        height: vis.artSize
        source: Media.artUrl
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize.width: vis.artSize * 2
        sourceSize.height: vis.artSize * 2
        visible: false
    }

    // Circular mask for the cover
    Rectangle {
        id: mask
        width: vis.artSize
        height: vis.artSize
        radius: width / 2
        layer.enabled: true
        visible: false
    }

    MultiEffect {
        anchors.fill: art
        source: art
        maskEnabled: true
        maskSource: mask
        visible: art.status === Image.Ready
    }

    // Thin outline so the cover sits cleanly inside the ring
    Rectangle {
        anchors.centerIn: parent
        width: vis.artSize
        height: vis.artSize
        radius: width / 2
        color: "transparent"
        border.color: Theme.pillPressed
        border.width: 1
    }
}
