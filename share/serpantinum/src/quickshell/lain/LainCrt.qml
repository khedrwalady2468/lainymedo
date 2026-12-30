import QtQuick
import Quickshell
import Quickshell.Wayland
import "../"

// Lain OS global CRT film: static scanlines + tube vignette.
// Sits above normal surfaces on every screen, child of no input (mask empty).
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

        Image {
            anchors.fill: parent
            source: "file://" + Caching.serpantinumDir + "/assets/lain/scanlines.png"
            fillMode: Image.Tile
            smooth: false
            opacity: 0.58
        }

        // soft tube vignette, four edges
        Rectangle {
            anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
            height: Math.round(crtWindow.height * 0.055)
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(0, 0.02, 0.025, 0.42) }
                GradientStop { position: 1.0; color: Qt.rgba(0, 0.02, 0.025, 0.0) }
            }
        }
        Rectangle {
            anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right
            height: Math.round(crtWindow.height * 0.065)
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(0, 0.02, 0.025, 0.0) }
                GradientStop { position: 1.0; color: Qt.rgba(0, 0.02, 0.025, 0.48) }
            }
        }
        Rectangle {
            anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.left: parent.left
            width: Math.round(crtWindow.width * 0.022)
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(0, 0.02, 0.03, 0.40) }
                GradientStop { position: 1.0; color: Qt.rgba(0, 0.02, 0.03, 0.0) }
            }
        }
        Rectangle {
            anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.right: parent.right
            width: Math.round(crtWindow.width * 0.022)
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(0, 0.02, 0.03, 0.0) }
                GradientStop { position: 1.0; color: Qt.rgba(0, 0.02, 0.03, 0.40) }
            }
        }
    }
}
