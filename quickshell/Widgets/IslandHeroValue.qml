import QtQuick
import qs.Common

Column {
    id: root

    property string value: ""
    property string label: ""
    property color color: Theme.surfaceText
    property bool large: true

    visible: !!value || !!label
    spacing: 0

    StyledText {
        width: parent.width
        visible: !!text
        text: root.value
        textFormat: Text.PlainText
        color: root.color
        font.pixelSize: root.large ? Theme.fontSizeDisplay : Theme.fontSizeXXLarge
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: Theme.fontSizeLarge
        font.weight: Theme.fontWeightBold
        elide: Text.ElideRight
    }

    StyledText {
        width: parent.width
        visible: !!text
        text: root.label
        textFormat: Text.PlainText
        color: root.color
        opacity: 0.7
        font.pixelSize: Theme.fontSizeSmall
        font.weight: Theme.fontWeightMedium
        wrapMode: Text.Wrap
        maximumLineCount: 2
        elide: Text.ElideRight
    }
}
