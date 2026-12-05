import QtQuick
import qs.Modules.Plugins

PluginSettings {
    pluginId: "islandTimer"

    StringSetting {
        settingKey: "workMinutes"
        label: "Focus minutes"
        defaultValue: "25"
    }

    StringSetting {
        settingKey: "breakMinutes"
        label: "Break minutes"
        defaultValue: "5"
    }
}
