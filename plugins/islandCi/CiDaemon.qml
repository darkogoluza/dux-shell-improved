import QtQuick
import Quickshell.Io
import qs.Common
import qs.Services
import qs.Modules.Plugins

PluginComponent {
    id: root

    readonly property string repo: (pluginData.repo || "").trim()
    readonly property int intervalSeconds: Math.max(30, Number(pluginData.intervalSeconds) || 60)
    property string lastRunId: ""

    function show(run) {
        if (Date.now() - Date.parse(run.createdAt) > 30 * 60000) {
            IslandActivityService.remove(root.pluginId, "run");
            return;
        }
        const key = `${run.databaseId}:${run.status}:${run.conclusion}`;
        if (key === lastRunId)
            return;
        lastRunId = key;
        const title = run.workflowName || run.displayTitle || repo;
        if (run.status !== "completed") {
            IslandActivityService.publish(root.pluginId, "run", {
                title: title,
                subtitle: run.displayTitle,
                icon: "progress_activity",
                iconAnimation: "spin",
                persistent: true,
                compact: "icon",
                stableCompact: "icon",
                position: "right",
                status: I18n.tr("Running")
            });
            return;
        }
        const failed = run.conclusion !== "success";
        IslandActivityService.publish(root.pluginId, "run", {
            title: failed ? I18n.tr("CI failed: %1").arg(title) : I18n.tr("CI passed: %1").arg(title),
            subtitle: run.displayTitle,
            icon: failed ? "error" : "check_circle",
            severity: failed ? "error" : "",
            persistent: failed,
            dismissible: failed,
            duration: failed ? 0 : 6000,
            priorityClass: failed ? "high" : "normal",
            visibility: failed ? "alerts" : "show"
        });
    }

    Process {
        id: gh
        command: ["gh", "run", "list", "-R", root.repo, "-L", "1", "--json", "databaseId,status,conclusion,displayTitle,workflowName,createdAt"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const run = JSON.parse(text)[0];
                    if (run)
                        root.show(run);
                } catch (error) {}
            }
        }
    }

    Timer {
        interval: root.intervalSeconds * 1000
        repeat: true
        running: root.repo !== ""
        triggeredOnStart: true
        onTriggered: gh.running = true
    }
}
