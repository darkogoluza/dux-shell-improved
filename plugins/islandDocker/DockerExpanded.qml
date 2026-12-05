import QtQuick
import qs.Common
import qs.Services
import qs.DCommon.Widgets
import qs.Widgets

Item {
    id: root

    readonly property color foreground: parent?.foreground ?? Theme.surfaceText
    readonly property var daemon: PluginService.pluginDaemonInstances["islandDocker"] ?? null
    readonly property var containers: daemon?.containers ?? []

    implicitWidth: Math.max(Theme.iconSizeLarge * 9, content.implicitWidth) + Theme.spacingXL * 2
    implicitHeight: content.implicitHeight + Theme.spacingL * 2

    Component.onCompleted: {
        if (daemon)
            daemon.statsConsumers++;
    }
    Component.onDestruction: {
        if (daemon)
            daemon.statsConsumers = Math.max(0, daemon.statsConsumers - 1);
    }

    Column {
        id: content
        anchors.centerIn: parent
        width: root.width - Theme.spacingXL * 2
        spacing: Theme.spacingS

        StyledText {
            text: I18n.tr("Docker") + " · " + I18n.tr("%1 running").arg(root.daemon?.running.length ?? 0)
            color: root.foreground
            font.pixelSize: Theme.fontSizeMedium
            font.weight: Theme.fontWeightMedium
        }

        Repeater {
            model: root.containers.slice(0, 8)

            Row {
                id: row
                required property var modelData
                readonly property var usage: root.daemon?.stats[modelData.name] ?? null
                readonly property color tone: modelData.level === "error" ? Theme.error : modelData.level === "warning" ? Theme.warning : root.foreground

                width: content.width
                spacing: Theme.spacingS

                DIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: row.modelData.level ? "warning" : row.modelData.state === "running" ? "play_circle" : "pause_circle"
                    size: Theme.iconSizeSmall
                    color: row.tone
                }

                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - Theme.iconSizeSmall - usageText.width - parent.spacing * 2
                    text: `${row.modelData.name} · ${row.modelData.image} · ${row.modelData.status}`
                    color: row.tone
                    font.pixelSize: Theme.fontSizeSmall
                    elide: Text.ElideRight
                }

                StyledText {
                    id: usageText
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !!row.usage
                    text: row.usage ? `${row.usage.cpu} · ${row.usage.memory}` : ""
                    color: root.foreground
                    opacity: 0.75
                    font.pixelSize: Theme.fontSizeSmall
                    font.features: {
                        "tnum": 1
                    }
                }
            }
        }

        IslandActionChips {
            width: content.width
            color: root.foreground
            actions: [
                {id: "stop", label: root.daemon?.confirming === "stop" ? I18n.tr("Click again to stop all") : I18n.tr("Stop all"), role: root.daemon?.confirming === "stop" ? "destructive" : "secondary", enabled: (root.daemon?.running.length ?? 0) > 0},
                {id: "restart", label: root.daemon?.confirming === "restart" ? I18n.tr("Click again to restart all") : I18n.tr("Restart all"), role: root.daemon?.confirming === "restart" ? "destructive" : "secondary", enabled: (root.daemon?.running.length ?? 0) > 0},
                {id: "logs", label: I18n.tr("Logs"), role: "primary", enabled: root.containers.length > 0}
            ]
            onTriggered: actionId => root.daemon?.request(actionId)
        }
    }
}
