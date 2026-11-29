import QtQuick
import qs.Common

Row {
    id: root

    property var rings: []
    property color color: Theme.surfaceText
    property real maxRingSize: Theme.iconSizeLarge * 1.5
    readonly property real ringSize: rings.length > 0 ? Math.min(maxRingSize, (width - spacing * (rings.length - 1)) / rings.length) : 0

    visible: rings.length > 0
    spacing: Theme.spacingL

    Repeater {
        model: root.rings

        IslandRing {
            required property var modelData
            size: root.ringSize
            value: modelData.value ?? 0
            label: modelData.label ?? ""
            caption: modelData.caption ?? ""
            ringColor: Theme[modelData.color] ?? Theme.primary
            color: root.color
        }
    }
}
