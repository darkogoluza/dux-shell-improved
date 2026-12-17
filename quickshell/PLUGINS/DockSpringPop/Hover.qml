import QtQuick
import qs.Common

Item {
    id: root

    readonly property bool active: !!parent && parent.hovered && !parent.suppressed
    readonly property real offset: parent ? parent.direction * parent.distance * 0.25 * pop.value : 0
    readonly property real iconScale: 1 + 0.12 * pop.value

    onActiveChanged: pop.retarget(active ? 1 : 0)

    SpringMotion {
        id: pop
        stiffness: Theme.springPreset("fastSpatial").stiffness
        damping: Theme.springPreset("fastSpatial").damping
        positionEpsilon: 0.002
        velocityEpsilon: 0.002
    }
}
