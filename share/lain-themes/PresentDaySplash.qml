import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: splash
        required property var modelData
        screen: modelData

        WlrLayershell.namespace: "lain-splash"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        color: "#000000"
        visible: true

        property var info: ({
            num: 1,
            title: "WEIRD",
            label: "Layer:01 WEIRD",
            quote: "I GOT AN E-MAIL",
            quote2: "GOD IS IN THE WIRED",
            wallpaper: "file://" + Quickshell.env("HOME") + "/.local/share/lain-themes/hq/hq-01-1920x1080.png",
            blue: "#8bc8d6",
            pink: "#c88a96",
            yellow: "#d8c89e",
            green: "#8fbfa8",
            crust: "#060a0b",
            base: "#0d1416",
            text: "#d8ecee"
        })

        property real t: 0.0
        property real sweep: 0.0
        property real flashOpacity: 0.34
        readonly property var fx: (info && info.fx && typeof info.fx === "object") ? info.fx : ({ scan: 0.58, tint: 0.035, vignette: 0.44 })
        property real glitch: 0.0
        property int phase: 0
        property var bootLines: [
            "NAVI // PROTOCOL 7",
            "WIRED CONNECTION ........ ESTABLISHED",
            "PRESENT DAY . PRESENT TIME",
            "OPENING LAYER:" + ("0" + info.num).slice(-2) + " " + info.title + " ..."
        ]

        function clamp01(v) { return Math.max(0.0, Math.min(1.0, v)); }
        function fadeIn(start) { return clamp01((t - start) * 5.0); }

        NumberAnimation on t { from: 0.0; to: 1.0; duration: 4300; easing.type: Easing.InOutQuad }
        NumberAnimation on sweep { from: -0.08; to: 1.08; duration: 4300; easing.type: Easing.InOutSine }
        NumberAnimation on flashOpacity { from: 0.34; to: 0.0; duration: 620; easing.type: Easing.OutQuad }

        Timer {
            interval: 1100
            running: true
            repeat: true
            onTriggered: { splash.glitch = 1.0; glitchReset.restart(); }
        }
        Timer {
            id: glitchReset
            interval: 80
            repeat: false
            onTriggered: splash.glitch = 0.0
        }
        Timer {
            interval: 480
            running: true
            repeat: true
            onTriggered: if (splash.phase < 4) splash.phase += 1
        }
        Timer {
            interval: 4750
            running: true
            onTriggered: {
                splash.phase = 4;
                Qt.quit();
            }
        }

        FileView {
            id: dataFile
            path: Quickshell.env("HOME") + "/.local/state/serpantinum/lain-splash.json"
            onLoaded: {
                try {
                    let d = JSON.parse(text());
                    if (d && d.wallpaper) {
                        if (!/^file:/.test(d.wallpaper)) d.wallpaper = "file://" + d.wallpaper;
                        splash.info = d;
                    } else if (d) {
                        splash.info = d;
                    }
                } catch (e) {}
            }
        }

        // Active layer key art (clean, typography-free still)
        Image {
            id: bg
            anchors.fill: parent
            source: splash.info.wallpaper
            fillMode: Image.PreserveAspectCrop
            smooth: true
            mipmap: true
            asynchronous: true
            opacity: fadeIn(0.06) * 0.88
            scale: 1.04 + (1.0 - splash.t) * 0.03
            onStatusChanged: {
                if (status === Image.Error && source !== "file://" + Quickshell.env("HOME") + "/.local/share/lain-themes/hq/hq-01-1920x1080.png")
                    source = "file://" + Quickshell.env("HOME") + "/.local/share/lain-themes/hq/hq-01-1920x1080.png";
            }
        }
        // dark CRT wash + vignette bands
        Rectangle { anchors.fill: parent; color: splash.info.crust; opacity: 0.28 }
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0.0; color: Qt.alpha(Qt.color(splash.info.crust), 0.86) }
                GradientStop { position: 0.22; color: Qt.alpha(Qt.color(splash.info.crust), 0.08) }
                GradientStop { position: 0.78; color: Qt.alpha(Qt.color(splash.info.crust), 0.08) }
                GradientStop { position: 1.0; color: Qt.alpha(Qt.color(splash.info.crust), 0.92) }
            }
        }

        // header chrome
        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: Math.round(splash.height * 0.055)
            color: Qt.alpha(Qt.color(splash.info.crust), 0.80)
            border.color: splash.info.blue
            border.width: 1
            opacity: fadeIn(0.10)
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: Math.round(splash.width * 0.035)
                anchors.verticalCenter: parent.verticalCenter
                width: Math.round(splash.width * 0.006)
                height: parent.height * 0.5
                color: splash.info.pink
            }
            Text {
                anchors.left: parent.left
                anchors.leftMargin: Math.round(splash.width * 0.055)
                anchors.verticalCenter: parent.verticalCenter
                text: "NAVI // PROTOCOL 7"
                color: splash.info.blue
                font.family: "Silkscreen"
                font.pixelSize: Math.round(splash.height * 0.021)
                font.letterSpacing: 3
            }
            Text {
                anchors.right: parent.right
                anchors.rightMargin: Math.round(splash.width * 0.035)
                anchors.verticalCenter: parent.verticalCenter
                text: "SERIAL EXPERIMENTS LAIN  //  13 LAYERS"
                color: splash.info.yellow
                font.family: "Silkscreen"
                font.pixelSize: Math.round(splash.height * 0.018)
                font.letterSpacing: 2
                opacity: 0.85
            }
        }

        // center title
        Column {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -Math.round(splash.height * 0.02)
            spacing: Math.round(splash.height * 0.006)

            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                width: dayText.implicitWidth + Math.round(splash.width * 0.02)
                height: dayText.implicitHeight
                Text {
                    id: dayText
                    anchors.centerIn: parent
                    text: "present day"
                    color: splash.info.blue
                    font.family: "Pixelify Sans"
                    font.weight: Font.Bold
                    font.pixelSize: Math.round(splash.height * 0.115)
                    opacity: fadeIn(0.04)
                }
                Text {
                    anchors.centerIn: parent
                    anchors.horizontalCenterOffset: Math.round(splash.glitch * 7)
                    text: "present day"
                    color: splash.info.pink
                    font.family: "Pixelify Sans"
                    font.weight: Font.Bold
                    font.pixelSize: dayText.font.pixelSize
                    opacity: fadeIn(0.04) * splash.glitch * 0.55
                }
            }
            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                width: timeText.implicitWidth + Math.round(splash.width * 0.02)
                height: timeText.implicitHeight
                Text {
                    id: timeText
                    anchors.centerIn: parent
                    text: "present time"
                    color: splash.info.pink
                    font.family: "Pixelify Sans"
                    font.weight: Font.Bold
                    font.pixelSize: Math.round(splash.height * 0.115)
                    opacity: fadeIn(0.63)
                }
                Text {
                    anchors.centerIn: parent
                    anchors.horizontalCenterOffset: -Math.round(splash.glitch * 7)
                    text: "present time"
                    color: splash.info.blue
                    font.family: "Pixelify Sans"
                    font.weight: Font.Bold
                    font.pixelSize: timeText.font.pixelSize
                    opacity: fadeIn(0.63) * splash.glitch * 0.55
                }
            }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.round(splash.width * 0.46)
                height: 1
                color: splash.info.blue
                opacity: fadeIn(0.20) * 0.7
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: splash.info.quote || ""
                color: splash.info.text
                font.family: "Pixelify Sans"
                    font.weight: Font.Bold
                font.pixelSize: Math.round(splash.height * 0.042)
                opacity: fadeIn(0.24)
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "LAYER:" + ("0" + splash.info.num).slice(-2) + "  " + splash.info.title + "   //   " + (splash.info.quote2 || "")
                color: splash.info.yellow
                font.family: "Departure Mono"
                font.pixelSize: Math.round(splash.height * 0.020)
                font.letterSpacing: 2
                opacity: fadeIn(0.30) * 0.9
            }
        }

        // boot log bottom-left
        Column {
            anchors.left: parent.left
            anchors.leftMargin: Math.round(splash.width * 0.035)
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Math.round(splash.height * 0.05)
            spacing: Math.round(splash.height * 0.006)
            Repeater {
                model: splash.bootLines
                delegate: Text {
                    required property string modelData
                    required property int index
                    visible: index < splash.phase
                    text: (index === 0 ? "> " : "  ") + modelData
                    color: index === 2 ? splash.info.pink : (index === 3 ? splash.info.yellow : splash.info.blue)
                    font.family: "Departure Mono"
                    font.pixelSize: Math.round(splash.height * 0.0185)
                    opacity: visible ? 0.92 : 0.0
                }
            }
        }
        Text {
            anchors.right: parent.right
            anchors.rightMargin: Math.round(splash.width * 0.035)
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Math.round(splash.height * 0.05)
            text: "USER ID: " + (splash.info.title || "WEIRD") + "  //  >_"
            color: splash.info.green
            font.family: "Departure Mono"
            font.pixelSize: Math.round(splash.height * 0.0185)
            font.letterSpacing: 2
            opacity: fadeIn(0.58) * 0.85
        }

        // moving CRT sweep line + soft glow
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            y: Math.round(splash.sweep * splash.height)
            height: Math.max(2, Math.round(splash.height * 0.0025))
            color: splash.info.blue
            opacity: 0.35
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width
                height: Math.round(splash.height * 0.08)
                y: -height + 2
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Qt.alpha(Qt.color(splash.info.blue), 0.0) }
                    GradientStop { position: 1.0; color: Qt.alpha(Qt.color(splash.info.blue), 0.15) }
                }
            }
        }

        // CRT scanlines
        Column {
            anchors.fill: parent
            opacity: 0.19
            spacing: 3
            Repeater {
                model: Math.ceil(parent.height / 4)
                Rectangle { width: splash.width; height: 1; color: Qt.alpha(Qt.color(splash.info.crust), 0.92) }
            }
        }

        // layer-tinted calibration brackets frame the boot screen
        Item {
            anchors.fill: parent
            anchors.margins: Math.round(splash.height * 0.022)
            opacity: fadeIn(0.12) * 0.85
            readonly property int arm: Math.max(16, Math.round(splash.height * 0.045))
            Rectangle { anchors.top: parent.top; anchors.left: parent.left; width: parent.arm; height: 1; color: splash.info.yellow }
            Rectangle { anchors.top: parent.top; anchors.left: parent.left; width: 1; height: parent.arm; color: splash.info.yellow }
            Rectangle { anchors.top: parent.top; anchors.right: parent.right; width: parent.arm; height: 1; color: splash.info.pink }
            Rectangle { anchors.top: parent.top; anchors.right: parent.right; width: 1; height: parent.arm; color: splash.info.pink }
            Rectangle { anchors.bottom: parent.bottom; anchors.left: parent.left; width: parent.arm; height: 1; color: splash.info.pink }
            Rectangle { anchors.bottom: parent.bottom; anchors.left: parent.left; width: 1; height: parent.arm; color: splash.info.pink }
            Rectangle { anchors.bottom: parent.bottom; anchors.right: parent.right; width: parent.arm; height: 1; color: splash.info.blue }
            Rectangle { anchors.bottom: parent.bottom; anchors.right: parent.right; width: 1; height: parent.arm; color: splash.info.blue }
        }

        // power-on white flash + fade to black
        Rectangle {
            anchors.fill: parent
            color: splash.info.blue
            opacity: splash.flashOpacity
        }
        Rectangle {
            anchors.fill: parent
            color: "#000000"
            opacity: splash.clamp01((splash.t - 0.90) / 0.10)
        }
    }
}
