// Polls CPU, memory, battery, network and scratchpad state every 2 seconds
pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property int cpu: 0
    property int mem: 0
    property int battery: -1
    property string batteryStatus: "Unknown"
    property string net: "disconnected" // wifi | ethernet | disconnected
    property string ssid: ""
    property int brightness: -1 // percent; -1 until brightnessctl is available
    property int scratchpad: 0
    property string mode: ""

    property int volume: 0
    property bool muted: false

    property var lastCpu: null

    function setVolume(pct) {
        pct = Math.max(0, Math.min(100, pct));
        volume = pct;
        Quickshell.execDetached(["pactl", "set-sink-volume", "@DEFAULT_SINK@", pct + "%"]);
    }

    function setBrightness(pct) {
        // Keep 1% minimum so the screen never goes fully black
        pct = Math.max(1, Math.min(100, pct));
        brightness = pct;
        Quickshell.execDetached(["brightnessctl", "-q", "-c", "backlight", "set", pct + "%"]);
    }

    function toggleMute() {
        muted = !muted;
        Quickshell.execDetached(["pactl", "set-sink-mute", "@DEFAULT_SINK@", "toggle"]);
    }

    // pactl works with both PulseAudio and pipewire-pulse
    Process {
        id: vol
        command: ["sh", "-c", "pactl get-sink-volume @DEFAULT_SINK@; pactl get-sink-mute @DEFAULT_SINK@"]
        stdout: StdioCollector {
            onStreamFinished: {
                const m = this.text.match(/(\d+)%/);
                if (m) root.volume = +m[1];
                root.muted = /Mute: yes/.test(this.text);
            }
        }
    }

    // Refresh volume only when the sound server reports a sink change
    Process {
        running: true
        command: ["pactl", "subscribe"]
        stdout: SplitParser {
            onRead: line => {
                if (/sink|server/.test(line) && !/sink-input/.test(line)) vol.running = true;
            }
        }
    }

    Process {
        id: stats
        command: ["sh", "-c", `
            awk '/^cpu /{ print "cpu", $2+$3+$4+$5+$6+$7+$8, $5+$6 }' /proc/stat
            awk '/^MemTotal/{t=$2} /^MemAvailable/{a=$2} END{ print "mem", int((t-a)*100/t) }' /proc/meminfo
            for b in /sys/class/power_supply/BAT*; do echo "bat $(cat $b/capacity) $(cat $b/status)"; break; done
            net=disconnected
            for i in /sys/class/net/*; do
                case \${i##*/} in lo|tailscale*) continue;; esac
                [ "$(cat $i/operstate)" = up ] || continue
                if [ -d $i/wireless ]; then net=wifi; ssid=$(iw dev \${i##*/} link | sed -n "s/^\\s*SSID: //p"); else net=ethernet; fi
            done
            echo "net $net"
            echo "ssid $ssid"
            command -v brightnessctl >/dev/null && echo "bright $(brightnessctl -m -c backlight | cut -d, -f4 | tr -d %)"`]
        stdout: StdioCollector {
            onStreamFinished: {
                for (const line of this.text.trim().split("\n")) {
                    const f = line.split(" ");
                    if (f[0] === "cpu") {
                        const total = +f[1], idle = +f[2];
                        if (root.lastCpu) {
                            const dt = total - root.lastCpu.total;
                            root.cpu = dt > 0 ? Math.round(100 * (1 - (idle - root.lastCpu.idle) / dt)) : 0;
                        }
                        root.lastCpu = { total, idle };
                    } else if (f[0] === "mem") {
                        root.mem = +f[1];
                    } else if (f[0] === "bat") {
                        root.battery = +f[1];
                        root.batteryStatus = f.slice(2).join(" ");
                    } else if (f[0] === "net") {
                        root.net = f[1];
                    } else if (f[0] === "bright") {
                        root.brightness = +f[1];
                    } else if (f[0] === "ssid") {
                        root.ssid = f.slice(1).join(" ");
                    }
                }
            }
        }
    }

    // Count hidden scratchpad windows, like waybar's sway/scratchpad module
    Process {
        id: tree
        command: ["swaymsg", "-r", "-t", "get_tree"]
        stdout: StdioCollector {
            onStreamFinished: {
                const find = n => n.name === "__i3_scratch" ? n
                    : (n.nodes || []).reduce((hit, c) => hit || find(c), null);
                const scratch = find(JSON.parse(this.text));
                root.scratchpad = scratch ? scratch.floating_nodes.length : 0;
            }
        }
    }

    // Sway binding mode (e.g. "resize"); I3 module doesn't expose it
    Process {
        running: true
        command: ["swaymsg", "-m", "-r", "-t", "subscribe", '["mode"]']
        stdout: SplitParser {
            onRead: line => {
                try { root.mode = JSON.parse(line).change; } catch (e) {}
            }
        }
    }

    Component.onCompleted: vol.running = true

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            stats.running = true;
            tree.running = true;
        }
    }
}
