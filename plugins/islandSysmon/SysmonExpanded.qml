import QtQuick
import qs.Common
import qs.Services
import qs.Widgets

Item {
    id: root

    readonly property color foreground: parent?.foreground ?? Theme.surfaceText

    // polls only while open
    Component.onCompleted: DgopService.addRef(["cpu", "memory"])
    Component.onDestruction: DgopService.removeRef(["cpu", "memory"])

    IslandRings {
        anchors.centerIn: parent
        width: parent.width - Theme.spacingL * 2
        color: root.foreground
        rings: [
            {value: DgopService.cpuUsage / 100, label: `${Math.round(DgopService.cpuUsage)}%`, caption: I18n.tr("CPU"), color: DgopService.cpuUsage > 85 ? "error" : "primary"},
            {value: DgopService.memoryUsage / 100, label: `${Math.round(DgopService.memoryUsage)}%`, caption: I18n.tr("Memory"), color: DgopService.memoryUsage > 85 ? "warning" : "tertiary"},
            {value: Math.min(1, DgopService.cpuTemperature / 100), label: `${Math.round(DgopService.cpuTemperature)}°`, caption: I18n.tr("Temp"), color: DgopService.cpuTemperature > 85 ? "error" : "secondary"}
        ]
    }
}
