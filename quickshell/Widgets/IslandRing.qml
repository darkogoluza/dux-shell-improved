import QtQuick
import qs.Common
import qs.DCommon.Widgets

Column {
    id: root

    property real value: 0
    property string label: ""
    property string caption: ""
    property color ringColor: Theme.primary
    property color color: Theme.surfaceText
    property real size: Theme.iconSizeLarge * 1.5

    spacing: Theme.spacingXS

    DRingGauge {
        anchors.horizontalCenter: parent.horizontalCenter
        width: root.size
        height: root.size
        value: Math.max(0, Math.min(1, root.value))
        strokeWidth: Theme.spacingS
        ringColor: root.ringColor
        trackColor: Theme.withAlpha(root.color, 0.15)

        StyledText {
            anchors.centerIn: parent
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: root.label
            textFormat: Text.PlainText
            color: root.color
            font.pixelSize: Theme.fontSizeSmall
            font.weight: Theme.fontWeightBold
            elide: Text.ElideRight
        }
    }

    StyledText {
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.max(root.size, implicitWidth)
        visible: !!text
        horizontalAlignment: Text.AlignHCenter
        text: root.caption
        textFormat: Text.PlainText
        color: root.color
        opacity: 0.75
        font.pixelSize: Theme.fontSizeSmall
        font.weight: Theme.fontWeightBold
        font.capitalization: Font.AllUppercase
        elide: Text.ElideRight
    }
}
