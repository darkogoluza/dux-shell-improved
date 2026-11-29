import QtQuick
import qs.Common

ShaderEffect {
    id: root

    property var style: null
    property real radius: Theme.cornerRadius
    property real topLeftRadius: radius
    property real topRightRadius: radius
    property real bottomLeftRadius: radius
    property real bottomRightRadius: radius

    readonly property color _tint: Theme[style?.tint] ?? Theme.primary
    readonly property color _outline: Theme[style?.outlineColor] ?? Theme.surfaceText
    readonly property color _light: Theme.isLightMode ? Theme.background : Theme.surfaceText
    readonly property color _shade: Theme.isLightMode ? Theme.surfaceText : Theme.background

    visible: !!style && width > 0 && height > 0
    fragmentShader: Qt.resolvedUrl("../Shaders/qsb/glass.frag.qsb")

    property real widthPx: width
    property real heightPx: height
    property vector4d radii: Qt.vector4d(bottomRightRadius, topRightRadius, bottomLeftRadius, topLeftRadius)
    property vector4d tintColor: Qt.vector4d(_tint.r, _tint.g, _tint.b, 1)
    property vector4d outlineColor: Qt.vector4d(_outline.r, _outline.g, _outline.b, 1)
    property vector4d lightColor: Qt.vector4d(_light.r, _light.g, _light.b, 1)
    property vector4d shadeColor: Qt.vector4d(_shade.r, _shade.g, _shade.b, 1)
    property vector4d tint: Qt.vector4d(style?.tintTop ?? 0, style?.tintBottom ?? 0, 0, 0)
    property vector4d outline: Qt.vector4d(style?.outlineWidth ?? 0, style?.outlineTop ?? 0, style?.outlineBottom ?? 0, style?.innerGlow ?? 0)
    property vector4d light: Qt.vector4d(style?.highlight ?? 0, style?.innerShadow ?? 0, style?.noise ?? 0, style?.sheen ?? 0)
}
