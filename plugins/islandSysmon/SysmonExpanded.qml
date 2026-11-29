import QtQuick
import qs.Common
import qs.Services
import qs.Widgets

Item {
    id: root

    readonly property color foreground: parent?.foreground ?? Theme.surfaceText
    readonly property real ringSize: Theme.iconSizeLarge * 2

    implicitWidth: content.implicitWidth + Theme.spacingXL * 2
    implicitHeight: content.implicitHeight + Theme.spacingL * 2

    // polls only while open
    Component.onCompleted: DgopService.addRef(["cpu", "memory"])
    Component.onDestruction: DgopService.removeRef(["cpu", "memory"])

    Column {
        id: content
        anchors.centerIn: parent
        spacing: Theme.spacingM

        StyledText {
            text: I18n.tr("System")
            color: root.foreground
            font.pixelSize: Theme.fontSizeMedium
            font.weight: Theme.fontWeightMedium
        }

        IslandRings {
            width: root.ringSize * 3 + spacing * 2
            maxRingSize: root.ringSize
            color: root.foreground
            rings: [
                {value: DgopService.cpuUsage / 100, label: `${Math.round(DgopService.cpuUsage)}%`, caption: I18n.tr("CPU"), color: DgopService.cpuUsage > 85 ? "error" : "primary"},
                {value: DgopService.memoryUsage / 100, label: `${Math.round(DgopService.memoryUsage)}%`, caption: I18n.tr("Memory"), color: DgopService.memoryUsage > 85 ? "warning" : "tertiary"},
                {value: Math.min(1, DgopService.cpuTemperature / 100), label: `${Math.round(DgopService.cpuTemperature)}°`, caption: I18n.tr("Temp"), color: DgopService.cpuTemperature > 85 ? "error" : "secondary"}
            ]
        }
    }
}
