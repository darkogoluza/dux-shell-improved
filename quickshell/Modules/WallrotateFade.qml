pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Common
import qs.Services

Variants {
    model: WallrotateService.fade ? Quickshell.screens : []

    PanelWindow {
        id: win

        required property var modelData
        readonly property var fade: WallrotateService.fade
        readonly property bool loaded: fromImage.status === Image.Ready && toImage.status === Image.Ready
        readonly property bool failed: fromImage.status === Image.Error || toImage.status === Image.Error

        screen: modelData
        color: "transparent"
        mask: Region {}

        WlrLayershell.namespace: "dms:wallrotate-fade"
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.exclusionMode: ExclusionMode.Ignore

        anchors.top: true
        anchors.bottom: true
        anchors.left: true
        anchors.right: true

        onFailedChanged: {
            if (failed)
                WallrotateService.fadeFinished(fade?.seq ?? 0, false);
        }

        Image {
            id: fromImage
            visible: false
            asynchronous: true
            source: win.fade ? Paths.toFileUrl(win.fade.from) : ""
        }

        Image {
            id: toImage
            visible: false
            asynchronous: true
            source: win.fade ? Paths.toFileUrl(win.fade.to) : ""
        }

        ShaderEffect {
            id: effect

            property variant source1: fromImage
            property variant source2: toImage
            property real progress: 0
            property real fit: win.fade?.fit ? 1 : 0
            property real imageWidth1: Math.max(fromImage.implicitWidth, 1)
            property real imageHeight1: Math.max(fromImage.implicitHeight, 1)
            property real imageWidth2: Math.max(toImage.implicitWidth, 1)
            property real imageHeight2: Math.max(toImage.implicitHeight, 1)
            property real screenWidth: Math.max(width, 1)
            property real screenHeight: Math.max(height, 1)

            anchors.fill: parent
            visible: win.loaded
            fragmentShader: Qt.resolvedUrl("../Shaders/qsb/wallrotate_fade.frag.qsb")

            NumberAnimation on progress {
                from: 0
                to: 1
                duration: win.fade?.durationMs ?? 1000
                running: win.loaded
                onFinished: WallrotateService.fadeFinished(win.fade?.seq ?? 0, effect.GraphicsInfo.api !== GraphicsInfo.Software)
            }
        }
    }
}
