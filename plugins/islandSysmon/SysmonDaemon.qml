import QtQuick
import qs.Common
import qs.Services
import qs.Modules.Plugins

PluginComponent {
    id: root

    property int busyChecks: 0

    readonly property real cpu: DgopService.cpuUsage
    readonly property real memory: DgopService.memoryUsage
    readonly property real temperature: DgopService.cpuTemperature

    function strain() {
        if (temperature >= 85)
            return I18n.tr("CPU at %1°").arg(Math.round(temperature));
        if (memory >= 90)
            return I18n.tr("Memory at %1%").arg(Math.round(memory));
        if (busyChecks >= 3)
            return I18n.tr("CPU at %1%").arg(Math.round(cpu));
        return "";
    }

    function check() {
        busyChecks = cpu >= 90 ? busyChecks + 1 : 0;
        const title = strain();
        if (!title) {
            IslandActivityService.remove(root.pluginId, "system");
            return;
        }
        IslandActivityService.publish(root.pluginId, "system", {
            title: title,
            icon: "monitoring",
            persistent: true,
            compact: "label",
            stableCompact: "label",
            position: "right",
            severity: temperature >= 90 || memory >= 95 ? "error" : "warning",
            priorityClass: "high",
            visibility: "alerts"
        });
    }

    Timer {
        interval: 10000
        repeat: true
        running: true
        onTriggered: root.check()
    }

    Component.onCompleted: DgopService.addRef(["cpu", "memory"])
    Component.onDestruction: DgopService.removeRef(["cpu", "memory"])
}
