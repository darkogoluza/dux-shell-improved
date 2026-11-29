import QtQuick
import qs.Common
import qs.Services
import qs.Modules.Plugins

PluginComponent {
    id: root

    readonly property var parts: [PrivacyService.microphoneActive ? I18n.tr("Microphone") : "", PrivacyService.cameraActive ? I18n.tr("Camera") : "", PrivacyService.screensharingActive ? I18n.tr("Screen sharing") : ""].filter(Boolean)

    onPartsChanged: {
        if (parts.length === 0) {
            IslandActivityService.remove(root.pluginId, "privacy");
            return;
        }
        IslandActivityService.publish(root.pluginId, "privacy", {
            title: parts.join(" · "),
            icon: PrivacyService.screensharingActive ? "screen_share" : PrivacyService.cameraActive ? "videocam" : "mic",
            iconAnimation: "pulse",
            severity: "warning",
            persistent: true,
            compact: "icon",
            stableCompact: "icon",
            position: "right",
            priorityClass: "high"
        });
    }

    Component.onCompleted: PrivacyService.addRef()
    Component.onDestruction: PrivacyService.removeRef()
}
