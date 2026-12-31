import QtQuick
import QtQuick.Window
import "../"

// Serial Experiments Lain CRT backdrop — zero heavy GPU blur shaders.
// Combines active layer wallpaper, deep phosphor glass tint, pixel-sharp
// scanlines, slow CRT refresh beam, vignette gradients, and calibration brackets.
Item {
    id: backdrop
    required property var screenRoot

    anchors.fill: parent
    z: 0

    // Base CRT phosphor void
    Rectangle {
        anchors.fill: parent
        color: screenRoot.bgColor
    }

    // Active layer wallpaper (dimmed & crisp — no expensive MultiEffect blur)
    Image {
        id: wallView
        anchors.fill: parent
        source: screenRoot.wallpaperSource
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
        opacity: screenRoot.inputActive ? 0.28 : 0.42
        sourceSize: Qt.size(
            Math.ceil(parent.width * (Screen.devicePixelRatio || 1)),
            Math.ceil(parent.height * (Screen.devicePixelRatio || 1))
        )
        Behavior on opacity {
            enabled: !screenRoot.isUnlocking
            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
        }
        onStatusChanged: {
            if (status === Image.Error) {
                let fallback = "file://" + Caching.getCacheDir("wallpaper") + "/current_wallpaper.png";
                if (source.toString() !== fallback) source = fallback;
            }
        }
    }

    // Deep CRT glass scrim (darkens cleanly behind login terminal)
    Rectangle {
        anchors.fill: parent
        color: screenRoot.bgColor
        opacity: screenRoot.inputActive ? 0.68 : 0.50
        Behavior on opacity {
            enabled: !screenRoot.isUnlocking
            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
        }
    }

    // Layer-tinted glass wash (keeps the lock screen in the active layer's hue)
    Rectangle {
        anchors.fill: parent
        color: screenRoot.inkColor
        opacity: screenRoot.inputActive ? 0.05 : 0.035
        Behavior on opacity {
            enabled: !screenRoot.isUnlocking
            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
        }
    }

    // Subtle phosphor tint glow from center (cheap gradient — zero shader cost)
    Rectangle {
        anchors.fill: parent
        opacity: screenRoot.inputActive ? 0.14 : 0.10
        gradient: Gradient {
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.45; color: screenRoot.inkColor }
            GradientStop { position: 0.55; color: screenRoot.inkColor }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    // Pixel-sharp CRT horizontal scanlines
    Image {
        anchors.fill: parent
        source: "file://" + Caching.serpantinumDir + "/assets/lain/scanlines.png"
        fillMode: Image.Tile
        smooth: false
        opacity: 0.62
    }

    // Slow horizontal CRT refresh sweep beam
    Rectangle {
        id: sweepBeam
        width: parent.width
        height: Math.max(screenRoot.s(64), Math.round(parent.height * 0.09))
        opacity: 0.09
        gradient: Gradient {
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.5; color: screenRoot.inkColor }
            GradientStop { position: 1.0; color: "transparent" }
        }
        NumberAnimation on y {
            running: !screenRoot.isUnlocking
            loops: Animation.Infinite
            from: -sweepBeam.height
            to: backdrop.height
            duration: 9000
            easing.type: Easing.Linear
        }
    }

    // Crisp horizontal glitch bars (briefly visible on failed auth)
    Rectangle {
        visible: screenRoot.glitchActive
        x: 0
        y: Math.round(parent.height * 0.27)
        width: parent.width
        height: screenRoot.s(3)
        color: screenRoot.accentColor
        opacity: 0.65
    }
    Rectangle {
        visible: screenRoot.glitchActive
        x: 0
        y: Math.round(parent.height * 0.61)
        width: parent.width
        height: screenRoot.s(2)
        color: screenRoot.inkColor
        opacity: 0.7
    }
    Rectangle {
        visible: screenRoot.glitchActive
        anchors.fill: parent
        color: screenRoot.accentColor
        opacity: 0.08
    }

    // Four-edge CRT tube vignette
    Rectangle {
        anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
        height: Math.round(parent.height * 0.14)
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(screenRoot.bgColor.r, screenRoot.bgColor.g, screenRoot.bgColor.b, 0.82) }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }
    Rectangle {
        anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right
        height: Math.round(parent.height * 0.16)
        gradient: Gradient {
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 1.0; color: Qt.rgba(screenRoot.bgColor.r, screenRoot.bgColor.g, screenRoot.bgColor.b, 0.88) }
        }
    }
    Rectangle {
        anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.left: parent.left
        width: Math.round(parent.width * 0.07)
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(screenRoot.bgColor.r, screenRoot.bgColor.g, screenRoot.bgColor.b, 0.72) }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }
    Rectangle {
        anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.right: parent.right
        width: Math.round(parent.width * 0.07)
        gradient: Gradient {
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 1.0; color: Qt.rgba(screenRoot.bgColor.r, screenRoot.bgColor.g, screenRoot.bgColor.b, 0.72) }
        }
    }

    // Tiny phosphor status line (layer identity, top-left inside the brackets)
    Text {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.leftMargin: screenRoot.s(26)
        anchors.topMargin: screenRoot.s(24)
        text: "NAVI // " + String("LAYER:" + screenRoot.layerNumStr + " " + screenRoot.layerTitle).toUpperCase() + "  //  7.83Hz"
        color: screenRoot.inkColor
        opacity: 0.55
        font.family: "Departure Mono"
        font.pixelSize: screenRoot.s(10)
        font.letterSpacing: 1.5
    }

    // Subtle outer CRT frame hairline + oscilloscope corner brackets
    Item {
        anchors.fill: parent
        anchors.margins: screenRoot.s(14)

        readonly property int arm: screenRoot.s(22)
        readonly property int thick: 2

        Rectangle {
            anchors.fill: parent
            color: "transparent"
            border.width: 1
            border.color: Qt.rgba(screenRoot.inkColor.r, screenRoot.inkColor.g, screenRoot.inkColor.b, 0.18)
        }

        // Top-left bracket
        Rectangle { anchors.top: parent.top; anchors.left: parent.left; width: parent.arm; height: parent.thick; color: screenRoot.inkColor; opacity: 0.85 }
        Rectangle { anchors.top: parent.top; anchors.left: parent.left; width: parent.thick; height: parent.arm; color: screenRoot.inkColor; opacity: 0.85 }
        // Top-right bracket
        Rectangle { anchors.top: parent.top; anchors.right: parent.right; width: parent.arm; height: parent.thick; color: screenRoot.accentColor; opacity: 0.85 }
        Rectangle { anchors.top: parent.top; anchors.right: parent.right; width: parent.thick; height: parent.arm; color: screenRoot.accentColor; opacity: 0.85 }
        // Bottom-left bracket
        Rectangle { anchors.bottom: parent.bottom; anchors.left: parent.left; width: parent.arm; height: parent.thick; color: screenRoot.accentColor; opacity: 0.85 }
        Rectangle { anchors.bottom: parent.bottom; anchors.left: parent.left; width: parent.thick; height: parent.arm; color: screenRoot.accentColor; opacity: 0.85 }
        // Bottom-right bracket
        Rectangle { anchors.bottom: parent.bottom; anchors.right: parent.right; width: parent.arm; height: parent.thick; color: screenRoot.inkColor; opacity: 0.85 }
        Rectangle { anchors.bottom: parent.bottom; anchors.right: parent.right; width: parent.thick; height: parent.arm; color: screenRoot.inkColor; opacity: 0.85 }
    }
}
