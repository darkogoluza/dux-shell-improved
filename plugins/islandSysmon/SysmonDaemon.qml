import QtQuick
import qs.Common
import qs.Services
import qs.Modules.Plugins

PluginComponent {
    id: root

    Component.onCompleted: IslandActivityService.publish(root.pluginId, "system", {
        title: I18n.tr("System"),
        icon: "monitoring",
        persistent: true,
        compact: "icon",
        stableCompact: "icon",
        position: "right",
        priorityClass: "low",
        visibility: "quiet"
    })
}
