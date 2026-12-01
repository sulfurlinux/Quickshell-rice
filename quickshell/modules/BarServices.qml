import Quickshell
import QtQuick
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower

Scope {
    id: root
    readonly property string currentTime: Qt.formatDateTime(systemClock.date, "HH:mm")
    readonly property var battery: UPower.displayDevice
    SystemClock {
        id: systemClock
        precision: SystemClock.Minutes
    }
    property string selectedPlayerName: ""
    readonly property var players: Mpris.players.values
    readonly property var player: {
        const selected = players.find(candidate => candidate.dbusName === selectedPlayerName);
        return selected || players.find(candidate => candidate.isPlaying) || players[0] || null;
    }
    property var resources: null
    property var spectrum: []
    property bool cavaAvailable: false
    property var spectrumConsumers: []
    property var resourceConsumers: []
    readonly property bool resourcesWanted: resourceConsumers.length > 0
    readonly property bool spectrumWanted: spectrumConsumers.length > 0

    function setSpectrumDemand(viewer, wanted) {
        const consumers = root.spectrumConsumers.filter(candidate => candidate && candidate !== viewer);
        if (wanted)
            consumers.push(viewer);
        root.spectrumConsumers = consumers;
    }
    function setResourceDemand(viewer, wanted) {
        const consumers = root.resourceConsumers.filter(candidate => candidate && candidate !== viewer);
        if (wanted)
            consumers.push(viewer);
        root.resourceConsumers = consumers;
    }
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property var sinkAudio: sink && sink.ready ? sink.audio : null
    readonly property var sourceAudio: source && source.ready ? source.audio : null

    PwObjectTracker {
        objects: [root.sink, root.source]
    }

    function changeVolume(microphone, delta) {
        const audio = microphone ? root.sourceAudio : root.sinkAudio;
        if (audio)
            audio.volume = Math.max(0, Math.min(1, audio.volume + delta));
    }

    function toggleMuted(microphone) {
        const audio = microphone ? root.sourceAudio : root.sinkAudio;
        if (audio)
            audio.muted = !audio.muted;
    }

    function cyclePlayer() {
        if (players.length === 0)
            return;
        const current = players.indexOf(player);
        selectedPlayerName = players[(current + 1) % players.length].dbusName;
    }

    Process {
        running: root.resourcesWanted
        command: ["python3", "-u", decodeURIComponent(Qt.resolvedUrl("resources.py").toString().replace(/^file:\/\//, ""))]
        stdout: SplitParser {
            onRead: data => {
                try {
                    root.resources = JSON.parse(data);
                } catch (error) {
                    console.warn("Bar resources: " + error);
                }
            }
        }
        stderr: SplitParser {
            onRead: data => console.warn("Bar resources: " + data)
        }
        onExited: (exitCode, exitStatus) => {
            root.resources = null;
            if (root.resourcesWanted)
                console.warn("Bar resource monitor stopped (exit " + exitCode + ")");
        }
    }

    Process {
        running: root.spectrumWanted
        command: ["cava", "-p", decodeURIComponent(Qt.resolvedUrl("cava-bar.conf").toString().replace(/^file:\/\//, ""))]
        stdout: SplitParser {
            onRead: data => {
                const values = data.trim().split(";").filter(value => value !== "").map(Number);
                if (values.length !== 12 || values.some(value => !Number.isFinite(value)))
                    return;
                root.spectrum = values.map(value => Math.max(0, Math.min(100, value)));
                root.cavaAvailable = true;
            }
        }
        stderr: SplitParser {
            onRead: data => console.warn("Bar Cava: " + data)
        }
        onExited: (exitCode, exitStatus) => {
            root.cavaAvailable = false;
            root.spectrum = [];
            if (root.spectrumWanted)
                console.warn("Bar Cava stopped (exit " + exitCode + ")");
        }
    }
}
