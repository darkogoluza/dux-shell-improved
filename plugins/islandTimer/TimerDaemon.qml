import QtQuick
import qs.Common
import qs.Services
import qs.Modules.Plugins

PluginComponent {
    id: root

    readonly property int workMinutes: Math.max(1, Number(pluginData.workMinutes) || 25)
    readonly property int breakMinutes: Math.max(1, Number(pluginData.breakMinutes) || 5)
    property bool onBreak: false
    property bool running: false
    property real endsAt: 0
    property real remaining: workMinutes * 60000

    readonly property real phaseLength: (onBreak ? breakMinutes : workMinutes) * 60000

    function clock(ms) {
        const seconds = Math.max(0, Math.ceil(ms / 1000));
        return `${Math.floor(seconds / 60)}:${String(seconds % 60).padStart(2, "0")}`;
    }

    function publish() {
        IslandActivityService.publish(root.pluginId, "timer", {
            title: onBreak ? I18n.tr("Break") : I18n.tr("Focus"),
            icon: onBreak ? "coffee" : "timer",
            persistent: true,
            compact: "label",
            stableCompact: "label",
            priorityClass: running ? "high" : "low",
            value: clock(remaining),
            progress: 1 - remaining / phaseLength,
            progressStart: clock(phaseLength - remaining),
            progressEnd: "-" + clock(remaining),
            actions: [{id: running ? "pause" : "start", label: running ? I18n.tr("Pause") : I18n.tr("Start"), role: "primary"}, {id: "skip", label: I18n.tr("Skip")}, {id: "reset", label: I18n.tr("Reset")}]
        });
    }

    function finish() {
        running = false;
        IslandActivityService.publish(root.pluginId, "done", {
            title: onBreak ? I18n.tr("Break is over") : I18n.tr("Focus session done"),
            icon: "alarm",
            iconAnimation: "wiggle",
            priorityClass: "high",
            preemption: "higher",
            duration: 8000
        });
        switchPhase();
    }

    function switchPhase() {
        onBreak = !onBreak;
        remaining = phaseLength;
        publish();
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.running
        onTriggered: {
            root.remaining = root.endsAt - Date.now();
            if (root.remaining <= 0)
                root.finish();
            else
                root.publish();
        }
    }

    Connections {
        target: IslandActivityService
        function onActionInvoked(source, id, action) {
            if (source !== root.pluginId)
                return;
            switch (action) {
            case "start":
                root.endsAt = Date.now() + root.remaining;
                root.running = true;
                break;
            case "pause":
                root.running = false;
                root.remaining = root.endsAt - Date.now();
                break;
            case "skip":
                root.running = false;
                root.switchPhase();
                return;
            case "reset":
                root.running = false;
                root.onBreak = false;
                root.remaining = root.phaseLength;
                break;
            }
            root.publish();
        }
    }

    Component.onCompleted: publish()
}
