import QtQuick
import qs.Common
import qs.Services

QtObject {
    id: root

    property bool hovered: false
    property bool suppressed: false
    property bool barHosted: false
    property int position: SettingsData.Position.Bottom
    property real distance: 40
    property real offset: 0
    property string effectId: ""
    readonly property bool enabled: !barHosted
    readonly property real direction: position === SettingsData.Position.Top || position === SettingsData.Position.Left ? 1 : -1
    readonly property real effectiveOffset: pluginEffect.item ? (pluginEffect.item.offset ?? 0) : offset
    readonly property real effectScale: pluginEffect.item?.iconScale ?? 1
    readonly property real effectRotation: pluginEffect.item?.iconRotation ?? 0
    readonly property real effectHighlight: Math.max(0, Math.min(1, pluginEffect.item?.highlight ?? 0))

    readonly property Loader pluginEffect: Loader {
        active: root.enabled && !!sourceComponent
        sourceComponent: PluginService.dockHoverComponentFor(root.effectId)
        readonly property bool hovered: root.hovered
        readonly property bool suppressed: root.suppressed
        readonly property real direction: root.direction
        readonly property real distance: root.distance
        readonly property int position: root.position
    }

    onHoveredChanged: {
        if (!enabled || suppressed || pluginEffect.item)
            return;
        if (!hovered) {
            bounce.stop();
            exit.restart();
            return;
        }
        exit.stop();
        if (!bounce.running)
            bounce.restart();
    }

    readonly property NumberAnimation bounce: NumberAnimation {
        target: root
        property: "offset"
        to: root.direction * root.distance * 0.2
        duration: Theme.expressiveDurations.expressiveFastSpatial
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.expressiveCurves.expressiveFastSpatial
    }

    readonly property NumberAnimation exit: NumberAnimation {
        target: root
        property: "offset"
        to: 0
        duration: Theme.expressiveDurations.expressiveFastSpatial
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.expressiveCurves.expressiveFastSpatial
    }
}
