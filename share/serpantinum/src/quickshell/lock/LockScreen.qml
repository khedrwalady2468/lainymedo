import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import "../"

// Serial Experiments Lain — Copland OS / NAVI Lockscreen.
// Features CRT scanlines, oscilloscope brackets, active Layer (01-13) theme,
// live telemetry header (KB US/AR + CapsLock + battery), standby CRT clock,
// authentic anime terminal login card, glitch shake, and CRT tube-collapse unlock.
FocusScope {
    id: lockScreenRoot
    required property var surface
    required property var root
    required property var rootLock
    required property var pam
    required property var lockUI
    required property var suspendProcess
    required property var reloadProcess
    required property var poweroffProcess

    property alias passwordInput: dashboard.passwordInput
    property alias idleTimer: idleTimer
    property alias introStartDelayTimer: introStartDelayTimer
    property alias introSequence: introSequence

    anchors.fill: parent
    focus: true

    function s(val) {
        return Scaler.s(val);
    }

    // Live Lain palette & episode metadata (tracks layer switches immediately)
    readonly property color inkColor: ThemeBackend.lainBlue
    readonly property color accentColor: ThemeBackend.lainPink
    readonly property color beigeColor: ThemeBackend.lainYellow
    readonly property color greenColor: ThemeBackend.lainGreen
    readonly property color bgColor: ThemeBackend.lainCrust
    readonly property string layerNumStr: ("0" + ThemeBackend.lainNum).slice(-2)
    readonly property string layerTitle: ThemeBackend.lainTitle
    readonly property string layerTag: "LAYER:" + layerNumStr + "  //  " + layerTitle
    readonly property string layerQuote: ThemeBackend.lainQuote
    readonly property string layerQuote2: ThemeBackend.lainQuote2

    property string safeScreenName: (surface.screen && surface.screen.name) ? surface.screen.name : (surface.output && surface.output.name ? surface.output.name : "")
    property string wallpaperSource: {
        let cacheDir = Caching.getCacheDir("wallpaper");
        if (safeScreenName !== "" && safeScreenName !== "default") {
            return "file://" + cacheDir + "/current_wallpaper_" + safeScreenName + ".png";
        }
        return "file://" + cacheDir + "/current_wallpaper.png";
    }

    property string currentUser: SystemInfo.username !== "" ? SystemInfo.username : "lain"
    property string faceIconPath: SystemInfo.avatarPath !== "" ? (SystemInfo.avatarPath.startsWith("file://") ? SystemInfo.avatarPath : "file://" + SystemInfo.avatarPath) : ""

    property bool inputActive: false
    property bool isUnlocking: root.isUnlocking
    property bool isPlayingIntro: false
    property bool glitchActive: false
    property bool ledOn: true
    property real crtGlitchX: 0

    // CRT tube collapse animation values
    property real crtScaleX: 1.0
    property real crtScaleY: 1.0
    property real crtOpacity: 1.0
    property real crtFlashOpacity: 0.0

    SequentialAnimation {
        id: crtGlitchShake
        NumberAnimation { target: lockScreenRoot; property: "crtGlitchX"; to: -14; duration: 35 }
        NumberAnimation { target: lockScreenRoot; property: "crtGlitchX"; to: 11; duration: 35 }
        NumberAnimation { target: lockScreenRoot; property: "crtGlitchX"; to: -8; duration: 35 }
        NumberAnimation { target: lockScreenRoot; property: "crtGlitchX"; to: 6; duration: 35 }
        NumberAnimation { target: lockScreenRoot; property: "crtGlitchX"; to: -3; duration: 35 }
        NumberAnimation { target: lockScreenRoot; property: "crtGlitchX"; to: 0; duration: 35 }
    }

    function triggerGlitch() {
        glitchActive = true;
        crtGlitchShake.restart();
        glitchTimer.restart();
    }

    Timer {
        id: glitchTimer
        interval: 220
        repeat: false
        onTriggered: lockScreenRoot.glitchActive = false
    }

    Timer {
        interval: 750
        running: rootLock.locked && !lockScreenRoot.isUnlocking
        repeat: true
        onTriggered: lockScreenRoot.ledOn = !lockScreenRoot.ledOn
    }

    Timer {
        id: introStartDelayTimer
        interval: 10
        repeat: false
    }

    SequentialAnimation {
        id: introSequence
        running: false
    }

    onIsUnlockingChanged: {
        if (isUnlocking) {
            unlockSequence.restart();
        } else {
            crtScaleX = 1.0;
            crtScaleY = 1.0;
            crtOpacity = 1.0;
            crtFlashOpacity = 0.0;
        }
    }

    // Authentic CRT power-off tube collapse (~220ms)
    SequentialAnimation {
        id: unlockSequence
        running: false

        PauseAnimation { duration: 40 }
        ParallelAnimation {
            NumberAnimation { target: lockScreenRoot; property: "crtScaleY"; to: 0.008; duration: 110; easing.type: Easing.InCubic }
            NumberAnimation { target: lockScreenRoot; property: "crtFlashOpacity"; to: 0.48; duration: 170; easing.type: Easing.OutQuad }
        }
        ParallelAnimation {
            NumberAnimation { target: lockScreenRoot; property: "crtScaleX"; to: 0.0; duration: 95; easing.type: Easing.InQuad }
            NumberAnimation { target: lockScreenRoot; property: "crtOpacity"; to: 0.0; duration: 95; easing.type: Easing.InQuad }
        }
        ScriptAction {
            script: root.completeUnlock()
        }
    }

    function restoreFocus() {
        if (!rootLock.locked || lockScreenRoot.isUnlocking) return;
        if (lockScreenRoot.inputActive) {
            lockScreenRoot.focus = true;
            passwordInput.focus = true;
            passwordInput.forceInputFocus();
        } else {
            lockScreenRoot.focus = true;
            lockScreenRoot.forceActiveFocus();
        }
    }

    onInputActiveChanged: {
        if (!lockScreenRoot.isUnlocking) {
            Qt.callLater(lockScreenRoot.restoreFocus);
        }
    }

    onActiveFocusChanged: {
        if (!activeFocus && rootLock.locked && !isUnlocking) {
            Qt.callLater(lockScreenRoot.restoreFocus);
        }
    }

    // Forward ONLY the first keystroke that wakes the auth terminal;
    // once inputActive is true, passwordInput owns all keystrokes natively!
    Keys.onPressed: (event) => {
        if (lockScreenRoot.isUnlocking || lockScreenRoot.inputActive) return;
        if (event.key === Qt.Key_Escape) return;
        lockScreenRoot.inputActive = true;
        if (event.text.length > 0 &&
            event.key !== Qt.Key_Return &&
            event.key !== Qt.Key_Enter &&
            event.key !== Qt.Key_Tab &&
            event.key !== Qt.Key_Backtab &&
            event.key !== Qt.Key_Backspace &&
            !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))) {
            let ch = event.text;
            Qt.callLater(function() { passwordInput.insertText(ch); });
        }
        event.accepted = true;
    }

    Timer {
        id: idleTimer
        interval: 25000
        running: lockScreenRoot.inputActive && passwordInput.text.length === 0
        repeat: false
        onTriggered: {
            lockScreenRoot.inputActive = false;
            lockScreenRoot.restoreFocus();
        }
    }

    Component.onCompleted: lockScreenRoot.restoreFocus()

    Connections {
        target: rootLock
        function onLockedChanged() {
            if (rootLock.locked) lockScreenRoot.restoreFocus();
        }
    }

    Connections {
        target: surface
        function onVisibleChanged() {
            if (surface.visible && rootLock.locked && !lockScreenRoot.isUnlocking) {
                lockScreenRoot.restoreFocus();
            }
        }
    }

    // Outer solid black behind collapsing CRT tube
    Rectangle {
        anchors.fill: parent
        color: "#000000"
        z: -2
    }

    // CRT glass container that collapses cleanly on unlock
    Item {
        id: crtStage
        anchors.fill: parent
        opacity: lockScreenRoot.crtOpacity
        transform: [
            Translate { x: lockScreenRoot.crtGlitchX },
            Scale {
                origin.x: crtStage.width / 2
                origin.y: crtStage.height / 2
                xScale: lockScreenRoot.crtScaleX
                yScale: lockScreenRoot.crtScaleY
            }
        ]

        LockBackdrop {
            id: backdrop
            screenRoot: lockScreenRoot
        }

        // Click anywhere on standby backdrop to wake the auth terminal
        MouseArea {
            anchors.fill: parent
            z: 5
            enabled: !lockScreenRoot.isUnlocking
            onClicked: {
                if (!lockScreenRoot.inputActive) {
                    lockScreenRoot.inputActive = true;
                }
                lockScreenRoot.restoreFocus();
            }
        }

        // ── Top NAVI Telemetry Header ────────────────────────────────────────
        Item {
            id: topBar
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.topMargin: lockScreenRoot.s(22)
            anchors.leftMargin: lockScreenRoot.s(28)
            anchors.rightMargin: lockScreenRoot.s(28)
            height: lockScreenRoot.s(28)
            z: 35

            // Left: NAVI status + active layer
            Row {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: lockScreenRoot.s(8)

                Rectangle {
                    width: lockScreenRoot.s(7)
                    height: lockScreenRoot.s(7)
                    anchors.verticalCenter: parent.verticalCenter
                    color: lockScreenRoot.greenColor
                    opacity: lockScreenRoot.ledOn ? 1.0 : 0.25
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "NAVI OS // COPLAND v1.3.0"
                    color: lockScreenRoot.inkColor
                    font.family: ThemeBackend.fontLabel
                    font.pixelSize: lockScreenRoot.s(10)
                    font.letterSpacing: 1.0
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "|"
                    color: lockScreenRoot.inkColor
                    opacity: 0.35
                    font.family: ThemeBackend.fontFamily
                    font.pixelSize: lockScreenRoot.s(11)
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "L//" + lockScreenRoot.layerNumStr + " " + lockScreenRoot.layerTitle
                    color: lockScreenRoot.accentColor
                    font.family: ThemeBackend.fontLabel
                    font.pixelSize: lockScreenRoot.s(10)
                    font.letterSpacing: 0.8
                }
            }

            // Center: Japanese Wired emblem (hidden on very narrow widths)
            Text {
                anchors.centerIn: parent
                visible: topBar.width > lockScreenRoot.s(980)
                text: "ワイヤード  //  WIRED"
                color: lockScreenRoot.beigeColor
                opacity: 0.72
                font.family: ThemeBackend.fontFamily
                font.pixelSize: lockScreenRoot.s(10)
                font.letterSpacing: 1.6
            }

            // Right: CapsLock + clickable KB layout + Battery
            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: lockScreenRoot.s(8)

                // Live CapsLock warning badge
                Rectangle {
                    visible: lockScreenRoot.root.capsLockOn
                    anchors.verticalCenter: parent.verticalCenter
                    width: capsTxt.implicitWidth + lockScreenRoot.s(12)
                    height: lockScreenRoot.s(22)
                    color: Qt.rgba(lockScreenRoot.beigeColor.r, lockScreenRoot.beigeColor.g, lockScreenRoot.beigeColor.b, 0.22)
                    border.width: 1
                    border.color: lockScreenRoot.beigeColor

                    Text {
                        id: capsTxt
                        anchors.centerIn: parent
                        text: "! CAPS"
                        color: lockScreenRoot.beigeColor
                        font.family: ThemeBackend.fontLabel
                        font.pixelSize: lockScreenRoot.s(9)
                    }
                }

                // Clickable KB layout switcher (us,ara)
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: kbTopTxt.implicitWidth + lockScreenRoot.s(14)
                    height: lockScreenRoot.s(22)
                    color: kbTopMa.containsMouse
                        ? Qt.rgba(lockScreenRoot.inkColor.r, lockScreenRoot.inkColor.g, lockScreenRoot.inkColor.b, 0.24)
                        : Qt.rgba(lockScreenRoot.bgColor.r, lockScreenRoot.bgColor.g, lockScreenRoot.bgColor.b, 0.72)
                    border.width: 1
                    border.color: Qt.rgba(lockScreenRoot.inkColor.r, lockScreenRoot.inkColor.g, lockScreenRoot.inkColor.b, 0.65)

                    Text {
                        id: kbTopTxt
                        anchors.centerIn: parent
                        text: "KB:" + (lockScreenRoot.root.kbLayout === "AR" ? "ARA" : lockScreenRoot.root.kbLayout)
                        color: lockScreenRoot.inkColor
                        font.family: ThemeBackend.fontLabel
                        font.pixelSize: lockScreenRoot.s(9)
                    }
                    MouseArea {
                        id: kbTopMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            lockScreenRoot.root.switchKbLayout();
                            lockScreenRoot.restoreFocus();
                        }
                    }
                }

                // Battery indicator (laptop only)
                Rectangle {
                    visible: !lockScreenRoot.root.isDesktop
                    anchors.verticalCenter: parent.verticalCenter
                    width: batTopTxt.implicitWidth + lockScreenRoot.s(14)
                    height: lockScreenRoot.s(22)
                    color: Qt.rgba(lockScreenRoot.bgColor.r, lockScreenRoot.bgColor.g, lockScreenRoot.bgColor.b, 0.72)
                    border.width: 1
                    border.color: Qt.rgba(lockScreenRoot.greenColor.r, lockScreenRoot.greenColor.g, lockScreenRoot.greenColor.b, 0.55)

                    Text {
                        id: batTopTxt
                        anchors.centerIn: parent
                        text: (lockScreenRoot.root.isCharging ? "AC " : "BAT ") + lockScreenRoot.root.batPercent
                        color: lockScreenRoot.root.isCharging ? lockScreenRoot.greenColor : lockScreenRoot.inkColor
                        font.family: ThemeBackend.fontLabel
                        font.pixelSize: lockScreenRoot.s(9)
                    }
                }
            }
        }

        // Top hairline separator
        Rectangle {
            anchors.top: topBar.bottom
            anchors.topMargin: lockScreenRoot.s(6)
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: lockScreenRoot.s(28)
            anchors.rightMargin: lockScreenRoot.s(28)
            height: 1
            color: lockScreenRoot.inkColor
            opacity: 0.25
            z: 35
        }

        // ── Main Content (Standby Clock <-> Auth Terminal) ───────────────────
        LockClock {
            id: clockModule
            screenRoot: lockScreenRoot
            z: 20
        }

        LockDashboard {
            id: dashboard
            screenRoot: lockScreenRoot
            z: 25
        }

        LockPowerControls {
            screenRoot: lockScreenRoot
            z: 40
        }

        // ── Bottom Status Bar ────────────────────────────────────────────────
        Rectangle {
            anchors.bottom: bottomBar.top
            anchors.bottomMargin: lockScreenRoot.s(6)
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: lockScreenRoot.s(28)
            anchors.rightMargin: lockScreenRoot.s(28)
            height: 1
            color: lockScreenRoot.inkColor
            opacity: 0.22
            z: 35
        }

        Item {
            id: bottomBar
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottomMargin: lockScreenRoot.s(20)
            anchors.leftMargin: lockScreenRoot.s(28)
            anchors.rightMargin: lockScreenRoot.s(28)
            height: lockScreenRoot.s(22)
            z: 35

            Text {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: "close the world . open the nExt"
                color: lockScreenRoot.beigeColor
                font.family: ThemeBackend.fontDisplay
                font.weight: Font.Bold
                font.pixelSize: lockScreenRoot.s(14)
                opacity: 0.85
            }

            Text {
                anchors.centerIn: parent
                visible: bottomBar.width > lockScreenRoot.s(1020)
                text: lockScreenRoot.layerQuote2
                color: lockScreenRoot.inkColor
                opacity: 0.55
                font.family: ThemeBackend.fontLabel
                font.pixelSize: lockScreenRoot.s(9)
                font.letterSpacing: 1.0
            }

            Text {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: lockScreenRoot.inputActive ? "ESC: CLEAR  //  ENTER: AUTH" : "CLICK OR TYPE TO LOGIN"
                color: lockScreenRoot.inkColor
                opacity: 0.65
                font.family: ThemeBackend.fontLabel
                font.pixelSize: lockScreenRoot.s(9)
                font.letterSpacing: 0.8
            }
        }

        // Phosphor line flash during CRT tube collapse unlock
        Rectangle {
            anchors.fill: parent
            color: lockScreenRoot.inkColor
            opacity: lockScreenRoot.crtFlashOpacity
            visible: opacity > 0.01
            z: 99
        }
    }
}
