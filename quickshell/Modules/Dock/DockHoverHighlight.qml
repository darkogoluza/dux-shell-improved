import QtQuick
import qs.Common

Rectangle {
    required property real strength

    visible: strength > 0
    radius: Theme.cornerRadius
    color: Theme.primary
    opacity: strength * 0.35
}
