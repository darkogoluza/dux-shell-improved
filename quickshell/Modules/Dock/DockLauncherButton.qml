import QtQuick
import qs.Common
import qs.Services
import qs.Widgets

Item {
    id: root
    required property var options
    readonly property real hoverReach: dockApps?.surfaceContext?.host?.reveal === false ? 0 : (options?.hoverReach ?? 0)

    clip: false
    property var dockApps: null
    property bool isVertical: root.options.position === SettingsData.Position.Left || root.options.position === SettingsData.Position.Right
    property bool isHovered: mouseArea.containsMouse
    property bool showTooltip: mouseArea.containsMouse
    property real actualIconSize: 40

    readonly property string tooltipText: I18n.tr("Applications")

    function activate() {
        PopoutService.toggleDankLauncherV2();
    }

    function secondaryActivate() {
        CompositorService.toggleOverview(root.dockApps?.surfaceContext?.screen?.name);
    }

    MouseArea {
        id: mouseArea

        anchors.fill: parent
        anchors.topMargin: root.options?.position === SettingsData.Position.Bottom ? -root.hoverReach : 0
        anchors.bottomMargin: root.options?.position === SettingsData.Position.Top ? -root.hoverReach : 0
        anchors.leftMargin: root.options?.position === SettingsData.Position.Right ? -root.hoverReach : 0
        anchors.rightMargin: root.options?.position === SettingsData.Position.Left ? -root.hoverReach : 0
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) {
                root.secondaryActivate();
            } else {
                root.activate();
            }
        }
    }

    readonly property real hoverAnimOffset: hoverBounce.effectiveOffset

    DockHoverBounce {
        id: hoverBounce
        hovered: root.isHovered
        suppressed: mouseArea.pressed
        barHosted: root.dockApps?.barHosted ?? false
        position: root.options.position
        distance: root.actualIconSize
        effectId: root.options?.hoverEffect ?? ""
    }

    Item {
        id: visualContent
        anchors.fill: parent

        scale: hoverBounce.effectScale
        rotation: hoverBounce.effectRotation

        transform: Translate {
            x: isVertical ? hoverAnimOffset : 0
            y: isVertical ? 0 : hoverAnimOffset
        }

        DockHoverHighlight {
            anchors.centerIn: parent
            width: root.actualIconSize
            height: width
            strength: hoverBounce.effectHighlight
            z: -1
        }

        Item {
            anchors.centerIn: parent
            width: actualIconSize
            height: actualIconSize
            scale: root.options?.enlargeOnHover && root.isHovered ? (root.options?.enlargePercentage ?? 125) / 100 : 1

            LauncherLogo {
                anchors.centerIn: parent
                mode: root.options.launcherLogoMode
                size: actualIconSize + root.options.launcherLogoSizeOffset
                appsIconSize: actualIconSize - 4
                appsIconColor: Theme.widgetIconColor
                colorOverride: root.options.launcherLogoColorOverride
                brightness: root.options.launcherLogoBrightness
                contrast: root.options.launcherLogoContrast
                customPath: root.options.launcherLogoCustomPath
            }
        }
    }
}
