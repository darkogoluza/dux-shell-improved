import QtQuick
import qs.Common
import qs.DCommon.Widgets

Flow {
    id: root

    property var actions: []
    property color color: Theme.surfaceText
    property bool busyEnabled: true
    readonly property int count: repeater.count

    signal triggered(string actionId)

    function itemAt(index) {
        return repeater.itemAt(index);
    }

    spacing: Theme.spacingS

    Repeater {
        id: repeater
        model: root.actions

        DButton {
            required property var modelData
            maximumWidth: root.width
            buttonHeight: Theme.buttonHeightS
            shape: "round"
            wrapText: true
            enabled: modelData.enabled !== false && !modelData.pending
            busy: root.busyEnabled && !!modelData.pending
            iconName: modelData.icon ?? ""
            backgroundColor: modelData.role === "primary" ? Theme.primary : modelData.role === "destructive" ? Theme.errorContainer : Theme.withAlpha(root.color, 0.14)
            textColor: modelData.role === "primary" ? Theme.onPrimary : modelData.role === "destructive" ? Theme.onErrorContainer : root.color
            Accessible.description: modelData.pending ? I18n.tr("Loading") : ""
            text: modelData.label
            onClicked: root.triggered(modelData.id)
        }
    }
}
