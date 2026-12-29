import QtQuick
import Quickshell.Io
import qs.sdk

// Nothing runs while idle. The dictation keybind calls `poke`, and Hex is then
// asked for its state until it is idle again.
PluginMain {
    id: root

    property string status: "idle"
    property real pokedAt: 0
    property bool asking: false
    // Nothing may keep running once the permission to run programs is taken away.
    readonly property bool allowed: plugin !== null && plugin.permissions.has("exec")
    onAllowedChanged: if (plugin) allowed ? poke() : deny()

    // One 0 to 1 value per bar, from the default microphone.
    readonly property int bars: plugin ? plugin.setting("bars", 12) : 12
    property var levels: []
    // cava reads its bar count at start only.
    property bool restarting: false
    onBarsChanged: {
        restarting = true;
        Qt.callLater(() => restarting = false);
    }

    // Only listens while Hex is recording.
    Process {
        command: ["bash", "-c", "exec cava -p <(sed \"s/^bars = .*/bars = $1/\" \"$2\")", "bash",
            String(root.bars), String(Qt.resolvedUrl("cava.conf")).replace("file://", "")]
        running: root.allowed && root.status === "recording" && !root.restarting
        stdout: SplitParser {
            onRead: line => {
                const v = line.split(";").filter(x => x !== "").map(x => Math.min(1, Number(x) / 100));
                if (v.length === root.bars) root.levels = v;
            }
        }
        onRunningChanged: if (!running) root.levels = []
    }

    function ask() {
        if (!plugin) return;
        if (!allowed) return deny();
        if (asking) return;
        asking = plugin.exec(["hex", "status", "--json"], (code, out) => {
            root.asking = false;
            if (!root.allowed) return;
            let state = "";
            if (code === 0) {
                try {
                    state = JSON.parse(out).capture.state;
                } catch (e) {}
            }
            root.status = state === "recording" || state === "transcribing" ? state : (code === 0 ? "idle" : "offline");
            // The microphone can take a moment to open after the key goes down.
            if (root.status !== "recording" && root.status !== "transcribing" && Date.now() - root.pokedAt > 2000) poll.stop();
        });
        if (!asking) deny();
    }

    function deny() {
        poll.stop();
        asking = false;
        status = "denied";
    }

    function poke() {
        if (!allowed) return deny();
        pokedAt = Date.now();
        poll.start();
        ask();
    }

    function run(args) {
        if (plugin) plugin.exec(["hex"].concat(args), () => root.poke());
    }

    onLoaded: ask()

    Timer {
        id: poll
        interval: 250
        repeat: true
        onTriggered: root.ask()
    }

    Ipc {
        function poke() { root.poke(); }
        function status(): string { return root.status; }
    }
}
