import QtQuick
import Quickshell.Io
import qs.Common
import qs.Services
import qs.Modules.Plugins
import "Docker.js" as Docker

PluginComponent {
    id: root

    readonly property int intervalSeconds: Math.max(15, Number(pluginData.intervalSeconds) || 60)
    property var containers: []
    property var stats: ({})
    property int statsConsumers: 0

    readonly property var running: containers.filter(container => container.state === "running")
    readonly property var problems: containers.filter(container => container.level !== "")

    function refresh() {
        if (!list.running)
            list.running = true;
    }

    function publish() {
        if (containers.length === 0) {
            IslandActivityService.remove(root.pluginId, "containers");
            return;
        }
        IslandActivityService.publish(root.pluginId, "containers", {
            title: I18n.tr("Docker"),
            icon: "deployed_code",
            persistent: true,
            compact: "label",
            stableCompact: problems.length ? "label" : "icon",
            position: "right",
            value: String(running.length),
            status: problems.length ? I18n.tr("%1 need attention").arg(problems.length) : running.map(container => container.name).slice(0, 6).join(", "),
            severity: problems.some(container => container.level === "error") ? "error" : problems.length ? "warning" : "",
            visibility: "alerts"
        });
    }

    Process {
        id: list
        command: ["docker", "ps", "-a", "--format", "{{json .}}"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.containers = Docker.parse(text);
                root.publish();
            }
        }
        onExited: code => {
            if (code === 0)
                return;
            root.containers = [];
            root.publish();
        }
    }

    Process {
        id: statsProcess
        command: ["docker", "stats", "--no-stream", "--format", "{{json .}}"]
        stdout: StdioCollector {
            onStreamFinished: root.stats = Docker.parseStats(text)
        }
    }

    Timer {
        interval: root.intervalSeconds * 1000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Timer {
        interval: 5000
        repeat: true
        running: root.statsConsumers > 0
        triggeredOnStart: true
        onTriggered: {
            if (!statsProcess.running)
                statsProcess.running = true;
        }
    }
}
