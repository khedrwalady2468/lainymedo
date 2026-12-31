import QtQuick
import QtQuick.Layouts
import "../"

// Serial Experiments Lain — Copland OS / NAVI Authentication Terminal.
// Square 0px geometry, crisp CRT phosphor borders, native TextInput (no
// double-insert bugs, full Ctrl+U / Ctrl+A / Backspace / Esc / Enter support),
// glitch shake on failed auth, and live KB layout + CapsLock indicators.
Item {
    id: dashboard
    required property var screenRoot
    property alias passwordInput: passwordInput

    anchors.fill: parent
    z: 25

    property bool revealPassword: false
    property real glitchX: 0

    // Authentic CRT horizontal jitter on failed auth
    SequentialAnimation {
        id: glitchShake
        NumberAnimation { target: dashboard; property: "glitchX"; to: -12; duration: 35 }
        NumberAnimation { target: dashboard; property: "glitchX"; to: 10; duration: 35 }
        NumberAnimation { target: dashboard; property: "glitchX"; to: -8; duration: 35 }
        NumberAnimation { target: dashboard; property: "glitchX"; to: 6; duration: 35 }
        NumberAnimation { target: dashboard; property: "glitchX"; to: -3; duration: 35 }
        NumberAnimation { target: dashboard; property: "glitchX"; to: 0; duration: 35 }
    }

    Connections {
        target: screenRoot.lockUI
        function onFailedChanged() {
            if (screenRoot.lockUI.failed) {
                glitchShake.restart();
                screenRoot.triggerGlitch();
                passwordInput.clear();
                screenRoot.restoreFocus();
            }
        }
    }

    readonly property color frameAccent: {
        if (screenRoot.isUnlocking) return screenRoot.greenColor;
        if (screenRoot.lockUI.failed) return screenRoot.accentColor;
        if (screenRoot.lockUI.authenticating) return screenRoot.beigeColor;
        return screenRoot.inkColor;
    }

    readonly property string stateCode: {
        if (screenRoot.isUnlocking) return "LINKED";
        if (screenRoot.lockUI.failed) return "DENIED";
        if (screenRoot.lockUI.authenticating) return "VERIFY";
        return "LOCKED";
    }

    readonly property string statusLine: {
        if (screenRoot.isUnlocking) return "> LINK ESTABLISHED // WELCOME TO THE WIRED";
        if (screenRoot.lockUI.authenticating) return "> VERIFYING CREDENTIALS WITH WIRED...";
        if (screenRoot.lockUI.failed) return "> ACCESS DENIED // ERR_401";
        return "> AWAITING PASSPHRASE...";
    }

    // Main terminal window
    Rectangle {
        id: terminalBox
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: dashboard.glitchX
        anchors.verticalCenterOffset: screenRoot.s(-8)
        width: Math.min(parent.width - screenRoot.s(56), screenRoot.s(640))
        height: contentCol.implicitHeight + screenRoot.s(2)
        radius: 0
        color: Qt.rgba(screenRoot.bgColor.r, screenRoot.bgColor.g, screenRoot.bgColor.b, 0.90)
        border.width: 1
        border.color: dashboard.frameAccent
        clip: true

        opacity: screenRoot.inputActive ? 1.0 : 0.0
        scale: screenRoot.inputActive ? 1.0 : 0.95
        visible: opacity > 0.01

        Behavior on opacity { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
        Behavior on border.color { ColorAnimation { duration: 120 } }

        // Subtle CRT drop backing (offset solid square — 1998 OS feel)
        // Left accent stripe
        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 3
            color: dashboard.frameAccent
            z: 5
        }

        // Tiny phosphor corner ticks
        Rectangle { anchors.top: parent.top; anchors.right: parent.right; width: screenRoot.s(12); height: 2; color: screenRoot.accentColor; z: 5 }
        Rectangle { anchors.top: parent.top; anchors.right: parent.right; width: 2; height: screenRoot.s(12); color: screenRoot.accentColor; z: 5 }
        Rectangle { anchors.bottom: parent.bottom; anchors.right: parent.right; width: screenRoot.s(12); height: 2; color: screenRoot.inkColor; z: 5 }
        Rectangle { anchors.bottom: parent.bottom; anchors.right: parent.right; width: 2; height: screenRoot.s(12); color: screenRoot.inkColor; z: 5 }

        ColumnLayout {
            id: contentCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.leftMargin: 3
            spacing: 0

            // ── Titlebar strip ───────────────────────────────────────────────
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: screenRoot.s(30)
                color: Qt.rgba(dashboard.frameAccent.r, dashboard.frameAccent.g, dashboard.frameAccent.b, 0.14)

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 1
                    color: Qt.rgba(dashboard.frameAccent.r, dashboard.frameAccent.g, dashboard.frameAccent.b, 0.45)
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: screenRoot.s(12)
                    anchors.rightMargin: screenRoot.s(12)
                    spacing: screenRoot.s(8)

                    Rectangle {
                        width: screenRoot.s(8)
                        height: screenRoot.s(8)
                        color: dashboard.frameAccent
                    }

                    Text {
                        text: "AUTH // NAVI-001"
                        color: dashboard.frameAccent
                        font.family: ThemeBackend.fontLabel
                        font.pixelSize: screenRoot.s(10)
                        font.letterSpacing: 1.0
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: "tty/wayland  //  L//" + screenRoot.layerNumStr
                        color: screenRoot.beigeColor
                        font.family: ThemeBackend.fontLabel
                        font.pixelSize: screenRoot.s(9)
                        font.letterSpacing: 0.8
                    }
                }
            }

            // ── Body ─────────────────────────────────────────────────────────
            ColumnLayout {
                Layout.fillWidth: true
                Layout.margins: screenRoot.s(22)
                spacing: screenRoot.s(16)

                // Anime heading with chromatic phosphor echo
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: screenRoot.s(2)

                    Item {
                        Layout.fillWidth: true
                        implicitHeight: headMain.implicitHeight

                        Text {
                            x: -2; y: 1
                            text: "WHO IS THE USER?"
                            color: screenRoot.accentColor
                            opacity: 0.35
                            font.family: ThemeBackend.fontDisplay
                            font.weight: Font.Bold
                            font.pixelSize: screenRoot.s(30)
                            font.letterSpacing: 1.4
                        }
                        Text {
                            x: 2; y: -1
                            text: "WHO IS THE USER?"
                            color: screenRoot.inkColor
                            opacity: 0.30
                            font.family: ThemeBackend.fontDisplay
                            font.weight: Font.Bold
                            font.pixelSize: screenRoot.s(30)
                            font.letterSpacing: 1.4
                        }
                        Text {
                            id: headMain
                            text: "WHO IS THE USER?"
                            color: "#eef8f6"
                            font.family: ThemeBackend.fontDisplay
                            font.weight: Font.Bold
                            font.pixelSize: screenRoot.s(30)
                            font.letterSpacing: 1.4
                        }
                    }

                    Text {
                        text: "ようこそ、ワイヤードへ  //  " + screenRoot.layerQuote
                        color: screenRoot.inkColor
                        opacity: 0.78
                        font.family: ThemeBackend.fontFamily
                        font.pixelSize: screenRoot.s(11)
                        font.letterSpacing: 0.7
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }

                // Hairline divider
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: Qt.rgba(screenRoot.inkColor.r, screenRoot.inkColor.g, screenRoot.inkColor.b, 0.25)
                }

                // Split: square avatar + auth form
                RowLayout {
                    Layout.fillWidth: true
                    spacing: screenRoot.s(20)

                    // Left: Square avatar frame with scanline overlay
                    ColumnLayout {
                        Layout.alignment: Qt.AlignTop
                        spacing: screenRoot.s(6)

                        Rectangle {
                            id: avatarBox
                            Layout.preferredWidth: screenRoot.s(116)
                            Layout.preferredHeight: screenRoot.s(116)
                            radius: 0
                            color: Qt.rgba(screenRoot.inkColor.r, screenRoot.inkColor.g, screenRoot.inkColor.b, 0.08)
                            border.width: 1
                            border.color: dashboard.frameAccent
                            clip: true

                            Image {
                                id: avatarImg
                                anchors.fill: parent
                                anchors.margins: 2
                                source: screenRoot.faceIconPath
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                cache: true
                                visible: screenRoot.faceIconPath !== "" && status === Image.Ready
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: !avatarImg.visible
                                text: "LAIN\n07"
                                horizontalAlignment: Text.AlignHCenter
                                color: screenRoot.inkColor
                                font.family: ThemeBackend.fontDisplay
                                font.weight: Font.Bold
                                font.pixelSize: screenRoot.s(22)
                            }

                            // Scanline overlay over avatar
                            Image {
                                anchors.fill: parent
                                source: "file://" + Caching.serpantinumDir + "/assets/lain/scanlines.png"
                                fillMode: Image.Tile
                                smooth: false
                                opacity: 0.45
                            }
                        }

                        // Status pill under avatar
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: screenRoot.s(22)
                            color: Qt.rgba(dashboard.frameAccent.r, dashboard.frameAccent.g, dashboard.frameAccent.b, 0.14)
                            border.width: 1
                            border.color: Qt.rgba(dashboard.frameAccent.r, dashboard.frameAccent.g, dashboard.frameAccent.b, 0.65)

                            Row {
                                anchors.centerIn: parent
                                spacing: screenRoot.s(6)
                                Rectangle {
                                    width: screenRoot.s(6)
                                    height: screenRoot.s(6)
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: dashboard.frameAccent
                                }
                                Text {
                                    text: dashboard.stateCode
                                    color: dashboard.frameAccent
                                    font.family: ThemeBackend.fontLabel
                                    font.pixelSize: screenRoot.s(9)
                                    font.letterSpacing: 1.0
                                }
                            }
                        }
                    }

                    // Right: Credentials form
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignTop
                        spacing: screenRoot.s(10)

                        // USER ID
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: screenRoot.s(4)

                            Text {
                                text: "USER ID:"
                                color: screenRoot.inkColor
                                font.family: ThemeBackend.fontLabel
                                font.pixelSize: screenRoot.s(9)
                                font.letterSpacing: 1.0
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: screenRoot.s(36)
                                radius: 0
                                color: Qt.rgba(0, 0, 0, 0.55)
                                border.width: 1
                                border.color: Qt.rgba(screenRoot.inkColor.r, screenRoot.inkColor.g, screenRoot.inkColor.b, 0.42)

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.leftMargin: screenRoot.s(12)
                                    anchors.rightMargin: screenRoot.s(12)
                                    text: "> " + screenRoot.currentUser
                                    color: "#eef8f6"
                                    font.family: ThemeBackend.fontFamily
                                    font.pixelSize: screenRoot.s(15)
                                    elide: Text.ElideRight
                                }
                            }
                        }

                        // PASSWORD
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: screenRoot.s(4)

                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    text: "PASSWORD:"
                                    color: dashboard.frameAccent
                                    font.family: ThemeBackend.fontLabel
                                    font.pixelSize: screenRoot.s(9)
                                    font.letterSpacing: 1.0
                                }
                                Item { Layout.fillWidth: true }
                                Text {
                                    visible: screenRoot.root.capsLockOn
                                    text: "[! CAPS LOCK ]"
                                    color: screenRoot.beigeColor
                                    font.family: ThemeBackend.fontLabel
                                    font.pixelSize: screenRoot.s(9)
                                    font.letterSpacing: 0.6
                                }
                            }

                            Rectangle {
                                id: pwBox
                                Layout.fillWidth: true
                                Layout.preferredHeight: screenRoot.s(38)
                                radius: 0
                                color: Qt.rgba(0, 0, 0, 0.72)
                                border.width: passwordInput.activeFocus ? 2 : 1
                                border.color: dashboard.frameAccent

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.left: parent.left
                                    anchors.leftMargin: screenRoot.s(12)
                                    text: ">"
                                    color: dashboard.frameAccent
                                    font.family: ThemeBackend.fontFamily
                                    font.pixelSize: screenRoot.s(15)
                                }

                                TextInput {
                                    id: passwordInput
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.left: parent.left
                                    anchors.right: revealBtn.left
                                    anchors.leftMargin: screenRoot.s(28)
                                    anchors.rightMargin: screenRoot.s(8)
                                    color: "#eef8f6"
                                    selectionColor: screenRoot.accentColor
                                    selectedTextColor: screenRoot.bgColor
                                    font.family: ThemeBackend.fontFamily
                                    font.pixelSize: screenRoot.s(15)
                                    echoMode: dashboard.revealPassword ? TextInput.Normal : TextInput.Password
                                    passwordCharacter: "▪"
                                    passwordMaskDelay: 0
                                    clip: true
                                    enabled: !screenRoot.isUnlocking && !screenRoot.lockUI.authenticating
                                    inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText

                                    function clear() {
                                        text = "";
                                    }
                                    function insertText(str) {
                                        if (!str || !enabled) return;
                                        insert(cursorPosition, str);
                                    }
                                    function forceInputFocus() {
                                        forceActiveFocus();
                                    }

                                    onTextEdited: {
                                        if (screenRoot.lockUI.authenticating || screenRoot.isUnlocking) return;
                                        screenRoot.idleTimer.restart();
                                        if (text.length > 0) {
                                            screenRoot.lockUI.failed = false;
                                        }
                                    }

                                    onAccepted: {
                                        if (text.length > 0 && screenRoot.pam.responseRequired && !screenRoot.lockUI.authenticating) {
                                            screenRoot.lockUI.authenticating = true;
                                            screenRoot.lockUI.failed = false;
                                            screenRoot.lockUI.statusText = "VERIFYING";
                                            screenRoot.pam.respond(text);
                                        }
                                    }

                                    Keys.onPressed: (event) => {
                                        if (event.key === Qt.Key_Escape) {
                                            if (text.length > 0) {
                                                clear();
                                            } else {
                                                screenRoot.inputActive = false;
                                            }
                                            event.accepted = true;
                                        } else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
                                            event.accepted = true;
                                        }
                                    }

                                    onActiveFocusChanged: {
                                        if (!activeFocus && screenRoot.rootLock.locked && !screenRoot.isUnlocking && screenRoot.inputActive) {
                                            Qt.callLater(screenRoot.restoreFocus);
                                        }
                                    }
                                }

                                // Placeholder
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.left: passwordInput.left
                                    text: "ENTER PASSPHRASE"
                                    color: screenRoot.inkColor
                                    opacity: passwordInput.text.length === 0 ? 0.34 : 0.0
                                    font.family: ThemeBackend.fontFamily
                                    font.pixelSize: screenRoot.s(13)
                                    font.letterSpacing: 1.0
                                }

                                // Reveal toggle [SHOW/HIDE]
                                Rectangle {
                                    id: revealBtn
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.rightMargin: screenRoot.s(6)
                                    width: revTxt.implicitWidth + screenRoot.s(10)
                                    height: screenRoot.s(24)
                                    color: revMa.containsMouse ? Qt.rgba(screenRoot.inkColor.r, screenRoot.inkColor.g, screenRoot.inkColor.b, 0.22) : "transparent"
                                    border.width: 1
                                    border.color: Qt.rgba(screenRoot.inkColor.r, screenRoot.inkColor.g, screenRoot.inkColor.b, 0.35)

                                    Text {
                                        id: revTxt
                                        anchors.centerIn: parent
                                        text: dashboard.revealPassword ? "HIDE" : "SHOW"
                                        color: screenRoot.inkColor
                                        font.family: ThemeBackend.fontLabel
                                        font.pixelSize: screenRoot.s(8)
                                    }

                                    MouseArea {
                                        id: revMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            dashboard.revealPassword = !dashboard.revealPassword;
                                            screenRoot.restoreFocus();
                                        }
                                    }
                                }

                                // Blinking raw block cursor at the end of the mask
                                TextMetrics {
                                    id: pwMaskMetrics
                                    font: passwordInput.font
                                    text: dashboard.revealPassword ? passwordInput.text : passwordInput.displayText
                                }

                                Timer {
                                    id: cursorBlink
                                    interval: 560
                                    repeat: true
                                    running: passwordInput.activeFocus && screenRoot.inputActive && !screenRoot.isUnlocking
                                    property bool lit: true
                                    onRunningChanged: lit = true
                                    onTriggered: lit = !lit
                                }

                                Rectangle {
                                    id: pwBlockCursor
                                    visible: passwordInput.activeFocus && screenRoot.inputActive && !screenRoot.isUnlocking && !screenRoot.lockUI.authenticating && cursorBlink.lit
                                    x: Math.min(pwBox.width - revealBtn.width - screenRoot.s(12), passwordInput.x + pwMaskMetrics.advanceWidth + screenRoot.s(2))
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: screenRoot.s(9)
                                    height: screenRoot.s(18)
                                    color: screenRoot.inkColor
                                    opacity: 0.9
                                }
                            }
                        }

                        // Action row: status + KB + SUBMIT
                        RowLayout {
                            Layout.fillWidth: true
                            Layout.topMargin: screenRoot.s(4)
                            spacing: screenRoot.s(8)

                            // Clickable keyboard layout toggle (important for us,ara!)
                            Rectangle {
                                Layout.preferredHeight: screenRoot.s(30)
                                implicitWidth: kbBtnTxt.implicitWidth + screenRoot.s(16)
                                color: kbBtnMa.containsMouse
                                    ? Qt.rgba(screenRoot.inkColor.r, screenRoot.inkColor.g, screenRoot.inkColor.b, 0.22)
                                    : Qt.rgba(screenRoot.inkColor.r, screenRoot.inkColor.g, screenRoot.inkColor.b, 0.08)
                                border.width: 1
                                border.color: screenRoot.inkColor

                                Text {
                                    id: kbBtnTxt
                                    anchors.centerIn: parent
                                    text: "KB: " + (screenRoot.root.kbLayout === "AR" ? "ARA" : screenRoot.root.kbLayout)
                                    color: screenRoot.inkColor
                                    font.family: ThemeBackend.fontLabel
                                    font.pixelSize: screenRoot.s(9)
                                }
                                MouseArea {
                                    id: kbBtnMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        screenRoot.root.switchKbLayout();
                                        screenRoot.restoreFocus();
                                    }
                                }
                            }

                            Item { Layout.fillWidth: true }

                            // Submit button
                            Rectangle {
                                Layout.preferredHeight: screenRoot.s(30)
                                implicitWidth: subTxt.implicitWidth + screenRoot.s(26)
                                color: subMa.containsMouse ? Qt.lighter(dashboard.frameAccent, 1.15) : dashboard.frameAccent
                                opacity: screenRoot.lockUI.authenticating ? 0.55 : 1.0

                                Text {
                                    id: subTxt
                                    anchors.centerIn: parent
                                    text: screenRoot.lockUI.authenticating ? "VERIFY..." : "LOGIN  ↵"
                                    color: "#050908"
                                    font.family: ThemeBackend.fontDisplay
                                    font.weight: Font.Bold
                                    font.pixelSize: screenRoot.s(15)
                                    font.letterSpacing: 1.0
                                }
                                MouseArea {
                                    id: subMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (passwordInput.text.length > 0 && screenRoot.pam.responseRequired && !screenRoot.lockUI.authenticating) {
                                            screenRoot.lockUI.authenticating = true;
                                            screenRoot.lockUI.failed = false;
                                            screenRoot.lockUI.statusText = "VERIFYING";
                                            screenRoot.pam.respond(passwordInput.text);
                                        }
                                        screenRoot.restoreFocus();
                                    }
                                }
                            }
                        }
                    }
                }

                // Fingerprint status (shown only when hardware is present)
                FingerprintIndicator {
                    Layout.alignment: Qt.AlignHCenter
                    visible: screenRoot.root.fingerprintAvailable
                    status: screenRoot.lockUI.fpState
                    label: screenRoot.lockUI.fpLabel
                    attempts: screenRoot.lockUI.fpFailures
                    maxAttempts: screenRoot.root.fingerprintMaxAttempts
                    glyphSize: screenRoot.s(32)
                    labelPixelSize: screenRoot.s(11)
                }

                // Terminal feedback footer line
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: screenRoot.s(28)
                    color: Qt.rgba(0, 0, 0, 0.52)
                    border.width: 1
                    border.color: Qt.rgba(dashboard.frameAccent.r, dashboard.frameAccent.g, dashboard.frameAccent.b, 0.35)

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: screenRoot.s(10)
                        anchors.rightMargin: screenRoot.s(10)
                        text: dashboard.statusLine
                        color: dashboard.frameAccent
                        font.family: ThemeBackend.fontFamily
                        font.pixelSize: screenRoot.s(11)
                        elide: Text.ElideRight
                    }
                }
            }
        }
    }
}
