import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

// WIRED AMBIENT // PROTOCOL-7 — Fullscreen multi-monitor Lain CRT screensaver.
// Falling katakana/hex signal streams + 7.83Hz Schumann oscilloscope + CRT clock
// + rotating Lain quotes. Press any key or click to exit; press 'L' to lock.
Variants {
    model: Quickshell.screens

    delegate: PanelWindow {
        id: amb
        required property var modelData
        screen: modelData

        WlrLayershell.namespace: "lain-wired-ambient"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        color: "#000000"
        visible: true

        property var info: ({
            num: 7,
            title: "SOCIETY",
            label: "Layer:07 SOCIETY",
            quote: "NO MATTER WHERE YOU GO, EVERYONE'S CONNECTED.",
            blue: "#8bc8d6",
            pink: "#c88a96",
            yellow: "#d4c89e",
            green: "#8ec0a4",
            crust: "#050908"
        })

        readonly property color cBg: Qt.color(info.crust || "#050908")
        readonly property color cInk: Qt.color(info.blue || "#8bc8d6")
        readonly property color cAccent: Qt.color(info.pink || "#c88a96")
        readonly property color cYellow: Qt.color(info.yellow || "#d4c89e")
        readonly property color cGreen: Qt.color(info.green || "#8ec0a4")
        readonly property string layerNumStr: ("0" + (info.num || 7)).slice(-2)

        property date now: new Date()
        property real phase: 0.0
        property int quoteIdx: 0
        property bool cursorOn: true

        readonly property var quotes: [
            "NO MATTER WHERE YOU GO, EVERYONE'S CONNECTED.",
            "PRESENT DAY, PRESENT TIME.",
            "WHO IS THE USER?",
            "GOD IS IN THE WIRED.",
            "CLOSE THE WORLD, OPEN THE nExt.",
            "IF YOU AREN'T REMEMBERED, THEN YOU NEVER EXISTED.",
            "HELLO, NAVI.",
            "I AM LAIN."
        ]

        readonly property var glyphs: ["0x07", "ア", "イ", "ン", "7.83", "NAVI", "EGO", "WIRE", "LAIN", "P-7", "0xFF", "0x4C", "レイ", "接続", "記憶"]

        // Deterministic falling column positions (lightweight — zero heavy allocation)
        property var drops: []

        Component.onCompleted: {
            var arr = [];
            var cols = Math.max(12, Math.floor(width / 88));
            for (var i = 0; i < cols; i++) {
                arr.push({
                    x: (i + 0.35) * (width / cols),
                    y: Math.random() * height,
                    speed: 0.7 + Math.random() * 1.4,
                    seed: Math.floor(Math.random() * glyphs.length)
                });
            }
            drops = arr;
        }

        Process {
            command: ["cat", Quickshell.env("HOME") + "/.local/state/serpantinum/lain-splash.json"]
            running: true
            stdout: StdioCollector {
                onStreamFinished: {
                    try {
                        var p = JSON.parse(this.text);
                        if (p && p.id) amb.info = p;
                    } catch (e) {}
                }
            }
        }

        Timer {
            interval: 1000
            running: true
            repeat: true
            onTriggered: amb.now = new Date()
        }
        Timer {
            interval: 650
            running: true
            repeat: true
            onTriggered: amb.cursorOn = !amb.cursorOn
        }
        Timer {
            interval: 6500
            running: true
            repeat: true
            onTriggered: amb.quoteIdx = (amb.quoteIdx + 1) % amb.quotes.length
        }

        // Gentle ~20fps canvas tick (super low GPU usage on Intel HD 530)
        Timer {
            interval: 50
            running: true
            repeat: true
            onTriggered: {
                amb.phase += 0.08;
                ambCanvas.requestPaint();
            }
        }

        Rectangle { anchors.fill: parent; color: amb.cBg }

        // Signal rain + Schumann 7.83Hz horizon oscilloscope
        Canvas {
            id: ambCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);

                // Falling Protocol-7 glyphs
                ctx.font = "12px 'Departure Mono', monospace";
                for (var i = 0; i < amb.drops.length; i++) {
                    var d = amb.drops[i];
                    d.y += d.speed * 2.1;
                    if (d.y > height + 100) {
                        d.y = -40;
                        d.seed = (d.seed + 3) % amb.glyphs.length;
                    }
                    var g = amb.glyphs[(d.seed + Math.floor(amb.phase * 0.4)) % amb.glyphs.length];
                    ctx.fillStyle = (i % 4 === 0)
                        ? Qt.rgba(amb.cAccent.r, amb.cAccent.g, amb.cAccent.b, 0.28)
                        : Qt.rgba(amb.cInk.r, amb.cInk.g, amb.cInk.b, 0.24);
                    ctx.fillText(g, d.x, d.y);
                    ctx.fillStyle = Qt.rgba(amb.cGreen.r, amb.cGreen.g, amb.cGreen.b, 0.11);
                    ctx.fillText(amb.glyphs[(d.seed + 2) % amb.glyphs.length], d.x, d.y - 24);
                }

                // Horizon Schumann 7.83Hz sine waves
                var mid = height * 0.56;
                ctx.strokeStyle = Qt.rgba(amb.cInk.r, amb.cInk.g, amb.cInk.b, 0.28);
                ctx.lineWidth = 1.5;
                ctx.beginPath();
                for (var x = 0; x <= width; x += 6) {
                    var nx = x / width;
                    var y = mid + Math.sin(nx * Math.PI * 5 + amb.phase) * 34 + Math.sin(nx * Math.PI * 13 - amb.phase * 1.4) * 10;
                    if (x === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
                }
                ctx.stroke();

                ctx.strokeStyle = Qt.rgba(amb.cAccent.r, amb.cAccent.g, amb.cAccent.b, 0.20);
                ctx.lineWidth = 1;
                ctx.beginPath();
                for (var x2 = 0; x2 <= width; x2 += 6) {
                    var nx2 = x2 / width;
                    var y2 = mid + Math.cos(nx2 * Math.PI * 4 - amb.phase * 0.7) * 26;
                    if (x2 === 0) ctx.moveTo(x2, y2); else ctx.lineTo(x2, y2);
                }
                ctx.stroke();
            }
        }

        // Pixel-sharp CRT scanlines
        Image {
            anchors.fill: parent
            source: "file://" + Quickshell.env("HOME") + "/.local/share/lain-themes/terminal-scanline.png"
            fillMode: Image.Tile
            smooth: false
            opacity: 0.58
        }

        // Sweeping phosphor refresh bar
        Rectangle {
            id: ambBeam
            width: parent.width
            height: 90
            opacity: 0.08
            gradient: Gradient {
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 0.5; color: amb.cInk }
                GradientStop { position: 1.0; color: "transparent" }
            }
            NumberAnimation on y {
                loops: Animation.Infinite
                from: -90; to: amb.height
                duration: 10000
                easing.type: Easing.Linear
            }
        }

        // Center CRT clock & rotating anime quote
        ColumnLayout {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -24
            spacing: 12

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: "PROTOCOL-7  //  LAYER:" + amb.layerNumStr + " " + (amb.info.title || "SOCIETY")
                color: amb.cAccent
                font.family: "Silkscreen"
                font.pixelSize: 11
                font.letterSpacing: 2.0
            }

            Item {
                Layout.alignment: Qt.AlignHCenter
                implicitWidth: ambClock.implicitWidth + 8
                implicitHeight: ambClock.implicitHeight
                Text {
                    x: -2; y: 1
                    text: Qt.formatDateTime(amb.now, "HH:mm:ss")
                    color: amb.cAccent; opacity: 0.35
                    font.family: "Departure Mono"; font.pixelSize: amb.height < 960 ? 84 : 108; font.letterSpacing: 4
                }
                Text {
                    x: 2; y: -1
                    text: Qt.formatDateTime(amb.now, "HH:mm:ss")
                    color: amb.cInk; opacity: 0.32
                    font.family: "Departure Mono"; font.pixelSize: amb.height < 960 ? 84 : 108; font.letterSpacing: 4
                }
                Text {
                    id: ambClock
                    text: Qt.formatDateTime(amb.now, "HH:mm:ss")
                    color: amb.info.text || "#eef8f6"
                    font.family: "Departure Mono"; font.pixelSize: amb.height < 960 ? 84 : 108; font.letterSpacing: 4
                }
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 6
                Text {
                    text: amb.quotes[amb.quoteIdx]
                    color: amb.cYellow
                    font.family: "Pixelify Sans"
                    font.bold: true
                    font.pixelSize: amb.height < 960 ? 22 : 28
                    font.letterSpacing: 1.4
                }
                Rectangle {
                    Layout.preferredWidth: 11; Layout.preferredHeight: 20
                    color: amb.cYellow
                    opacity: amb.cursorOn ? 0.9 : 0.0
                }
            }
        }

        // Corner calibration brackets
        Item {
            anchors.fill: parent
            anchors.margins: 18
            Rectangle { anchors.top: parent.top; anchors.left: parent.left; width: 28; height: 2; color: amb.cInk; opacity: 0.8 }
            Rectangle { anchors.top: parent.top; anchors.left: parent.left; width: 2; height: 28; color: amb.cInk; opacity: 0.8 }
            Rectangle { anchors.top: parent.top; anchors.right: parent.right; width: 28; height: 2; color: amb.cAccent; opacity: 0.8 }
            Rectangle { anchors.top: parent.top; anchors.right: parent.right; width: 2; height: 28; color: amb.cAccent; opacity: 0.8 }
            Rectangle { anchors.bottom: parent.bottom; anchors.left: parent.left; width: 28; height: 2; color: amb.cAccent; opacity: 0.8 }
            Rectangle { anchors.bottom: parent.bottom; anchors.left: parent.left; width: 2; height: 28; color: amb.cAccent; opacity: 0.8 }
            Rectangle { anchors.bottom: parent.bottom; anchors.right: parent.right; width: 28; height: 2; color: amb.cInk; opacity: 0.8 }
            Rectangle { anchors.bottom: parent.bottom; anchors.right: parent.right; width: 2; height: 28; color: amb.cInk; opacity: 0.8 }
        }

        // Layer-tinted CRT tube vignette (cheap edge gradients, no shaders)
        Rectangle {
            anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
            height: Math.round(parent.height * 0.10)
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.alpha(amb.cBg, 0.90) }
                GradientStop { position: 1.0; color: Qt.alpha(amb.cBg, 0.0) }
            }
        }
        Rectangle {
            anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right
            height: Math.round(parent.height * 0.12)
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.alpha(amb.cBg, 0.0) }
                GradientStop { position: 1.0; color: Qt.alpha(amb.cBg, 0.92) }
            }
        }
        Rectangle {
            anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.left: parent.left
            width: Math.round(parent.width * 0.05)
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.alpha(amb.cBg, 0.80) }
                GradientStop { position: 1.0; color: Qt.alpha(amb.cBg, 0.0) }
            }
        }
        Rectangle {
            anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.right: parent.right
            width: Math.round(parent.width * 0.05)
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.alpha(amb.cBg, 0.0) }
                GradientStop { position: 1.0; color: Qt.alpha(amb.cBg, 0.80) }
            }
        }

        Text {
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 24
            anchors.horizontalCenter: parent.horizontalCenter
            text: "PRESS ANY KEY OR CLICK TO RETURN  //  [L] LOCK SCREEN"
            color: amb.cInk
            opacity: 0.62
            font.family: "Silkscreen"
            font.pixelSize: 9
            font.letterSpacing: 1.2
        }

        // Fullscreen click/key capture
        Item {
            anchors.fill: parent
            focus: true
            Keys.onPressed: (event) => {
                if (event.key === Qt.Key_L) {
                    Quickshell.execDetached(["lain-lock"]);
                }
                Qt.quit();
            }
            MouseArea {
                anchors.fill: parent
                onClicked: Qt.quit()
            }
        }
    }
}
