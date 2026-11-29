import QtQuick
import qs.Modules.Plugins

PluginSettings {
    pluginId: "islandCi"

    StringSetting {
        settingKey: "repo"
        label: "Repository (owner/name)"
        placeholder: "owner/repo"
        defaultValue: ""
    }

    StringSetting {
        settingKey: "intervalSeconds"
        label: "Check every (seconds)"
        defaultValue: "60"
    }
}
