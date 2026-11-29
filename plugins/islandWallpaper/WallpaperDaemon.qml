import QtQuick
import qs.Common
import qs.Services
import qs.Modules.Plugins

PluginComponent {
    id: root

    readonly property string wallpaper: SessionData.wallpaperPath
    property string last: ""

    onWallpaperChanged: {
        const first = !last;
        last = wallpaper;
        if (first || !wallpaper)
            return;
        IslandActivityService.publish(root.pluginId, "changed", {
            title: I18n.tr("New wallpaper"),
            subtitle: wallpaper.split("/").pop(),
            icon: "wallpaper",
            image: wallpaper,
            duration: 6000,
            priorityClass: "low",
            actions: [{id: "prev", label: I18n.tr("Previous")}, {id: "next", label: I18n.tr("Next"), role: "primary"}]
        });
    }

    Connections {
        target: IslandActivityService
        function onActionInvoked(source, id, action) {
            if (source !== root.pluginId)
                return;
            if (action === "next")
                WallpaperCyclingService.cycleNextManually();
            else if (action === "prev")
                WallpaperCyclingService.cyclePrevManually();
        }
    }
}
