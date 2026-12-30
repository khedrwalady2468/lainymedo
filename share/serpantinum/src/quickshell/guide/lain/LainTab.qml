import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import ".."
import "../../"

// LAIN OS // NAVI control panel: layer switcher, CRT / NAVI sound flags, diagnostics.
GuideTab {
    id: root

    property var layerList: [
        { id: "layer-01", num: 1, title: "WEIRD", quote: "I GOT AN E-MAIL", blue: "#8bc8d6", pink: "#c88a96", yellow: "#d8c89e", green: "#8fbfa8" },
        { id: "layer-02", num: 2, title: "GIRLS", quote: "WHO IS THE USER?", blue: "#9abed0", pink: "#c88a96", yellow: "#d7c4a0", green: "#96b8a8" },
        { id: "layer-03", num: 3, title: "PSYCHE", quote: "I'M NOT LAIN", blue: "#9abed0", pink: "#c89aaa", yellow: "#d2c498", green: "#8fbfae" },
        { id: "layer-04", num: 4, title: "RELIGION", quote: "GOD IS IN THE WIRED", blue: "#8bc8d6", pink: "#c88a96", yellow: "#dccca2", green: "#98b89e" },
        { id: "layer-05", num: 5, title: "DISTORTION", quote: "THIS ISN'T REAL", blue: "#8bc8d6", pink: "#c88a96", yellow: "#d0c49c", green: "#8cbca8" },
        { id: "layer-06", num: 6, title: "KIDS", quote: "I'LL ALWAYS BE HERE", blue: "#9abed0", pink: "#c8a4a0", yellow: "#d8cc9a", green: "#9ebe9a" },
        { id: "layer-07", num: 7, title: "SOCIETY", quote: "NO MATTER WHERE YOU GO, EVERYONE'S CONNECTED.", blue: "#8bc8d6", pink: "#c88a96", yellow: "#d4c89e", green: "#8ec0a4" },
        { id: "layer-08", num: 8, title: "RUMORS", quote: "RUMORS SPREAD IN THE WIRED", blue: "#8bc8d6", pink: "#c8a89a", yellow: "#dcd4a0", green: "#a8be96" },
        { id: "layer-09", num: 9, title: "PROTOCOL", quote: "PROTOCOL", blue: "#8cc4e0", pink: "#be96aa", yellow: "#d0c8a4", green: "#8ebca8" },
        { id: "layer-10", num: 10, title: "LOVE", quote: "I LOVE YOU, LAIN", blue: "#9abed0", pink: "#c88a96", yellow: "#d8c8a6", green: "#98b8a8" },
        { id: "layer-11", num: 11, title: "INFORNOGRAPHY", quote: "THE WIRED IS EVERYWHERE", blue: "#8ec0dc", pink: "#c098ac", yellow: "#d2c8a2", green: "#90bca8" },
        { id: "layer-12", num: 12, title: "LANDSCAPE", quote: "EVERYTHING IS CONNECTED", blue: "#8bc8d6", pink: "#c8a2a4", yellow: "#d4caa0", green: "#98bea0" },
        { id: "layer-13", num: 13, title: "EGO", quote: "I AM LAIN", blue: "#8bc8d6", pink: "#c49aa4", yellow: "#d2caa8", green: "#9cb8a8" }
    ]

    property string statusText: "NAVI // awaiting command..."
    property bool busy: false
    property bool crtOn: ThemeBackend.lainCrtEnabled
    property bool voiceOn: ThemeBackend.lainVoiceEnabled
    property var actionButtons: [
        { label: "RANDOM LAYER", accent: "#8bc8d6", cmd: "random" },
        { label: "NEXT LAYER", accent: "#98bea0", cmd: "next" },
        { label: "PREV LAYER", accent: "#d4caa0", cmd: "prev" },
        { label: "RELOAD SHELL", accent: "#c8a2a4", cmd: "reload" }
    ]

    function sp(val) {
        return (rootObj && typeof rootObj.s === "function") ? rootObj.s(val) : val;
    }

    function pad(n) { return ("0" + n).slice(-2); }

    Process {
        id: statusProc
        command: ["bash", "-c", Quickshell.env("HOME") + "/.local/bin/lain-theme status"]
        stdout: StdioCollector {
            onStreamFinished: {
                let t = this.text.trim();
                if (t !== "") root.statusText = t;
                root.busy = false;
            }
        }
        onExited: root.busy = false
    }

    function refreshStatus() {
        statusProc.running = false;
        statusProc.running = true;
    }

    function runAction(cmd) {
        if (root.busy) return;
        root.busy = true;
        let home = Quickshell.env("HOME");
        if (cmd === "reload") {
            root.statusText = "> RELOADING SERPANTINUM SHELL ...";
            Quickshell.execDetached(["bash", "-c", "serpantinum reload >/dev/null 2>&1"]);
            return;
        }
        if (cmd === "random") root.statusText = "> RANDOM LAYER REQUEST ...";
        else if (cmd === "next") root.statusText = "> NEXT LAYER ...";
        else if (cmd === "prev") root.statusText = "> PREVIOUS LAYER ...";
        Quickshell.execDetached(["bash", "-c", home + "/.local/bin/lain-theme " + cmd]);
    }

    function switchLayer(layerId) {
        if (root.busy) return;
        root.busy = true;
        root.statusText = "> CONNECTING TO " + layerId.toUpperCase() + " ...";
        let home = Quickshell.env("HOME");
        Quickshell.execDetached(["bash", "-c", home + "/.local/bin/lain-theme switch " + layerId]);
    }

    function toggleCrt() {
        let lt = Config.getSetting("lainTheme", {}) || {};
        lt.crt = !root.crtOn;
        Config.setSetting("lainTheme", lt);
        root.crtOn = lt.crt;
        ThemeBackend.lainCrtEnabled = lt.crt;
    }

    function toggleVoice() {
        let lt = Config.getSetting("lainTheme", {}) || {};
        lt.voice = !root.voiceOn;
        Config.setSetting("lainTheme", lt);
        root.voiceOn = lt.voice;
        ThemeBackend.lainVoiceEnabled = lt.voice;
    }

    onVisibleChanged: {
        if (visible) refreshStatus();
    }
    Component.onCompleted: {
        if (visible) refreshStatus();
    }
    Connections {
        target: ThemeBackend
        function onLainCrtEnabledChanged() { root.crtOn = ThemeBackend.lainCrtEnabled; }
        function onLainVoiceEnabledChanged() { root.voiceOn = ThemeBackend.lainVoiceEnabled; }
    }

    Flickable {
        anchors.fill: parent
        contentWidth: width
        contentHeight: mainCol.implicitHeight + root.sp(32)
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: mainCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.leftMargin: root.sp(20)
            anchors.rightMargin: root.sp(20)
            anchors.topMargin: root.sp(14)
            spacing: root.sp(12)

            // ── header ─────────────────────────────────────────────────────
            RowLayout {
                Layout.fillWidth: true
                spacing: root.sp(14)

                ColumnLayout {
                    spacing: -2
                    Text {
                        text: "LAIN OS"
                        color: ThemeBackend.lainBlue
                        font.family: ThemeBackend.fontDisplay
                        font.weight: Font.Bold
                        font.pixelSize: root.sp(34)
                        font.letterSpacing: 1.5
                    }
                    Text {
                        text: "NAVI // SYSTEM CONTROL  //  PRESENT DAY, PRESENT TIME"
                        color: ThemeBackend.lainPink
                        font.family: ThemeBackend.fontLabel
                        font.pixelSize: root.sp(9)
                        font.letterSpacing: 1.2
                    }
                }
                Item { Layout.fillWidth: true }
                ColumnLayout {
                    spacing: 0
                    Text {
                        Layout.alignment: Qt.AlignRight
                        text: "ACTIVE: " + ThemeBackend.lainLabel.toUpperCase()
                        color: ThemeBackend.lainYellow
                        font.family: ThemeBackend.fontFamily
                        font.pixelSize: root.sp(11)
                        font.bold: true
                    }
                    Text {
                        Layout.alignment: Qt.AlignRight
                        text: "L//" + root.pad(ThemeBackend.lainNum) + "  //  " + ThemeBackend.lainQuote
                        color: ThemeBackend.subtext0
                        font.family: ThemeBackend.fontFamily
                        font.pixelSize: root.sp(10)
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Qt.alpha(ThemeBackend.lainBlue, 0.6) }

            // ── quote banner ───────────────────────────────────────────────
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: bannerCol.implicitHeight + root.sp(20)
                color: Qt.alpha(ThemeBackend.surface0, 0.55)
                border.width: 1
                border.color: Qt.alpha(ThemeBackend.lainBlue, 0.45)

                ColumnLayout {
                    id: bannerCol
                    anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                    anchors.margins: root.sp(12)
                    spacing: root.sp(4)
                    Text {
                        text: "> " + ThemeBackend.lainQuote
                        color: ThemeBackend.lainBlue
                        font.family: ThemeBackend.fontDisplay
                        font.weight: Font.Bold
                        font.pixelSize: root.sp(20)
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                    Text {
                        text: ThemeBackend.lainQuote2 + "  //  " + ThemeBackend.lainTitle + "  //  LAYER:" + root.pad(ThemeBackend.lainNum)
                        color: ThemeBackend.lainYellow
                        font.family: ThemeBackend.fontFamily
                        font.pixelSize: root.sp(10)
                        font.letterSpacing: 1
                    }
                }
            }

            // ── toggle row ────────────────────────────────────────────────
            RowLayout {
                Layout.fillWidth: true
                spacing: root.sp(10)

                Text {
                    text: "CRT SCANLINE FILM"
                    color: ThemeBackend.text
                    font.family: ThemeBackend.fontFamily
                    font.pixelSize: root.sp(11)
                    font.bold: true
                }
                Rectangle {
                    width: root.sp(34); height: root.sp(18)
                    radius: 0
                    color: root.crtOn ? Qt.alpha(ThemeBackend.lainBlue, 0.28) : ThemeBackend.surface0
                    border.width: 1
                    border.color: root.crtOn ? ThemeBackend.lainBlue : ThemeBackend.surface2
                    Rectangle {
                        x: root.crtOn ? parent.width - width - 2 : 2
                        y: 2; width: root.sp(12); height: parent.height - 4
                        color: root.crtOn ? ThemeBackend.lainBlue : ThemeBackend.overlay0
                        Behavior on x { NumberAnimation { duration: 120 } }
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.toggleCrt() }
                }
                Text {
                    text: root.crtOn ? "ON" : "OFF"
                    color: root.crtOn ? ThemeBackend.lainGreen : ThemeBackend.subtext0
                    font.family: ThemeBackend.fontLabel
                    font.pixelSize: root.sp(8)
                }

                Item { width: root.sp(10) }

                Text {
                    text: "NAVI VOICE CUES"
                    color: ThemeBackend.text
                    font.family: ThemeBackend.fontFamily
                    font.pixelSize: root.sp(11)
                    font.bold: true
                }
                Rectangle {
                    width: root.sp(34); height: root.sp(18)
                    radius: 0
                    color: root.voiceOn ? Qt.alpha(ThemeBackend.lainPink, 0.28) : ThemeBackend.surface0
                    border.width: 1
                    border.color: root.voiceOn ? ThemeBackend.lainPink : ThemeBackend.surface2
                    Rectangle {
                        x: root.voiceOn ? parent.width - width - 2 : 2
                        y: 2; width: root.sp(12); height: parent.height - 4
                        color: root.voiceOn ? ThemeBackend.lainPink : ThemeBackend.overlay0
                        Behavior on x { NumberAnimation { duration: 120 } }
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.toggleVoice() }
                }
                Text {
                    text: root.voiceOn ? "ON" : "OFF"
                    color: root.voiceOn ? ThemeBackend.lainGreen : ThemeBackend.subtext0
                    font.family: ThemeBackend.fontLabel
                    font.pixelSize: root.sp(8)
                }
                Item { Layout.fillWidth: true }
            }

            // ── action buttons ────────────────────────────────────────────
            RowLayout {
                Layout.fillWidth: true
                spacing: root.sp(8)
                Repeater {
                    model: root.actionButtons
                    Rectangle {
                        required property var modelData
                        implicitWidth: actText.implicitWidth + root.sp(24)
                        implicitHeight: root.sp(32)
                        color: actMa.containsMouse ? Qt.alpha(modelData.accent, 0.24) : Qt.alpha(ThemeBackend.surface0, 0.7)
                        border.width: 1
                        border.color: Qt.alpha(modelData.accent, actMa.containsMouse ? 1.0 : 0.65)
                        opacity: root.busy ? 0.55 : 1.0
                        Text {
                            id: actText
                            anchors.centerIn: parent
                            text: "> " + modelData.label
                            color: modelData.accent
                            font.family: ThemeBackend.fontLabel
                            font.pixelSize: root.sp(8)
                            font.letterSpacing: 0.6
                        }
                        MouseArea {
                            id: actMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.runAction(modelData.cmd)
                        }
                    }
                }
                Item { Layout.fillWidth: true }
            }

            // ── layer grid ────────────────────────────────────────────────
            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "LAYER SELECT // 13 EPISODES // WIRED CONNECTION"
                    color: ThemeBackend.lainBlue
                    font.family: ThemeBackend.fontLabel
                    font.pixelSize: root.sp(9)
                    font.letterSpacing: 1
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: root.busy ? "TRANSMITTING..." : "READY"
                    color: root.busy ? ThemeBackend.lainPink : ThemeBackend.lainGreen
                    font.family: ThemeBackend.fontFamily
                    font.pixelSize: root.sp(10)
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 3
                columnSpacing: root.sp(8)
                rowSpacing: root.sp(8)

                Repeater {
                    model: root.layerList
                    Rectangle {
                        id: layerCard
                        required property var modelData
                        readonly property bool active: modelData.num === ThemeBackend.lainNum
                        Layout.fillWidth: true
                        Layout.preferredHeight: root.sp(58)
                        color: cardMa.containsMouse ? Qt.alpha(modelData.blue, 0.16) : (active ? Qt.alpha(modelData.blue, 0.14) : Qt.alpha(ThemeBackend.surface0, 0.55))
                        border.width: 1
                        border.color: active ? modelData.yellow : (cardMa.containsMouse ? modelData.blue : Qt.alpha(ThemeBackend.surface2, 0.85))
                        opacity: root.busy ? 0.6 : 1.0

                        // active marker bar
                        Rectangle {
                            visible: layerCard.active
                            anchors.left: parent.left
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            width: 3
                            color: layerCard.modelData.yellow
                        }
                        Rectangle {
                            anchors.left: parent.left; anchors.top: parent.top
                            anchors.leftMargin: root.sp(10); anchors.topMargin: root.sp(8)
                            width: root.sp(22); height: root.sp(22)
                            color: Qt.alpha(layerCard.modelData.blue, 0.2)
                            border.width: 1
                            border.color: layerCard.modelData.blue
                            Text {
                                anchors.centerIn: parent
                                text: root.pad(layerCard.modelData.num)
                                color: layerCard.modelData.blue
                                font.family: ThemeBackend.fontDisplay
                                font.weight: Font.Bold
                                font.pixelSize: root.sp(14)
                            }
                        }
                        ColumnLayout {
                            anchors.left: parent.left; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: root.sp(40); anchors.rightMargin: root.sp(8)
                            spacing: -1
                            Text {
                                Layout.fillWidth: true
                                text: layerCard.modelData.title
                                color: layerCard.active ? layerCard.modelData.yellow : ThemeBackend.text
                                font.family: ThemeBackend.fontDisplay
                                font.weight: Font.Bold
                                font.pixelSize: root.sp(14)
                                elide: Text.ElideRight
                            }
                            Text {
                                Layout.fillWidth: true
                                text: layerCard.modelData.quote
                                color: ThemeBackend.subtext0
                                font.family: ThemeBackend.fontFamily
                                font.pixelSize: root.sp(8.5)
                                elide: Text.ElideRight
                            }
                        }
                        MouseArea {
                            id: cardMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.switchLayer(layerCard.modelData.id)
                        }
                        // palette dots
                        Row {
                            anchors.right: parent.right; anchors.top: parent.top
                            anchors.rightMargin: root.sp(6); anchors.topMargin: root.sp(6)
                            spacing: root.sp(3)
                            Rectangle { width: root.sp(4); height: root.sp(4); color: layerCard.modelData.pink }
                            Rectangle { width: root.sp(4); height: root.sp(4); color: layerCard.modelData.green }
                            Rectangle { width: root.sp(4); height: root.sp(4); color: layerCard.modelData.yellow }
                        }
                    }
                }
            }

            // ── diagnostics readout ───────────────────────────────────────
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: diagCol.implicitHeight + root.sp(18)
                color: Qt.alpha(ThemeBackend.crust, 0.72)
                border.width: 1
                border.color: Qt.alpha(ThemeBackend.surface2, 0.9)

                ColumnLayout {
                    id: diagCol
                    anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                    anchors.margins: root.sp(10)
                    spacing: root.sp(4)
                    Text {
                        text: "> lain-theme status"
                        color: ThemeBackend.lainBlue
                        font.family: ThemeBackend.fontFamily
                        font.pixelSize: root.sp(10)
                        font.bold: true
                    }
                    Text {
                        Layout.fillWidth: true
                        text: root.statusText
                        color: ThemeBackend.lainGreen
                        font.family: ThemeBackend.fontFamily
                        font.pixelSize: root.sp(10)
                        lineHeight: 1.15
                        wrapMode: Text.WrapAnywhere
                    }
                    Text {
                        text: "LAYERS DIR: ~/.local/share/lain-themes  //  STATE: ~/.local/state/serpantinum/lain-splash.json"
                        color: ThemeBackend.overlay1
                        font.family: ThemeBackend.fontFamily
                        font.pixelSize: root.sp(8.5)
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }
            }
            Item { height: root.sp(8) }
        }
    }
}
