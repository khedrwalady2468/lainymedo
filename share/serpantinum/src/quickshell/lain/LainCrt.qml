import QtQuick
import Quickshell
import Quickshell.Wayland
import "../"

// Lain OS global CRT film: layer-tinted scanlines, tube vignette, phosphor band
// and calibration brackets. Static (no timers/animations) so idle GPU cost is zero.
Variants {
    model: Quickshell.screens

    delegate: PanelWindow {
        id: crtWindow
        required property var modelData
        screen: modelData

        visible: ThemeBackend.lainCrtEnabled
        WlrLayershell.namespace: "lain-crt"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        focusable: false
        color: "transparent"

        anchors { top: true; bottom: true; left: true; right: true }
        mask: Region {}

        readonly property color ink: ThemeBackend.lainBlue
        readonly property color accent: ThemeBackend.lainPink
        readonly property color warm: ThemeBackend.lainYellow
        readonly property color dark: ThemeBackend.lainCrust
        readonly property var fx: ThemeBackend.lainFx ? ThemeBackend.lainFx : ({})
        readonly property real scanOpacity: {
            var v = fx && fx.scan !== undefined ? Number(fx.scan) : 0.58;
            return isNaN(v) ? 0.58 : Math.max(0.0, Math.min(0.85, v));
        }
        readonly property real tintOpacity: {
            var v = fx && fx.tint !== undefined ? Number(fx.tint) : 0.035;
            return isNaN(v) ? 0.035 : Math.max(0.0, Math.min(0.12, v));
        }
        readonly property real vig: {
            var v = fx && fx.vignette !== undefined ? Number(fx.vignette) : 0.44;
            return isNaN(v) ? 0.44 : Math.max(0.20, Math.min(0.75, v));
        }

        // Layer-tinted glass wash across the whole tube
        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(crtWindow.ink.r, crtWindow.ink.g, crtWindow.ink.b, crtWindow.tintOpacity)
        }

        // Soft static phosphor band (sits at the upper-middle of the tube)
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            y: Math.round(crtWindow.height * 0.18)
            height: Math.round(crtWindow.height * 0.16)
            opacity: 0.5
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(crtWindow.ink.r, crtWindow.ink.g, crtWindow.ink.b, 0.0) }
                GradientStop { position: 0.5; color: Qt.rgba(crtWindow.ink.r, crtWindow.ink.g, crtWindow.ink.b, 0.045) }
                GradientStop { position: 1.0; color: Qt.rgba(crtWindow.ink.r, crtWindow.ink.g, crtWindow.ink.b, 0.0) }
            }
        }

        Image {
            anchors.fill: parent
            source: "file://" + Caching.serpantinumDir + "/assets/lain/scanlines.png"
            fillMode: Image.Tile
            smooth: false
            opacity: crtWindow.scanOpacity
        }

        // Layer-tinted tube vignette, four edges
        Rectangle {
            anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
            height: Math.round(crtWindow.height * 0.06)
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(crtWindow.dark.r, crtWindow.dark.g, crtWindow.dark.b, Math.min(0.82, crtWindow.vig + 0.06)) }
                GradientStop { position: 1.0; color: Qt.rgba(crtWindow.dark.r, crtWindow.dark.g, crtWindow.dark.b, 0.0) }
            }
        }
        Rectangle {
            anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right
            height: Math.round(crtWindow.height * 0.07)
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(crtWindow.dark.r, crtWindow.dark.g, crtWindow.dark.b, 0.0) }
                GradientStop { position: 1.0; color: Qt.rgba(crtWindow.dark.r, crtWindow.dark.g, crtWindow.dark.b, Math.min(0.86, crtWindow.vig + 0.10)) }
            }
        }
        Rectangle {
            anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.left: parent.left
            width: Math.round(crtWindow.width * 0.022)
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(crtWindow.dark.r, crtWindow.dark.g, crtWindow.dark.b, Math.min(0.80, crtWindow.vig + 0.04)) }
                GradientStop { position: 1.0; color: Qt.rgba(crtWindow.dark.r, crtWindow.dark.g, crtWindow.dark.b, 0.0) }
            }
        }
        Rectangle {
            anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.right: parent.right
            width: Math.round(crtWindow.width * 0.022)
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(crtWindow.dark.r, crtWindow.dark.g, crtWindow.dark.b, 0.0) }
                GradientStop { position: 1.0; color: Qt.rgba(crtWindow.dark.r, crtWindow.dark.g, crtWindow.dark.b, Math.min(0.80, crtWindow.vig + 0.04)) }
            }
        }

        // Subtle inner tube hairline + oscilloscope corner brackets
        Item {
            anchors.fill: parent
            anchors.margins: Math.round(Math.min(crtWindow.width, crtWindow.height) * 0.012)

            readonly property int arm: Math.max(12, Math.round(Math.min(crtWindow.width, crtWindow.height) * 0.022))
            readonly property int thick: 1

            Rectangle {
                anchors.fill: parent
                color: "transparent"
                border.width: 1
                border.color: Qt.rgba(crtWindow.ink.r, crtWindow.ink.g, crtWindow.ink.b, 0.10)
            }

            Rectangle { anchors.top: parent.top; anchors.left: parent.left; width: parent.arm; height: parent.thick; color: crtWindow.warm; opacity: 0.55 }
            Rectangle { anchors.top: parent.top; anchors.left: parent.left; width: parent.thick; height: parent.arm; color: crtWindow.warm; opacity: 0.55 }
            Rectangle { anchors.top: parent.top; anchors.right: parent.right; width: parent.arm; height: parent.thick; color: crtWindow.accent; opacity: 0.50 }
            Rectangle { anchors.top: parent.top; anchors.right: parent.right; width: parent.thick; height: parent.arm; color: crtWindow.accent; opacity: 0.50 }
            Rectangle { anchors.bottom: parent.bottom; anchors.left: parent.left; width: parent.arm; height: parent.thick; color: crtWindow.accent; opacity: 0.50 }
            Rectangle { anchors.bottom: parent.bottom; anchors.left: parent.left; width: parent.thick; height: parent.arm; color: crtWindow.accent; opacity: 0.50 }
            Rectangle { anchors.bottom: parent.bottom; anchors.right: parent.right; width: parent.arm; height: parent.thick; color: crtWindow.ink; opacity: 0.55 }
            Rectangle { anchors.bottom: parent.bottom; anchors.right: parent.right; width: parent.thick; height: parent.arm; color: crtWindow.ink; opacity: 0.55 }
        }
    }
}
