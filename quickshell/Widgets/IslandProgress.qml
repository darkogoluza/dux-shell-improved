import QtQuick
import qs.Common

Row {
    id: root

    property real progress: 0
    property string startLabel: ""
    property string endLabel: ""
    property color color: Theme.surfaceText
    property int animationDuration: Theme.shortDuration

    spacing: Theme.spacingM

    StyledText {
        id: startText
        anchors.verticalCenter: parent.verticalCenter
        visible: !!text
        text: root.startLabel
        textFormat: Text.PlainText
        color: root.color
        opacity: 0.7
        font.pixelSize: Theme.fontSizeSmall
        font.features: {
            "tnum": 1
        }
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(0, root.width - (startText.visible ? startText.width + root.spacing : 0) - (endText.visible ? endText.width + root.spacing : 0))
        height: Theme.spacingS
        radius: height / 2
        color: Theme.withAlpha(root.color, 0.2)

        Rectangle {
            width: parent.width * Math.max(0, Math.min(1, root.progress))
            height: parent.height
            radius: parent.radius
            color: root.color

            Behavior on width {
                enabled: !Theme.reduceMotion
                NumberAnimation {
                    duration: root.animationDuration
                    easing.type: Easing.OutCubic
                }
            }
        }
    }

    StyledText {
        id: endText
        anchors.verticalCenter: parent.verticalCenter
        visible: !!text
        text: root.endLabel
        textFormat: Text.PlainText
        color: root.color
        opacity: 0.7
        font.pixelSize: Theme.fontSizeSmall
        font.features: {
            "tnum": 1
        }
    }
}
