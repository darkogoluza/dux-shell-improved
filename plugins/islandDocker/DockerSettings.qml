import QtQuick
import qs.Modules.Plugins

PluginSettings {
    pluginId: "islandDocker"

    StringSetting {
        settingKey: "intervalSeconds"
        label: "Check every (seconds)"
        defaultValue: "60"
    }
}
