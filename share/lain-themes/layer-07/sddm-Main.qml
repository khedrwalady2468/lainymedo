// lainymedo SDDM theme — Copland OS v1.3.0 / NAVI Terminal (fictional 1998 anime CRT).
// Self-contained: Main.qml + background.png + scanlines.png + fonts/ next to this file.
// Generated per LAYER from lain-sddm-template.qml. Install with `lain-sddm-install`.
import QtQuick
import QtQuick.Layouts
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#050908"

    // Active Layer palette & fictional NAVI metadata
    readonly property string bgHex: "#050908"
    readonly property string ink: "#8bc8d6"
    readonly property string accent: "#c88a96"
    readonly property string scan: "#8ec0a4"
    readonly property string green: "#8ec0a4"
    readonly property string yellow: "#d4c89e"
    readonly property string layerNum: "07"
    readonly property string layerTitle: "SOCIETY"
    readonly property string layerLabel: "Layer:07 SOCIETY"
    readonly property string layerQuote: "NO MATTER WHERE YOU GO, EVERYONE'S CONNECTED."
    readonly property string layerQuote2: "HELLO NAVI"

    // Responsive scale helper (clean on both 1920x1080 and 1600x900)
    readonly property bool isWide: root.width >= 1220
    readonly property real uiScale: Math.max(0.84, Math.min(1.0, root.width / 1600))
    function s(v) { return Math.round(v * uiScale); }

    // Runtime UI state
    property bool authBusy: false
    property bool authFailed: false
    property bool revealPassword: false
    property bool glitchActive: false
    property real glitchX: 0
    property bool ledOn: true
    property bool cursorOn: true
    property int waveFrame: 0
    property string armedPower: ""
    property date now: new Date()
    property string statusMsg: "> PRESENT DAY, PRESENT TIME. // ENTER CREDENTIALS"

    readonly property var waveFrames: [
        "──╱╲──────╱╲────",
        "────╱╲──────╱╲──",
        "──────╱╲──────╱╲",
        "╲──────╱╲──────╱",
        "──╲──────╱╲─────",
        "╱──╲────╱──╲────"
    ]

    readonly property var rxHex: [
        "0x7F 0x4E 0x41 0x56",
        "0x50 0x52 0x4F 0x54",
        "0x4C 0x41 0x49 0x4E",
        "0x43 0x4F 0x50 0x4C",
        "0x07 0x07 0xFF 0x00",
        "0x57 0x49 0x52 0x45"
    ]

    readonly property bool capsOn: (typeof keyboard !== "undefined" && keyboard) ? Boolean(keyboard.capsLock) : false
    readonly property string currentKbLabel: {
        if (typeof keyboard === "undefined" || !keyboard || !keyboard.layouts) return "US";
        try {
            var lay = keyboard.layouts[keyboard.currentLayout];
            if (lay && lay.shortName) return String(lay.shortName).toUpperCase();
        } catch (e) {}
        return "US";
    }

    function cycleKbLayout() {
        if (typeof keyboard === "undefined" || !keyboard || !keyboard.layouts) return;
        try {
            var cnt = keyboard.layouts.length || 0;
            if (cnt > 1) keyboard.currentLayout = (keyboard.currentLayout + 1) % cnt;
        } catch (e) {}
    }

    function submitLogin() {
        if (root.authBusy) return;
        if (username.text.trim() === "") {
            root.authFailed = true;
            root.statusMsg = "> ERROR // USER ID REQUIRED";
            username.forceActiveFocus();
            root.triggerGlitch();
            return;
        }
        root.authFailed = false;
        root.authBusy = true;
        root.statusMsg = "> CONNECTING TO THE WIRED...";
        var idx = (typeof session.index === "number" && session.index >= 0) ? session.index : 0;
        sddm.login(username.text, password.text, idx);
    }

    function triggerGlitch() {
        root.glitchActive = true;
        glitchTimer.restart();
        shakeAnim.restart();
    }

    function pressPower(action) {
        if (root.armedPower === action) {
            root.armedPower = "";
            disarmTimer.stop();
            if (action === "suspend" && sddm.canSuspend) sddm.suspend();
            else if (action === "reboot" && sddm.canReboot) sddm.reboot();
            else if (action === "poweroff" && sddm.canPowerOff) sddm.powerOff();
        } else {
            root.armedPower = action;
            disarmTimer.restart();
        }
    }

    // Bundled retro Lain fonts (copied next to Main.qml by lain-sddm-install)
    FontLoader { id: pixelFont; source: "fonts/PixelifySans-Bold.ttf" }
    FontLoader { id: monoFont; source: "fonts/DepartureMono-Regular.otf" }
    FontLoader { id: silkFont; source: "fonts/Silkscreen-Bold.ttf" }

    readonly property string fPixel: pixelFont.status === FontLoader.Ready ? pixelFont.name : "monospace"
    readonly property string fMono: monoFont.status === FontLoader.Ready ? monoFont.name : "monospace"
    readonly property string fSilk: silkFont.status === FontLoader.Ready ? silkFont.name : "monospace"

    Connections {
        target: sddm
        function onLoginFailed() {
            root.authBusy = false;
            root.authFailed = true;
            root.statusMsg = "> ACCESS DENIED // SIGNAL REJECTED";
            password.text = "";
            password.forceActiveFocus();
            root.triggerGlitch();
        }
        function onLoginSucceeded() {
            root.authFailed = false;
            root.statusMsg = "> LINK ESTABLISHED // WELCOME TO THE WIRED";
        }
    }

    // Timers (lightweight — CRT clock, LED pulse, ASCII wave, glitch disarm)
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            root.now = new Date();
            root.waveFrame = (root.waveFrame + 1) % root.waveFrames.length;
        }
    }
    Timer {
        interval: 620
        running: true
        repeat: true
        onTriggered: {
            root.ledOn = !root.ledOn;
            root.cursorOn = !root.cursorOn;
        }
    }
    Timer {
        id: glitchTimer
        interval: 260
        repeat: false
        onTriggered: root.glitchActive = false
    }
    Timer {
        id: disarmTimer
        interval: 4000
        repeat: false
        onTriggered: root.armedPower = ""
    }

    SequentialAnimation {
        id: shakeAnim
        NumberAnimation { target: root; property: "glitchX"; to: -12; duration: 35 }
        NumberAnimation { target: root; property: "glitchX"; to: 10; duration: 35 }
        NumberAnimation { target: root; property: "glitchX"; to: -8; duration: 35 }
        NumberAnimation { target: root; property: "glitchX"; to: 6; duration: 35 }
        NumberAnimation { target: root; property: "glitchX"; to: -3; duration: 35 }
        NumberAnimation { target: root; property: "glitchX"; to: 0; duration: 35 }
    }

    readonly property color frameColor: root.authFailed ? root.accent : (root.authBusy ? root.yellow : root.ink)

    // ── Backdrop: layer art + deep phosphor tint + fast tiled CRT scanlines ──
    Image {
        anchors.fill: parent
        source: "background.png"
        fillMode: Image.PreserveAspectCrop
        asynchronous: false
        opacity: 0.42
    }

    Rectangle {
        anchors.fill: parent
        color: root.bgHex
        opacity: 0.64
    }

    // Subtle phosphor horizon glow
    Rectangle {
        anchors.fill: parent
        opacity: 0.11
        gradient: Gradient {
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.45; color: root.ink }
            GradientStop { position: 0.55; color: root.ink }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    // Fast single-image tiled CRT scanlines (replaces 270-Rectangle Repeater)
    Image {
        anchors.fill: parent
        source: "scanlines.png"
        fillMode: Image.Tile
        smooth: false
        opacity: 0.62
    }

    // Slow CRT vertical phosphor refresh sweep
    Rectangle {
        id: sweepBeam
        width: parent.width
        height: Math.max(72, Math.round(parent.height * 0.09))
        opacity: 0.08
        gradient: Gradient {
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.5; color: root.ink }
            GradientStop { position: 1.0; color: "transparent" }
        }
        NumberAnimation on y {
            loops: Animation.Infinite
            from: -sweepBeam.height
            to: root.height
            duration: 9500
            easing.type: Easing.Linear
        }
    }

    // Glitch flash bars on ACCESS DENIED
    Rectangle { visible: root.glitchActive; x: 0; y: Math.round(parent.height * 0.28); width: parent.width; height: 3; color: root.accent; opacity: 0.7 }
    Rectangle { visible: root.glitchActive; x: 0; y: Math.round(parent.height * 0.64); width: parent.width; height: 2; color: root.ink; opacity: 0.75 }
    Rectangle { visible: root.glitchActive; anchors.fill: parent; color: root.accent; opacity: 0.08 }

    // 4-edge CRT tube vignette
    Rectangle {
        anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
        height: Math.round(parent.height * 0.14)
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.80) }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }
    Rectangle {
        anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right
        height: Math.round(parent.height * 0.16)
        gradient: Gradient {
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.86) }
        }
    }
    Rectangle {
        anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.left: parent.left
        width: Math.round(parent.width * 0.07)
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.68) }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }
    Rectangle {
        anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.right: parent.right
        width: Math.round(parent.width * 0.07)
        gradient: Gradient {
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.68) }
        }
    }

    // Outer CRT glass frame + oscilloscope corner brackets
    Item {
        anchors.fill: parent
        anchors.margins: root.s(14)

        Rectangle {
            anchors.fill: parent
            color: "transparent"
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.10)
        }
        Rectangle { anchors.top: parent.top; anchors.left: parent.left; width: root.s(26); height: 2; color: root.ink; opacity: 0.9 }
        Rectangle { anchors.top: parent.top; anchors.left: parent.left; width: 2; height: root.s(26); color: root.ink; opacity: 0.9 }
        Rectangle { anchors.top: parent.top; anchors.right: parent.right; width: root.s(26); height: 2; color: root.accent; opacity: 0.9 }
        Rectangle { anchors.top: parent.top; anchors.right: parent.right; width: 2; height: root.s(26); color: root.accent; opacity: 0.9 }
        Rectangle { anchors.bottom: parent.bottom; anchors.left: parent.left; width: root.s(26); height: 2; color: root.accent; opacity: 0.9 }
        Rectangle { anchors.bottom: parent.bottom; anchors.left: parent.left; width: 2; height: root.s(26); color: root.accent; opacity: 0.9 }
        Rectangle { anchors.bottom: parent.bottom; anchors.right: parent.right; width: root.s(26); height: 2; color: root.ink; opacity: 0.9 }
        Rectangle { anchors.bottom: parent.bottom; anchors.right: parent.right; width: 2; height: root.s(26); color: root.ink; opacity: 0.9 }
    }

    // ── Top NAVI Telemetry Header ────────────────────────────────────────────
    Item {
        id: topBar
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: root.s(24)
        anchors.leftMargin: root.s(30)
        anchors.rightMargin: root.s(30)
        height: root.s(28)

        Row {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: root.s(9)

            Rectangle {
                width: root.s(7)
                height: root.s(7)
                anchors.verticalCenter: parent.verticalCenter
                color: root.green
                opacity: root.ledOn ? 1.0 : 0.25
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "COPLAND OS v1.3.0  //  TACHIBANA LABS"
                color: root.ink
                font.family: root.fSilk
                font.pixelSize: root.s(10)
                font.letterSpacing: 0.8
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "|"
                color: root.ink
                opacity: 0.35
                font.family: root.fMono
                font.pixelSize: root.s(11)
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.layerLabel.toUpperCase()
                color: root.accent
                font.family: root.fSilk
                font.pixelSize: root.s(10)
                font.letterSpacing: 0.8
            }
        }

        Text {
            anchors.centerIn: parent
            visible: root.width >= 1150
            text: "ワイヤード  //  WIRED TERMINAL"
            color: root.yellow
            opacity: 0.72
            font.family: root.fMono
            font.pixelSize: root.s(10)
            font.letterSpacing: 1.4
        }

        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: root.s(8)

            // CapsLock warning
            Rectangle {
                visible: root.capsOn
                anchors.verticalCenter: parent.verticalCenter
                width: capsLabel.implicitWidth + root.s(12)
                height: root.s(22)
                color: Qt.rgba(0.83, 0.78, 0.62, 0.20)
                border.width: 1
                border.color: root.yellow
                Text {
                    id: capsLabel
                    anchors.centerIn: parent
                    text: "! CAPS"
                    color: root.yellow
                    font.family: root.fSilk
                    font.pixelSize: root.s(9)
                }
            }

            // Clickable keyboard layout toggle
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: kbLabel.implicitWidth + root.s(14)
                height: root.s(22)
                color: kbMa.containsMouse ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.65)
                border.width: 1
                border.color: root.ink
                Text {
                    id: kbLabel
                    anchors.centerIn: parent
                    text: "KB:" + root.currentKbLabel
                    color: root.ink
                    font.family: root.fSilk
                    font.pixelSize: root.s(9)
                }
                MouseArea {
                    id: kbMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.cycleKbLayout()
                }
            }

            // Live CRT clock
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: clkLabel.implicitWidth + root.s(14)
                height: root.s(22)
                color: Qt.rgba(0, 0, 0, 0.65)
                border.width: 1
                border.color: Qt.rgba(1, 1, 1, 0.22)
                Text {
                    id: clkLabel
                    anchors.centerIn: parent
                    text: Qt.formatDateTime(root.now, "HH:mm:ss  yyyy-MM-dd")
                    color: "#eef8f6"
                    font.family: root.fMono
                    font.pixelSize: root.s(10)
                    font.letterSpacing: 0.8
                }
            }
        }
    }

    Rectangle {
        anchors.top: topBar.bottom
        anchors.topMargin: root.s(6)
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: root.s(30)
        anchors.rightMargin: root.s(30)
        height: 1
        color: root.ink
        opacity: 0.28
    }

    // ── Left Fictional NAVI BIOS / Protocol-7 Telemetry Panel ────────────────
    Column {
        visible: root.isWide
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: root.s(40)
        spacing: root.s(5)
        opacity: 0.72

        Text { text: "[ SYSTEM // NAVI-07X ]"; color: root.ink; font.family: root.fSilk; font.pixelSize: root.s(9); font.letterSpacing: 1.0 }
        Text { text: "ROM  : COPLAND_OS 1.3.098"; color: "#c4e0d8"; font.family: root.fMono; font.pixelSize: root.s(10) }
        Text { text: "NET  : PROTOCOL-7 [SYNC]"; color: root.green; font.family: root.fMono; font.pixelSize: root.s(10) }
        Text { text: "NODE : WIRED://JP-" + root.layerNum + "-042"; color: "#c4e0d8"; font.family: root.fMono; font.pixelSize: root.s(10) }
        Text { text: "MEM  : 640K OK / 128MB EXT"; color: "#c4e0d8"; font.family: root.fMono; font.pixelSize: root.s(10) }
        Text { text: "CRT  : 15.7kHz NTSC-J"; color: "#c4e0d8"; font.family: root.fMono; font.pixelSize: root.s(10) }
        Item { width: 1; height: root.s(6) }
        Text { text: "CARRIER WAVE:"; color: root.accent; font.family: root.fSilk; font.pixelSize: root.s(8) }
        Text { text: root.waveFrames[root.waveFrame]; color: root.ink; font.family: root.fMono; font.pixelSize: root.s(11) }
        Text {
            text: (root.ledOn ? "■ RX " : "□ RX ") + root.rxHex[root.waveFrame]
            color: root.yellow
            font.family: root.fMono
            font.pixelSize: root.s(9)
        }
    }

    // ── Right Fictional Wired Packet Log ─────────────────────────────────────
    Column {
        visible: root.isWide
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.rightMargin: root.s(40)
        spacing: root.s(5)
        opacity: 0.68

        Text { anchors.right: parent.right; text: "[ WIRED // TELEMETRY ]"; color: root.accent; font.family: root.fSilk; font.pixelSize: root.s(9); font.letterSpacing: 1.0 }
        Text { anchors.right: parent.right; text: "[OK] KNIGHTS.KEY RING"; color: root.green; font.family: root.fMono; font.pixelSize: root.s(10) }
        Text { anchors.right: parent.right; text: "[OK] CYBERIA.GATE 200"; color: "#c4e0d8"; font.family: root.fMono; font.pixelSize: root.s(10) }
        Text { anchors.right: parent.right; text: "[OK] EGO_BUFFER CLEAR"; color: "#c4e0d8"; font.family: root.fMono; font.pixelSize: root.s(10) }
        Text { anchors.right: parent.right; text: "[OK] LAYER:" + root.layerNum + " MOUNTED"; color: root.ink; font.family: root.fMono; font.pixelSize: root.s(10) }
        Text {
            anchors.right: parent.right
            text: root.authFailed ? "[!!] AUTH REJECTED" : (root.authBusy ? "[..] HANDSHAKE..." : "[..] IDENTITY REQ")
            color: root.authFailed ? root.accent : (root.authBusy ? root.yellow : root.ink)
            font.family: root.fMono
            font.pixelSize: root.s(10)
        }
        Item { width: 1; height: root.s(6) }
        Text { anchors.right: parent.right; text: "LAYER QUOTE:"; color: root.yellow; font.family: root.fSilk; font.pixelSize: root.s(8) }
        Text { anchors.right: parent.right; text: root.layerQuote2; color: "#c4e0d8"; font.family: root.fMono; font.pixelSize: root.s(9) }
    }

    // ── Main Fictional NAVI Authentication Terminal ──────────────────────────
    Rectangle {
        id: loginBox
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: root.glitchX
        anchors.verticalCenterOffset: root.s(-6)
        width: Math.min(root.width - root.s(64), root.s(540))
        height: boxCol.implicitHeight + 2
        radius: 0
        color: Qt.rgba(0.02, 0.035, 0.035, 0.90)
        border.width: 1
        border.color: root.frameColor

        // Left phosphor accent bar
        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 3
            color: root.frameColor
        }

        // Outer corner ticks
        Rectangle { anchors.top: parent.top; anchors.right: parent.right; width: root.s(12); height: 2; color: root.accent }
        Rectangle { anchors.top: parent.top; anchors.right: parent.right; width: 2; height: root.s(12); color: root.accent }
        Rectangle { anchors.bottom: parent.bottom; anchors.right: parent.right; width: root.s(12); height: 2; color: root.ink }
        Rectangle { anchors.bottom: parent.bottom; anchors.right: parent.right; width: 2; height: root.s(12); color: root.ink }

        ColumnLayout {
            id: boxCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.leftMargin: 3
            spacing: 0

            // Titlebar strip
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: root.s(30)
                color: Qt.rgba(1, 1, 1, 0.06)

                Rectangle {
                    anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
                    height: 1
                    color: root.frameColor
                    opacity: 0.45
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: root.s(12)
                    anchors.rightMargin: root.s(12)
                    spacing: root.s(8)

                    Rectangle { width: root.s(8); height: root.s(8); color: root.frameColor }
                    Text {
                        text: "NAVI://AUTHENTICATION  //  NODE_" + root.layerNum
                        color: root.frameColor
                        font.family: root.fSilk
                        font.pixelSize: root.s(10)
                        font.letterSpacing: 0.8
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: "SEC_LVL:" + root.layerNum
                        color: root.yellow
                        font.family: root.fSilk
                        font.pixelSize: root.s(9)
                    }
                }
            }

            // Form body
            ColumnLayout {
                Layout.fillWidth: true
                Layout.margins: root.s(24)
                spacing: root.s(12)

                // Chromatic anime heading
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: root.s(2)

                    Item {
                        Layout.fillWidth: true
                        implicitHeight: titleMain.implicitHeight

                        Text {
                            x: -2; y: 1
                            text: "WHO IS THE USER?"
                            color: root.accent
                            opacity: 0.36
                            font.family: root.fPixel
                            font.bold: true
                            font.pixelSize: root.s(34)
                            font.letterSpacing: 1.2
                        }
                        Text {
                            x: 2; y: -1
                            text: "WHO IS THE USER?"
                            color: root.ink
                            opacity: 0.32
                            font.family: root.fPixel
                            font.bold: true
                            font.pixelSize: root.s(34)
                            font.letterSpacing: 1.2
                        }
                        Text {
                            id: titleMain
                            text: "WHO IS THE USER?"
                            color: "#eef8f6"
                            font.family: root.fPixel
                            font.bold: true
                            font.pixelSize: root.s(34)
                            font.letterSpacing: 1.2
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: root.s(6)
                        Text {
                            text: "ようこそ、ワイヤードへ  //  " + root.layerQuote
                            color: root.ink
                            opacity: 0.82
                            font.family: root.fMono
                            font.pixelSize: root.s(11)
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Rectangle {
                            Layout.preferredWidth: root.s(7)
                            Layout.preferredHeight: root.s(13)
                            color: root.ink
                            opacity: root.cursorOn ? 0.9 : 0.0
                        }
                    }
                }

                // Hairline divider
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: root.ink
                    opacity: 0.28
                }

                // Boot verification hint
                Column {
                    Layout.fillWidth: true
                    spacing: 2
                    Text { text: "[OK] LAYER:" + root.layerNum + " (" + root.layerTitle + ") LINK ACTIVE"; color: root.green; font.family: root.fMono; font.pixelSize: root.s(9); opacity: 0.82 }
                    Text { text: "[..] ENTER USER IDENTITY FOR PROTOCOL-7 ACCESS"; color: "#a8ccc0"; font.family: root.fMono; font.pixelSize: root.s(9); opacity: 0.72 }
                }

                // USER ID
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: root.s(4)
                    Text {
                        text: "USER ID:"
                        color: root.ink
                        font.family: root.fSilk
                        font.pixelSize: root.s(9)
                        font.letterSpacing: 1.0
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: root.s(38)
                        color: Qt.rgba(0, 0, 0, 0.72)
                        border.width: username.activeFocus ? 2 : 1
                        border.color: username.activeFocus ? root.ink : Qt.rgba(1, 1, 1, 0.25)

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: root.s(12)
                            text: ">"
                            color: root.ink
                            font.family: root.fMono
                            font.pixelSize: root.s(15)
                        }
                        TextInput {
                            id: username
                            anchors.fill: parent
                            anchors.leftMargin: root.s(28)
                            anchors.rightMargin: root.s(12)
                            verticalAlignment: TextInput.AlignVCenter
                            color: "#eef8f6"
                            selectionColor: root.accent
                            selectedTextColor: root.bgHex
                            font.family: root.fMono
                            font.pixelSize: root.s(15)
                            text: (typeof userModel !== "undefined" && userModel && userModel.lastUser) ? userModel.lastUser : ""
                            KeyNavigation.backtab: powerBtn
                            KeyNavigation.tab: password
                            Keys.onReturnPressed: root.submitLogin()
                            Keys.onEnterPressed: root.submitLogin()
                        }
                    }
                }

                // PASSCODE
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: root.s(4)
                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "PASSCODE:"
                            color: root.frameColor
                            font.family: root.fSilk
                            font.pixelSize: root.s(9)
                            font.letterSpacing: 1.0
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            visible: root.capsOn
                            text: "[! CAPS LOCK ENGAGED ]"
                            color: root.yellow
                            font.family: root.fSilk
                            font.pixelSize: root.s(9)
                        }
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: root.s(40)
                        color: Qt.rgba(0, 0, 0, 0.78)
                        border.width: password.activeFocus ? 2 : 1
                        border.color: root.frameColor

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: root.s(12)
                            text: ">"
                            color: root.frameColor
                            font.family: root.fMono
                            font.pixelSize: root.s(15)
                        }
                        TextInput {
                            id: password
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.right: showBtn.left
                            anchors.leftMargin: root.s(28)
                            anchors.rightMargin: root.s(8)
                            echoMode: root.revealPassword ? TextInput.Normal : TextInput.Password
                            passwordCharacter: "▪"
                            passwordMaskDelay: 0
                            color: "#eef8f6"
                            selectionColor: root.accent
                            selectedTextColor: root.bgHex
                            font.family: root.fMono
                            font.pixelSize: root.s(15)
                            clip: true
                            KeyNavigation.backtab: username
                            KeyNavigation.tab: session
                            Keys.onReturnPressed: root.submitLogin()
                            Keys.onEnterPressed: root.submitLogin()
                            onTextChanged: {
                                if (text.length > 0 && root.authFailed) {
                                    root.authFailed = false;
                                    root.statusMsg = "> PRESENT DAY, PRESENT TIME. // ENTER CREDENTIALS";
                                }
                            }
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: password.left
                            text: "ENTER PASSWORD"
                            color: root.ink
                            opacity: password.text.length === 0 ? 0.30 : 0.0
                            font.family: root.fMono
                            font.pixelSize: root.s(13)
                            font.letterSpacing: 0.9
                        }
                        Rectangle {
                            id: showBtn
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.rightMargin: root.s(6)
                            width: showTxt.implicitWidth + root.s(10)
                            height: root.s(24)
                            color: showMa.containsMouse ? Qt.rgba(1, 1, 1, 0.14) : "transparent"
                            border.width: 1
                            border.color: Qt.rgba(1, 1, 1, 0.28)
                            Text {
                                id: showTxt
                                anchors.centerIn: parent
                                text: root.revealPassword ? "HIDE" : "SHOW"
                                color: root.ink
                                font.family: root.fSilk
                                font.pixelSize: root.s(8)
                            }
                            MouseArea {
                                id: showMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.revealPassword = !root.revealPassword;
                                    password.forceActiveFocus();
                                }
                            }
                        }
                    }
                }

                // SESSION + CONNECT button row
                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: root.s(6)
                    spacing: root.s(10)

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: root.s(3)
                        Text {
                            text: "SESSION:"
                            color: "#a8ccc0"
                            font.family: root.fSilk
                            font.pixelSize: root.s(8)
                            font.letterSpacing: 0.8
                        }
                        ComboBox {
                            id: session
                            Layout.fillWidth: true
                            Layout.preferredHeight: root.s(34)
                            model: sessionModel
                            index: (typeof sessionModel !== "undefined" && sessionModel && sessionModel.lastIndex >= 0) ? sessionModel.lastIndex : 0
                            color: Qt.rgba(0, 0, 0, 0.78)
                            borderColor: root.ink
                            focusColor: root.accent
                            hoverColor: root.accent
                            textColor: "#eef8f6"
                            font.family: root.fMono
                            font.pixelSize: root.s(12)
                            KeyNavigation.backtab: password
                            KeyNavigation.tab: rebootBtn
                        }
                    }

                    ColumnLayout {
                        spacing: root.s(3)
                        Text {
                            text: "EXECUTE:"
                            color: "transparent"
                            font.family: root.fSilk
                            font.pixelSize: root.s(8)
                        }
                        Rectangle {
                            Layout.preferredWidth: root.s(154)
                            Layout.preferredHeight: root.s(34)
                            color: loginMa.containsMouse ? Qt.lighter(root.frameColor, 1.15) : root.frameColor
                            opacity: root.authBusy ? 0.55 : 1.0
                            Text {
                                anchors.centerIn: parent
                                text: root.authBusy ? "LINKING..." : "CONNECT  ↵"
                                color: root.bgHex
                                font.family: root.fPixel
                                font.bold: true
                                font.pixelSize: root.s(16)
                                font.letterSpacing: 1.0
                            }
                            MouseArea {
                                id: loginMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.submitLogin()
                            }
                        }
                    }
                }

                // Live terminal feedback footer
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: root.s(28)
                    Layout.topMargin: root.s(4)
                    color: Qt.rgba(0, 0, 0, 0.58)
                    border.width: 1
                    border.color: root.frameColor

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: root.s(10)
                        anchors.rightMargin: root.s(10)
                        text: root.statusMsg
                        color: root.frameColor
                        font.family: root.fMono
                        font.pixelSize: root.s(10)
                        elide: Text.ElideRight
                    }
                }
            }
        }
    }

    // ── Bottom Status Bar + Safe Two-Step Power Controls ─────────────────────
    Rectangle {
        anchors.bottom: bottomBar.top
        anchors.bottomMargin: root.s(6)
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: root.s(30)
        anchors.rightMargin: root.s(30)
        height: 1
        color: root.ink
        opacity: 0.24
    }

    Item {
        id: bottomBar
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottomMargin: root.s(20)
        anchors.leftMargin: root.s(30)
        anchors.rightMargin: root.s(30)
        height: root.s(26)

        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: "close the world . open the nExt"
            color: root.yellow
            font.family: root.fPixel
            font.bold: true
            font.pixelSize: root.s(14)
            opacity: 0.88
        }

        Text {
            anchors.centerIn: parent
            visible: root.width >= 1150
            text: "©1998 TACHIBANA GENERAL LABORATORIES  //  ALL NODES MONITORED"
            color: root.ink
            opacity: 0.52
            font.family: root.fMono
            font.pixelSize: root.s(9)
            font.letterSpacing: 0.8
        }

        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: root.s(8)

            Rectangle {
                id: suspendBtn
                visible: (typeof sddm !== "undefined" && sddm.canSuspend)
                width: susTxt.implicitWidth + root.s(14)
                height: root.s(24)
                color: root.armedPower === "suspend" ? Qt.rgba(0.83, 0.78, 0.62, 0.25) : (susMa.containsMouse ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.68))
                border.width: 1
                border.color: root.armedPower === "suspend" ? root.yellow : root.ink
                Text {
                    id: susTxt
                    anchors.centerIn: parent
                    text: root.armedPower === "suspend" ? "CONFIRM?" : "SLEEP"
                    color: root.yellow
                    font.family: root.fSilk
                    font.pixelSize: root.s(9)
                }
                MouseArea {
                    id: susMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.pressPower("suspend")
                }
            }

            Rectangle {
                id: rebootBtn
                visible: (typeof sddm === "undefined" || sddm.canReboot)
                width: rebTxt.implicitWidth + root.s(14)
                height: root.s(24)
                color: root.armedPower === "reboot" ? Qt.rgba(0.55, 0.78, 0.84, 0.24) : (rebMa.containsMouse ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.68))
                border.width: 1
                border.color: root.ink
                KeyNavigation.backtab: session
                KeyNavigation.tab: powerBtn
                Text {
                    id: rebTxt
                    anchors.centerIn: parent
                    text: root.armedPower === "reboot" ? "CONFIRM?" : "REBOOT"
                    color: root.ink
                    font.family: root.fSilk
                    font.pixelSize: root.s(9)
                }
                MouseArea {
                    id: rebMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.pressPower("reboot")
                }
            }

            Rectangle {
                id: powerBtn
                visible: (typeof sddm === "undefined" || sddm.canPowerOff)
                width: pwrTxt.implicitWidth + root.s(14)
                height: root.s(24)
                color: root.armedPower === "poweroff" ? Qt.rgba(0.78, 0.54, 0.59, 0.28) : (pwrMa.containsMouse ? Qt.rgba(0.78, 0.54, 0.59, 0.16) : Qt.rgba(0, 0, 0, 0.68))
                border.width: 1
                border.color: root.accent
                KeyNavigation.backtab: rebootBtn
                KeyNavigation.tab: username
                Text {
                    id: pwrTxt
                    anchors.centerIn: parent
                    text: root.armedPower === "poweroff" ? "CONFIRM?" : "POWER"
                    color: root.accent
                    font.family: root.fSilk
                    font.pixelSize: root.s(9)
                }
                MouseArea {
                    id: pwrMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.pressPower("poweroff")
                }
            }
        }
    }

    Component.onCompleted: {
        if (username.text === "") username.forceActiveFocus();
        else password.forceActiveFocus();
    }
}
