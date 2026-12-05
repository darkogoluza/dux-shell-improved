import QtQuick
import Quickshell.Io
import qs.Common
import qs.Services
import qs.Modules.Plugins

PluginComponent {
    id: root

    readonly property int intervalSeconds: Math.max(15, Number(pluginData.intervalSeconds) || 60)

    Process {
        id: docker
        command: ["docker", "ps", "--format", "{{.Names}}"]
        stdout: StdioCollector {
            onStreamFinished: {
                const names = text.split("\n").filter(Boolean);
                if (names.length === 0) {
                    IslandActivityService.remove(root.pluginId, "containers");
                    return;
                }
                IslandActivityService.publish(root.pluginId, "containers", {
                    title: I18n.tr("Docker"),
                    icon: "deployed_code",
                    persistent: true,
                    compact: "label",
                    stableCompact: "icon",
                    position: "right",
                    value: String(names.length),
                    status: names.slice(0, 6).join(", ")
                });
            }
        }
        onExited: code => {
            if (code !== 0)
                IslandActivityService.remove(root.pluginId, "containers");
        }
    }

    Timer {
        interval: root.intervalSeconds * 1000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: docker.running = true
    }
}
