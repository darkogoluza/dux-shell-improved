import QtQuick
import qs.Common
import qs.Services
import qs.Modules.Plugins

PluginComponent {
    id: root

    readonly property bool cycling: SessionData.wallpaperCyclingEnabled

    function publish() {
        IslandActivityService.publish(root.pluginId, "rotation", {
            title: I18n.tr("Wallpaper"),
            icon: "wallpaper",
            persistent: true,
            compact: "icon",
            stableCompact: "icon",
            position: "right",
            priorityClass: "low",
            visibility: "quiet",
            status: cycling ? I18n.tr("Rotating") : I18n.tr("Paused"),
            actions: [{id: "prev", label: I18n.tr("Previous")}, {id: "next", label: I18n.tr("Next"), role: "primary"}, {id: "toggle", label: cycling ? I18n.tr("Pause") : I18n.tr("Resume")}]
        });
    }

    onCyclingChanged: publish()

    Connections {
        target: IslandActivityService
        function onActionInvoked(source, id, action) {
            if (source !== root.pluginId)
                return;
            if (action === "next")
                WallpaperCyclingService.cycleNextManually();
            else if (action === "prev")
                WallpaperCyclingService.cyclePrevManually();
            else if (action === "toggle")
                SessionData.setWallpaperCyclingEnabled(!root.cycling);
        }
    }

    Component.onCompleted: publish()
}
