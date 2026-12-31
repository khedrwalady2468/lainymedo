import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

// NAVI-07X // WIRED CONSOLE — Interactive fictional 1998 Serial Experiments Lain GUI.
// Tabs: [1] WIRED (interactive node map), [2] MAIL (fictional inbox),
//       [3] SCOPE (7.83Hz CRT oscilloscope + real hardware stats),
//       [4] ARCHIVE (13-Layer dossier + live switch), [5] CMD (interactive shell).
// Launch: lain-wired   (or Mod+Alt+G)
PanelWindow {
    id: win

    WlrLayershell.namespace: "lain-wired-console"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    visible: true

    // Live active Layer palette (loaded from lain-splash.json)
    property var info: ({
        id: "layer-07",
        num: 7,
        title: "SOCIETY",
        label: "Layer:07 SOCIETY",
        quote: "NO MATTER WHERE YOU GO, EVERYONE'S CONNECTED.",
        quote2: "HELLO NAVI",
        blue: "#8bc8d6",
        pink: "#c88a96",
        yellow: "#d4c89e",
        green: "#8ec0a4",
        crust: "#050908",
        base: "#0c1412",
        text: "#def0ea"
    })

    readonly property color cBg: Qt.color(info.crust || "#050908")
    readonly property color cBase: Qt.color(info.base || "#0c1412")
    readonly property color cInk: Qt.color(info.blue || "#8bc8d6")
    readonly property color cAccent: Qt.color(info.pink || "#c88a96")
    readonly property color cYellow: Qt.color(info.yellow || "#d4c89e")
    readonly property color cGreen: Qt.color(info.green || "#8ec0a4")
    readonly property color cText: Qt.color(info.text || "#def0ea")
    readonly property string layerNumStr: ("0" + (info.num || 7)).slice(-2)

    readonly property string fPixel: "Pixelify Sans"
    readonly property string fMono: "Departure Mono"
    readonly property string fSilk: "Silkscreen"

    property int activeTab: 0
    property bool ledOn: true
    property date now: new Date()
    property real wavePhase: 0.0
    property int scopeMode: 0 // 0=SCHUMANN, 1=CARRIER, 2=EGO DRIFT, 3=PROTOCOL-7
    property int pulseNode: -1
    property real pulseT: 0.0
    property int selectedNode: 0
    property int selectedMail: 0
    property int selectedArchive: 0

    // Real system telemetry
    property real sysCpu: 0.12
    property real sysRam: 0.34
    property string sysRamTxt: "— / —"
    property string sysUptime: "—"
    property string sysKernel: "Linux"
    property string sysHost: "navi"
    property var prevCpuTotal: 0
    property var prevCpuIdle: 0

    // Loaded 13-Layer index from layers.json
    property var layerCatalog: []

    // Fictional Wired network nodes (normalized coordinates 0..1)
    readonly property var wiredNodes: [
        { id: "NAVI-07X",      x: 0.50, y: 0.48, addr: "wired://local.navi",     status: "ONLINE",    lat: "0.4ms",  cipher: "COPLAND-128",  desc: "Primary personal terminal. Hosts active ego buffer, shell bridge, and Layer interface." },
        { id: "TACHIBANA.LAB", x: 0.22, y: 0.24, addr: "wired://jp-tcb-001",     status: "MONITORED", lat: "14.2ms", cipher: "PROT7-RSA",    desc: "Research division rumored to have hidden Protocol-7 resonance layers inside consumer chips." },
        { id: "PROTOCOL-7",    x: 0.78, y: 0.22, addr: "wired://core.p7",        status: "SYNCED",    lat: "7.83ms", cipher: "SCHUMANN-KEY", desc: "Next-generation global protocol bridging physical memory and the collective unconscious." },
        { id: "CYBERIA.GATE",  x: 0.18, y: 0.72, addr: "wired://shibuya.club",   status: "ACTIVE",    lat: "21.6ms", cipher: "PHANTOM-CBC",  desc: "Underground relay disguised as a nightclub uplink. Frequent source of unverified rumors." },
        { id: "KNIGHTS.RELAY", x: 0.82, y: 0.74, addr: "wired://knights.calc",   status: "ENCRYPTED", lat: "??.?ms", cipher: "EASTERN-CALC", desc: "Anonymous collective maintaining hidden mirrors and distributing modified NAVI firmware." },
        { id: "EGO.BUFFER",    x: 0.50, y: 0.16, addr: "wired://mem.ego",        status: "DRIFTING",  lat: "1.1ms",  cipher: "MIRROR-XOR",   desc: "Volatile identity cache. Multiple contradictory user signatures occasionally overlap here." },
        { id: "RUMOR.MESH",    x: 0.50, y: 0.82, addr: "wired://broadcast.all",  status: "NOISY",     lat: "33.0ms", cipher: "PLAINTEXT",    desc: "Distributed gossip channel. Information placed here persists even after deletion." },
        { id: "LAYER:" + layerNumStr, x: 0.14, y: 0.48, addr: "wired://layer." + layerNumStr, status: "MOUNTED", lat: "0.0ms", cipher: "ACTIVE-THEME", desc: "Current reality layer bound to this desktop session: " + (info.label || "Layer:07 SOCIETY") + "." }
    ]

    readonly property var wiredEdges: [
        [0, 1], [0, 2], [0, 3], [0, 4], [0, 5], [0, 6], [0, 7],
        [1, 5], [5, 2], [2, 4], [4, 6], [6, 3], [3, 7], [7, 1], [1, 2]
    ]

    // Fictional inbox messages
    property var mailList: [
        { from: "lain@wired",           subj: "Why aren't you connected?",          time: "02:14", unread: true,  body: "You don't need a physical body to be here.\n\nIf you forget something, it never really happened.\nNo matter where you go, everyone is connected.\n\n-- LAIN" },
        { from: "tachibana@labs.jp",    subj: "MEMO: Protocol-7 carrier drift",     time: "01:47", unread: true,  body: "INTERNAL NOTICE // CLEARANCE: 07\n\nEarth resonance carrier stabilized at 7.83 Hz.\nMinor bleeding detected between Layer:06 and Layer:09.\nDo not inspect unindexed user profiles after 02:00." },
        { from: "knights@eastern.calc", subj: "NAVI firmware delta (do not share)", time: "00:52", unread: true,  body: "We noticed you are still running stock Copland OS.\n\nCheck the SCOPE tab. Watch the waveform.\nWhen the phase aligns, the border stops being solid.\n\nclose the world . open the nExt" },
        { from: "dj@cyberia.club",      subj: "Tonight's set // basement relay",    time: "23:19", unread: false, body: "Door code rotates every 15 minutes.\nBring your portable NAVI if you want the raw stream.\nNo cameras. No real names." },
        { from: "chisa@protocol7.jp",   subj: "I only gave up my body.",            time: "21:08", unread: false, body: "Don't be afraid. I'm right here inside the network.\nEven after I logged off, the room stayed warm.\nDo you still check your mail at midnight?" },
        { from: "root@copland",         subj: "Integrity check passed [NAVI-07X]",  time: "19:33", unread: false, body: "BIOS ROM: COPLAND_OS 1.3.098\nMEM: 640K OK / 128MB EXT\nCRT SYNC: 15.7kHz LOCKED\nSTATUS: All 13 reality layers verified." }
    ]

    readonly property var extraTransmissions: [
        { from: "anon@wired",        subj: "Did you see your other self?",     body: "She was online three minutes before you booted this session.\nSame keystrokes. Same wallpaper. Slightly quieter." },
        { from: "signal@7.83hz",     subj: "CARRIER CHECK // 0x4C41494E",      body: "7.83 Hz harmonic detected in power lines.\nLook at the overhead cables at dusk.\nCan you hear the hum?" },
        { from: "archive@layer.12",  subj: "Fragment recovered: LANDSCAPE",    body: "Everything is connected through the hum of transformers.\nNothing is truly offline anymore." },
        { from: "echo@ego.buffer",   subj: "Re: WHO IS THE USER?",             body: "Three matching records returned for the same session ID.\nOnly one of them is reading this window." },
        { from: "ops@tachibana.jp",  subj: "WARNING: Unscheduled layer sync",  body: "Node JP-07-042 reported an unauthorized read on the Layer Archive.\nRecommended action: proceed calmly." }
    ]

    readonly property var archiveNotes: ({
        "layer-01": "First anomaly logged. An email arrives from someone who already left the physical world.",
        "layer-02": "Rumors spread through Cyberia. Sightings of a second user wearing an identical name.",
        "layer-03": "Psyche chip surfaces. Hardware begins blurring the boundary between thought and packet.",
        "layer-04": "Digital theology emerges inside unmoderated forums: God is in the Wired.",
        "layer-05": "Temporal distortion recorded across Tokyo nodes. Past logs overwrite live buffers.",
        "layer-06": "Project KIDS blueprint recovered from decommissioned Tachibana storage.",
        "layer-07": "Global society converges on the Wired. Everyone is connected everywhere.",
        "layer-08": "Self-propagating rumors rewrite consensus reality before moderators can purge them.",
        "layer-09": "Protocol-7 specification finalized. Schumann resonance chosen as carrier clock.",
        "layer-10": "Encrypted private channel discovered. Only one recipient responds.",
        "layer-11": "Infornography overload: identity fragments mirror across every connected terminal.",
        "layer-12": "Landscape stabilizes. Overhead power lines hum in sync with the CRT refresh cycle.",
        "layer-13": "Ego buffer resets. Present day, present time. No records remain—except yours."
    })

    // Terminal log model
    property var cmdLog: [
        "COPLAND OS v1.3.0 // NAVI-07X INTERACTIVE SHELL",
        "TYPE 'help' FOR COMMANDS. ESC TO CLOSE CONSOLE.",
        ""
    ]

    readonly property int unreadCount: {
        var c = 0;
        for (var i = 0; i < mailList.length; i++) if (mailList[i].unread) c++;
        return c;
    }

    function playSfx(name) {
        Quickshell.execDetached(["bash", "-c", "command -v lain-sfx >/dev/null && lain-sfx " + name + " >/dev/null 2>&1 || true"]);
    }

    function pushLog(line) {
        var arr = cmdLog.slice();
        arr.push(line);
        if (arr.length > 60) arr = arr.slice(arr.length - 60);
        cmdLog = arr;
    }

    function receiveTransmission() {
        var pick = extraTransmissions[Math.floor(Math.random() * extraTransmissions.length)];
        var ts = Qt.formatDateTime(new Date(), "HH:mm");
        var next = [{ from: pick.from, subj: pick.subj, time: ts, unread: true, body: pick.body }].concat(mailList);
        mailList = next;
        selectedMail = 0;
        playSfx("notify");
    }

    function runCmd(raw) {
        var line = raw.trim();
        if (line === "") return;
        pushLog("navi@wired:~$ " + line);
        var parts = line.split(/\s+/);
        var cmd = parts[0].toLowerCase();
        if (cmd === "help") {
            pushLog("  whoami | status | layers | link <01..13> | ping [host]");
            pushLog("  mail   | decode | crt    | voice | lock | ambient | clear | exit");
        } else if (cmd === "whoami") {
            pushLog("  LOCAL : " + (Quickshell.env("USER") || "user"));
            pushLog("  WIRED : LAIN // NODE JP-" + layerNumStr + "-042");
            pushLog("  > WHO IS THE USER?");
        } else if (cmd === "status") {
            pushLog("  LAYER  : " + (info.label || "Layer:07 SOCIETY"));
            pushLog("  CPU    : " + Math.round(sysCpu * 100) + "%   RAM: " + sysRamTxt);
            pushLog("  UPTIME : " + sysUptime + "   KERNEL: " + sysKernel);
            pushLog("  UNREAD : " + unreadCount + " transmissions");
        } else if (cmd === "layers") {
            for (var i = 0; i < layerCatalog.length; i++) {
                var l = layerCatalog[i];
                pushLog("  [" + ("0" + l.num).slice(-2) + "] " + l.title + (l.id === info.id ? "  <-- ACTIVE" : ""));
            }
        } else if (cmd === "link" && parts[1]) {
            var n = parseInt(parts[1], 10);
            if (!isNaN(n) && n >= 1 && n <= 13) {
                var lid = "layer-" + ("0" + n).slice(-2);
                pushLog("  > LINKING " + lid.toUpperCase() + " ...");
                Quickshell.execDetached(["lain-theme", "switch", lid]);
                refreshSplashTimer.restart();
            } else {
                pushLog("  ERR: expected layer 01..13");
            }
        } else if (cmd === "ping") {
            var host = parts[1] || "wired.protocol7";
            pushLog("  PING " + host + " (7.83 Hz carrier)");
            pushLog("  64 bytes: seq=1 ttl=7 time=0.42ms [CONNECTED]");
            pushLog("  64 bytes: seq=2 ttl=7 time=7.83ms [RESONANCE]");
            pushLog("  > NO MATTER WHERE YOU GO, EVERYONE'S CONNECTED.");
            playSfx("click");
        } else if (cmd === "mail") {
            win.activeTab = 1;
            pushLog("  > switching to INBOX...");
        } else if (cmd === "decode") {
            var msgs = [
                "0x50 52 45 53 45 4E 54 20 44 41 59 -> PRESENT DAY, PRESENT TIME.",
                "0x47 4F 44 20 49 53 20 49 4E 20 54 48 45 20 57 49 52 45 44 -> GOD IS IN THE WIRED.",
                "0x49 20 41 4D 20 4C 41 49 4E -> I AM LAIN.",
                "0x48 45 4C 4C 4F 20 4E 41 56 49 -> HELLO, NAVI."
            ];
            pushLog("  " + msgs[Math.floor(Math.random() * msgs.length)]);
        } else if (cmd === "crt") {
            Quickshell.execDetached(["lain-theme", "crt", "toggle"]);
            pushLog("  > toggled CRT scanline overlay.");
        } else if (cmd === "voice") {
            Quickshell.execDetached(["lain-theme", "voice", "toggle"]);
            pushLog("  > toggled NAVI voice cues.");
        } else if (cmd === "lock") {
            Quickshell.execDetached(["lain-lock"]);
            Qt.quit();
        } else if (cmd === "ambient") {
            Quickshell.execDetached(["lain-wired", "--ambient"]);
            Qt.quit();
        } else if (cmd === "clear") {
            cmdLog = ["COPLAND OS v1.3.0 // BUFFER CLEARED", ""];
        } else if (cmd === "exit" || cmd === "quit") {
            Qt.quit();
        } else {
            pushLog("  ERR: unknown command '" + cmd + "' (try 'help')");
        }
    }

    // Load active layer palette
    Process {
        id: splashLoader
        command: ["cat", Quickshell.env("HOME") + "/.local/state/serpantinum/lain-splash.json"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var parsed = JSON.parse(this.text);
                    if (parsed && parsed.id) win.info = parsed;
                } catch (e) {}
            }
        }
    }

    // Load 13-Layer catalog
    Process {
        id: catalogLoader
        command: ["cat", Quickshell.env("HOME") + "/.local/share/lain-themes/layers.json"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var arr = JSON.parse(this.text);
                    if (Array.isArray(arr)) {
                        win.layerCatalog = arr;
                        for (var i = 0; i < arr.length; i++) {
                            if (arr[i].id === win.info.id) {
                                win.selectedArchive = i;
                                break;
                            }
                        }
                    }
                } catch (e) {}
            }
        }
    }

    // Lightweight live telemetry reader (runs every 2s only while console is open)
    Process {
        id: sysPoller
        command: ["bash", "-c", "head -n1 /proc/stat; echo '---'; awk '/MemTotal|MemAvailable/{print $1,$2}' /proc/meminfo; echo '---'; uptime -p; echo '---'; uname -r; echo '---'; hostname"]
        stdout: StdioCollector {
            onStreamFinished: {
                var sections = this.text.split("---\n");
                if (sections.length < 5) return;
                // CPU
                var cpuParts = sections[0].trim().split(/\s+/).slice(1).map(Number);
                if (cpuParts.length >= 4) {
                    var idle = cpuParts[3] + (cpuParts[4] || 0);
                    var total = cpuParts.reduce(function(a, b) { return a + b; }, 0);
                    if (win.prevCpuTotal > 0 && total > win.prevCpuTotal) {
                        win.sysCpu = Math.max(0, Math.min(1, 1.0 - (idle - win.prevCpuIdle) / (total - win.prevCpuTotal)));
                    }
                    win.prevCpuTotal = total;
                    win.prevCpuIdle = idle;
                }
                // RAM
                var mem = {};
                sections[1].trim().split("\n").forEach(function(ln) {
                    var kv = ln.split(/\s+/);
                    if (kv.length >= 2) mem[kv[0].replace(":", "")] = Number(kv[1]);
                });
                if (mem.MemTotal > 0) {
                    var used = mem.MemTotal - (mem.MemAvailable || 0);
                    win.sysRam = Math.max(0, Math.min(1, used / mem.MemTotal));
                    win.sysRamTxt = (used / 1048576).toFixed(1) + "G / " + (mem.MemTotal / 1048576).toFixed(1) + "G";
                }
                win.sysUptime = sections[2].trim().replace(/^up\s+/, "");
                win.sysKernel = sections[3].trim();
                win.sysHost = sections[4].trim();
            }
        }
    }

    Timer {
        id: refreshSplashTimer
        interval: 900
        repeat: false
        onTriggered: {
            splashLoader.running = false;
            splashLoader.running = true;
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!sysPoller.running) sysPoller.running = true;
        }
    }

    Timer {
        interval: 600
        running: true
        repeat: true
        onTriggered: {
            win.ledOn = !win.ledOn;
            win.now = new Date();
        }
    }

    // Smooth animation tick (~25fps for lightweight CPU on Intel HD 530)
    Timer {
        interval: 40
        running: win.activeTab === 0 || win.activeTab === 2
        repeat: true
        onTriggered: {
            win.wavePhase += 0.09;
            if (win.pulseNode >= 0) {
                win.pulseT += 0.06;
                if (win.pulseT >= 1.0) { win.pulseNode = -1; win.pulseT = 0.0; }
            }
            if (win.activeTab === 0) nodeCanvas.requestPaint();
            if (win.activeTab === 2) scopeCanvas.requestPaint();
        }
    }

    // Dim backdrop (click outside to close)
    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: 0.72
        MouseArea {
            anchors.fill: parent
            onClicked: Qt.quit()
        }
    }

    // Subtle global scanlines behind window
    Image {
        anchors.fill: parent
        source: "file://" + Quickshell.env("HOME") + "/.local/share/lain-themes/terminal-scanline.png"
        fillMode: Image.Tile
        smooth: false
        opacity: 0.42
    }

    // Main floating CRT Console Frame
    Rectangle {
        id: frame
        anchors.centerIn: parent
        width: Math.min(parent.width - 64, 1080)
        height: Math.min(parent.height - 64, 680)
        radius: 0
        color: Qt.rgba(win.cBg.r, win.cBg.g, win.cBg.b, 0.94)
        border.width: 1
        border.color: win.cInk
        clip: true
        focus: true

        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Escape) {
                Qt.quit();
                event.accepted = true;
            } else if (win.activeTab !== 4) {
                if (event.key === Qt.Key_1) { win.activeTab = 0; event.accepted = true; }
                else if (event.key === Qt.Key_2) { win.activeTab = 1; event.accepted = true; }
                else if (event.key === Qt.Key_3) { win.activeTab = 2; event.accepted = true; }
                else if (event.key === Qt.Key_4) { win.activeTab = 3; event.accepted = true; }
                else if (event.key === Qt.Key_5) { win.activeTab = 4; Qt.callLater(function() { cmdInput.forceActiveFocus(); }); event.accepted = true; }
                else if (event.key === Qt.Key_Q) { Qt.quit(); event.accepted = true; }
            }
        }

        // Prevent backdrop click-close when clicking inside frame
        MouseArea { anchors.fill: parent }

        // Left phosphor stripe + corner brackets
        Rectangle { anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom; width: 3; color: win.cInk; z: 20 }
        Rectangle { anchors.top: parent.top; anchors.right: parent.right; width: 18; height: 2; color: win.cAccent; z: 20 }
        Rectangle { anchors.top: parent.top; anchors.right: parent.right; width: 2; height: 18; color: win.cAccent; z: 20 }
        Rectangle { anchors.bottom: parent.bottom; anchors.right: parent.right; width: 18; height: 2; color: win.cInk; z: 20 }
        Rectangle { anchors.bottom: parent.bottom; anchors.right: parent.right; width: 2; height: 18; color: win.cInk; z: 20 }

        // Subtle CRT refresh beam inside console
        Rectangle {
            id: beam
            width: parent.width
            height: 64
            opacity: 0.06
            z: 18
            gradient: Gradient {
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 0.5; color: win.cInk }
                GradientStop { position: 1.0; color: "transparent" }
            }
            NumberAnimation on y {
                loops: Animation.Infinite
                from: -64; to: frame.height
                duration: 8500
                easing.type: Easing.Linear
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.leftMargin: 3
            spacing: 0

            // ── Top Window Titlebar ──────────────────────────────────────────
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 38
                color: Qt.rgba(win.cInk.r, win.cInk.g, win.cInk.b, 0.12)

                Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom; height: 1; color: win.cInk; opacity: 0.45 }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 12
                    spacing: 10

                    Rectangle { width: 8; height: 8; color: win.cGreen; opacity: win.ledOn ? 1.0 : 0.3 }
                    Text {
                        text: "NAVI-07X // WIRED CONSOLE"
                        color: win.cInk
                        font.family: win.fSilk
                        font.pixelSize: 11
                        font.letterSpacing: 1.0
                    }
                    Text {
                        text: "//  " + (win.info.label || "LAYER:07 SOCIETY").toUpperCase()
                        color: win.cAccent
                        font.family: win.fSilk
                        font.pixelSize: 10
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: "7.83Hz SYNC  |  " + Qt.formatDateTime(win.now, "HH:mm:ss")
                        color: win.cYellow
                        font.family: win.fMono
                        font.pixelSize: 11
                    }
                    Rectangle {
                        width: 68; height: 24
                        color: closeMa.containsMouse ? Qt.rgba(win.cAccent.r, win.cAccent.g, win.cAccent.b, 0.25) : "transparent"
                        border.width: 1
                        border.color: win.cAccent
                        Text { anchors.centerIn: parent; text: "ESC [X]"; color: win.cAccent; font.family: win.fSilk; font.pixelSize: 8 }
                        MouseArea { id: closeMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Qt.quit() }
                    }
                }
            }

            // ── Module Tab Strip ─────────────────────────────────────────────
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 36
                color: Qt.rgba(0, 0, 0, 0.45)

                Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom; height: 1; color: win.cInk; opacity: 0.25 }

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    spacing: 4

                    Repeater {
                        model: [
                            "1 // WIRED",
                            "2 // MAIL (" + win.unreadCount + ")",
                            "3 // SCOPE",
                            "4 // ARCHIVE",
                            "5 // CMD"
                        ]
                        Rectangle {
                            required property int index
                            required property string modelData
                            readonly property bool active: win.activeTab === index
                            anchors.verticalCenter: parent.verticalCenter
                            width: tabTxt.implicitWidth + 24
                            height: 26
                            color: active
                                ? Qt.rgba(win.cInk.r, win.cInk.g, win.cInk.b, 0.22)
                                : (tabMa.containsMouse ? Qt.rgba(1, 1, 1, 0.08) : "transparent")
                            border.width: 1
                            border.color: active ? win.cInk : Qt.rgba(win.cInk.r, win.cInk.g, win.cInk.b, 0.28)
                            Text {
                                id: tabTxt
                                anchors.centerIn: parent
                                text: modelData
                                color: active ? win.cText : win.cInk
                                font.family: win.fSilk
                                font.pixelSize: 9
                                font.letterSpacing: 0.6
                            }
                            MouseArea {
                                id: tabMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    win.activeTab = index;
                                    if (index === 4) Qt.callLater(function() { cmdInput.forceActiveFocus(); });
                                    else frame.forceActiveFocus();
                                    win.playSfx("click");
                                }
                            }
                        }
                    }
                }
            }

            // ── Content Area ─────────────────────────────────────────────────
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.margins: 14

                // ── TAB 0: Interactive WIRED Node Topology Map ───────────────
                RowLayout {
                    anchors.fill: parent
                    spacing: 14
                    visible: win.activeTab === 0

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        color: Qt.rgba(0, 0, 0, 0.50)
                        border.width: 1
                        border.color: Qt.rgba(win.cInk.r, win.cInk.g, win.cInk.b, 0.40)

                        Canvas {
                            id: nodeCanvas
                            anchors.fill: parent
                            onPaint: {
                                var ctx = getContext("2d");
                                ctx.clearRect(0, 0, width, height);

                                // Subtle grid
                                ctx.strokeStyle = Qt.rgba(win.cInk.r, win.cInk.g, win.cInk.b, 0.07);
                                ctx.lineWidth = 1;
                                for (var gx = 0; gx < width; gx += 40) {
                                    ctx.beginPath(); ctx.moveTo(gx, 0); ctx.lineTo(gx, height); ctx.stroke();
                                }
                                for (var gy = 0; gy < height; gy += 40) {
                                    ctx.beginPath(); ctx.moveTo(0, gy); ctx.lineTo(width, gy); ctx.stroke();
                                }

                                var nodes = win.wiredNodes;
                                var edges = win.wiredEdges;

                                // Draw edges + traveling packets
                                for (var i = 0; i < edges.length; i++) {
                                    var a = nodes[edges[i][0]];
                                    var b = nodes[edges[i][1]];
                                    var ax = a.x * width, ay = a.y * height;
                                    var bx = b.x * width, by = b.y * height;
                                    var hot = (edges[i][0] === win.selectedNode || edges[i][1] === win.selectedNode);

                                    ctx.strokeStyle = hot
                                        ? Qt.rgba(win.cAccent.r, win.cAccent.g, win.cAccent.b, 0.65)
                                        : Qt.rgba(win.cInk.r, win.cInk.g, win.cInk.b, 0.25);
                                    ctx.lineWidth = hot ? 1.5 : 1;
                                    ctx.beginPath(); ctx.moveTo(ax, ay); ctx.lineTo(bx, by); ctx.stroke();

                                    // Animated packet dot along edge
                                    var t = ((win.wavePhase * 0.14) + i * 0.27) % 1.0;
                                    var px = ax + (bx - ax) * t;
                                    var py = ay + (by - ay) * t;
                                    ctx.fillStyle = hot ? win.cYellow : win.cGreen;
                                    ctx.fillRect(px - 2, py - 2, 4, 4);
                                }

                                // Ping burst pulse
                                if (win.pulseNode >= 0 && win.pulseNode < nodes.length) {
                                    var pn = nodes[win.pulseNode];
                                    var rad = 14 + win.pulseT * 85;
                                    ctx.strokeStyle = Qt.rgba(win.cYellow.r, win.cYellow.g, win.cYellow.b, 1.0 - win.pulseT);
                                    ctx.lineWidth = 2;
                                    ctx.beginPath();
                                    ctx.arc(pn.x * width, pn.y * height, rad, 0, Math.PI * 2);
                                    ctx.stroke();
                                }

                                // Nodes (crisp square terminals)
                                for (var j = 0; j < nodes.length; j++) {
                                    var n = nodes[j];
                                    var nx = n.x * width, ny = n.y * height;
                                    var sel = (j === win.selectedNode);
                                    var sz = sel ? 11 : 7;

                                    if (sel) {
                                        ctx.strokeStyle = win.cAccent;
                                        ctx.lineWidth = 1.5;
                                        ctx.strokeRect(nx - sz - 5, ny - sz - 5, (sz + 5) * 2, (sz + 5) * 2);
                                    }
                                    ctx.fillStyle = sel ? win.cAccent : (j === 0 ? win.cYellow : win.cInk);
                                    ctx.fillRect(nx - sz, ny - sz, sz * 2, sz * 2);

                                    ctx.font = "11px 'Departure Mono', monospace";
                                    ctx.fillStyle = sel ? win.cText : Qt.rgba(win.cText.r, win.cText.g, win.cText.b, 0.78);
                                    ctx.textAlign = "center";
                                    ctx.fillText(n.id, nx, ny + sz + 16);
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: (mouse) => {
                                    var best = -1, bestD = 55;
                                    for (var i = 0; i < win.wiredNodes.length; i++) {
                                        var dx = mouse.x - win.wiredNodes[i].x * width;
                                        var dy = mouse.y - win.wiredNodes[i].y * height;
                                        var d = Math.sqrt(dx * dx + dy * dy);
                                        if (d < bestD) { bestD = d; best = i; }
                                    }
                                    if (best >= 0) {
                                        win.selectedNode = best;
                                        win.pulseNode = best;
                                        win.pulseT = 0;
                                        win.playSfx("click");
                                    }
                                }
                            }
                        }

                        Text {
                            anchors.left: parent.left; anchors.bottom: parent.bottom; anchors.margins: 10
                            text: "CLICK ANY NODE TO INSPECT  //  LIVE PACKET TOPOLOGY"
                            color: win.cInk; opacity: 0.55; font.family: win.fSilk; font.pixelSize: 8
                        }
                    }

                    // Right node dossier panel
                    Rectangle {
                        id: nodeDossier
                        Layout.preferredWidth: 290
                        Layout.fillHeight: true
                        color: Qt.rgba(0, 0, 0, 0.62)
                        border.width: 1
                        border.color: win.cInk

                        readonly property var node: win.wiredNodes[win.selectedNode]

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 10

                            Text { text: "[ NODE DOSSIER ]"; color: win.cAccent; font.family: win.fSilk; font.pixelSize: 9; font.letterSpacing: 1.0 }
                            Text { text: nodeDossier.node.id; color: win.cText; font.family: win.fPixel; font.bold: true; font.pixelSize: 24 }
                            Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: win.cInk; opacity: 0.3 }

                            Text { text: "ADDR    : " + nodeDossier.node.addr; color: win.cInk; font.family: win.fMono; font.pixelSize: 11 }
                            Text { text: "STATUS  : " + nodeDossier.node.status; color: win.cGreen; font.family: win.fMono; font.pixelSize: 11 }
                            Text { text: "LATENCY : " + nodeDossier.node.lat; color: win.cYellow; font.family: win.fMono; font.pixelSize: 11 }
                            Text { text: "CIPHER  : " + nodeDossier.node.cipher; color: win.cText; font.family: win.fMono; font.pixelSize: 11 }

                            Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: win.cInk; opacity: 0.25 }

                            Text {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                text: nodeDossier.node.desc
                                wrapMode: Text.WordWrap
                                color: win.cText
                                opacity: 0.85
                                font.family: win.fMono
                                font.pixelSize: 12
                                lineHeight: 1.35
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 34
                                color: pingMa.containsMouse ? Qt.lighter(win.cInk, 1.15) : win.cInk
                                Text { anchors.centerIn: parent; text: "PING NODE  //  PULSE"; color: win.cBg; font.family: win.fPixel; font.bold: true; font.pixelSize: 14 }
                                MouseArea {
                                    id: pingMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        win.pulseNode = win.selectedNode;
                                        win.pulseT = 0;
                                        win.playSfx("notify");
                                    }
                                }
                            }
                        }
                    }
                }

                // ── TAB 1: Fictional Wired Inbox (DO I HAVE MAIL?) ───────────
                RowLayout {
                    anchors.fill: parent
                    spacing: 14
                    visible: win.activeTab === 1

                    // Left message list
                    ColumnLayout {
                        Layout.preferredWidth: 360
                        Layout.fillHeight: true
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: "DO I HAVE MAIL?"; color: win.cInk; font.family: win.fPixel; font.bold: true; font.pixelSize: 20 }
                            Item { Layout.fillWidth: true }
                            Rectangle {
                                width: rxTxt.implicitWidth + 16; height: 26
                                color: rxMa.containsMouse ? Qt.rgba(win.cGreen.r, win.cGreen.g, win.cGreen.b, 0.25) : "transparent"
                                border.width: 1; border.color: win.cGreen
                                Text { id: rxTxt; anchors.centerIn: parent; text: "+ RECEIVE"; color: win.cGreen; font.family: win.fSilk; font.pixelSize: 8 }
                                MouseArea { id: rxMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: win.receiveTransmission() }
                            }
                        }

                        ListView {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            model: win.mailList
                            clip: true
                            spacing: 6

                            delegate: Rectangle {
                                required property int index
                                required property var modelData
                                readonly property bool sel: index === win.selectedMail
                                width: ListView.view.width
                                height: 56
                                color: sel ? Qt.rgba(win.cInk.r, win.cInk.g, win.cInk.b, 0.18) : Qt.rgba(0, 0, 0, 0.52)
                                border.width: 1
                                border.color: sel ? win.cAccent : (modelData.unread ? win.cInk : Qt.rgba(win.cInk.r, win.cInk.g, win.cInk.b, 0.22))

                                Rectangle { visible: modelData.unread; anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom; width: 3; color: win.cAccent }

                                ColumnLayout {
                                    anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 10; anchors.topMargin: 6; anchors.bottomMargin: 6; spacing: 2
                                    RowLayout {
                                        Layout.fillWidth: true
                                        Text { text: modelData.from; color: modelData.unread ? win.cAccent : win.cInk; font.family: win.fSilk; font.pixelSize: 8; elide: Text.ElideRight; Layout.fillWidth: true }
                                        Text { text: modelData.time; color: win.cYellow; font.family: win.fMono; font.pixelSize: 9 }
                                    }
                                    Text { text: modelData.subj; color: win.cText; font.family: win.fMono; font.pixelSize: 11; elide: Text.ElideRight; Layout.fillWidth: true }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        win.selectedMail = index;
                                        if (win.mailList[index].unread) {
                                            var copy = win.mailList.slice();
                                            copy[index] = Object.assign({}, copy[index], { unread: false });
                                            win.mailList = copy;
                                        }
                                        win.playSfx("click");
                                    }
                                }
                            }
                        }
                    }

                    // Right message reader
                    Rectangle {
                        id: mailReader
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        color: Qt.rgba(0, 0, 0, 0.62)
                        border.width: 1
                        border.color: win.cInk

                        readonly property var mail: win.mailList[win.selectedMail] || { from: "", subj: "", time: "", body: "" }

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 22
                            spacing: 10

                            Text { text: "FROM: " + mailReader.mail.from + "   //   TIME: " + mailReader.mail.time; color: win.cAccent; font.family: win.fSilk; font.pixelSize: 9 }
                            Text { Layout.fillWidth: true; text: mailReader.mail.subj; wrapMode: Text.WordWrap; color: win.cText; font.family: win.fPixel; font.bold: true; font.pixelSize: 24 }
                            Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: win.cInk; opacity: 0.35 }
                            Text {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                text: mailReader.mail.body
                                wrapMode: Text.WordWrap
                                color: win.cText
                                font.family: win.fMono
                                font.pixelSize: 14
                                lineHeight: 1.45
                            }
                            Text { text: "PROTOCOL-7 MAIL RELAY // END OF TRANSMISSION"; color: win.cInk; opacity: 0.5; font.family: win.fSilk; font.pixelSize: 8 }
                        }
                    }
                }

                // ── TAB 2: Live Schumann CRT Oscilloscope + Real Stats ───────
                RowLayout {
                    anchors.fill: parent
                    spacing: 14
                    visible: win.activeTab === 2

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 10

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            color: Qt.rgba(0, 0, 0, 0.68)
                            border.width: 1
                            border.color: win.cInk

                            Canvas {
                                id: scopeCanvas
                                anchors.fill: parent
                                anchors.margins: 6
                                onPaint: {
                                    var ctx = getContext("2d");
                                    ctx.clearRect(0, 0, width, height);

                                    // CRT graticule grid
                                    ctx.strokeStyle = Qt.rgba(win.cGreen.r, win.cGreen.g, win.cGreen.b, 0.14);
                                    ctx.lineWidth = 1;
                                    for (var gx = 0; gx < width; gx += width / 10) {
                                        ctx.beginPath(); ctx.moveTo(gx, 0); ctx.lineTo(gx, height); ctx.stroke();
                                    }
                                    for (var gy = 0; gy < height; gy += height / 8) {
                                        ctx.beginPath(); ctx.moveTo(0, gy); ctx.lineTo(width, gy); ctx.stroke();
                                    }

                                    var mid = height / 2;
                                    var p = win.wavePhase;
                                    var freq = [2.2, 4.5, 3.1, 6.0][win.scopeMode];
                                    var mod = [0.6, 1.4, 2.7, 3.2][win.scopeMode];
                                    var amp = height * (0.20 + win.sysCpu * 0.18);

                                    // Trace 1 (primary phosphor)
                                    ctx.strokeStyle = win.cInk;
                                    ctx.lineWidth = 2;
                                    ctx.beginPath();
                                    for (var x = 0; x <= width; x += 4) {
                                        var nx = x / width;
                                        var y = mid
                                            + Math.sin(nx * Math.PI * freq * 2 + p) * amp
                                            + Math.sin(nx * Math.PI * mod * 4 - p * 1.4) * (amp * 0.32);
                                        if (x === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
                                    }
                                    ctx.stroke();

                                    // Trace 2 (harmonic echo)
                                    ctx.strokeStyle = Qt.rgba(win.cAccent.r, win.cAccent.g, win.cAccent.b, 0.65);
                                    ctx.lineWidth = 1.5;
                                    ctx.beginPath();
                                    for (var x2 = 0; x2 <= width; x2 += 4) {
                                        var nx2 = x2 / width;
                                        var y2 = mid
                                            + Math.cos(nx2 * Math.PI * freq * 1.5 - p * 0.8) * (amp * 0.68)
                                            + Math.sin(nx2 * Math.PI * 11 + p * 2.1) * (win.scopeMode === 2 ? 12 : 4);
                                        if (x2 === 0) ctx.moveTo(x2, y2); else ctx.lineTo(x2, y2);
                                    }
                                    ctx.stroke();
                                }
                            }

                            Text {
                                anchors.left: parent.left; anchors.top: parent.top; anchors.margins: 10
                                text: "CH1: " + ["SCHUMANN 7.83Hz", "CARRIER SYNC", "EGO DRIFT", "PROTOCOL-7"][win.scopeMode]
                                color: win.cInk; font.family: win.fSilk; font.pixelSize: 9
                            }
                            Text {
                                anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 10
                                text: "CH2: CPU LOAD MOD (" + Math.round(win.sysCpu * 100) + "%)"
                                color: win.cAccent; font.family: win.fSilk; font.pixelSize: 9
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            Repeater {
                                model: ["SCHUMANN 7.83", "CARRIER SYNC", "EGO DRIFT", "PROTOCOL-7"]
                                Rectangle {
                                    required property int index
                                    required property string modelData
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 32
                                    color: win.scopeMode === index ? Qt.rgba(win.cInk.r, win.cInk.g, win.cInk.b, 0.22) : Qt.rgba(0, 0, 0, 0.55)
                                    border.width: 1
                                    border.color: win.scopeMode === index ? win.cInk : Qt.rgba(win.cInk.r, win.cInk.g, win.cInk.b, 0.30)
                                    Text { anchors.centerIn: parent; text: modelData; color: win.scopeMode === index ? win.cText : win.cInk; font.family: win.fSilk; font.pixelSize: 8 }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.scopeMode = index; win.playSfx("click"); } }
                                }
                            }
                        }
                    }

                    // Live Hardware Diagnostic Panel
                    Rectangle {
                        Layout.preferredWidth: 300
                        Layout.fillHeight: true
                        color: Qt.rgba(0, 0, 0, 0.62)
                        border.width: 1
                        border.color: win.cInk

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 18
                            spacing: 12

                            Text { text: "[ NAVI DIAGNOSTICS ]"; color: win.cGreen; font.family: win.fSilk; font.pixelSize: 9; font.letterSpacing: 1.0 }
                            Text { text: "HOST   : " + win.sysHost; color: win.cText; font.family: win.fMono; font.pixelSize: 12 }
                            Text { text: "KERNEL : " + win.sysKernel; color: win.cInk; font.family: win.fMono; font.pixelSize: 11; elide: Text.ElideRight; Layout.fillWidth: true }
                            Text { text: "UPTIME : " + win.sysUptime; color: win.cYellow; font.family: win.fMono; font.pixelSize: 11; elide: Text.ElideRight; Layout.fillWidth: true }

                            Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: win.cInk; opacity: 0.28 }

                            // CPU bar
                            ColumnLayout {
                                Layout.fillWidth: true; spacing: 4
                                RowLayout { Layout.fillWidth: true; Text { text: "CPU LOAD"; color: win.cInk; font.family: win.fSilk; font.pixelSize: 8 } Item { Layout.fillWidth: true } Text { text: Math.round(win.sysCpu * 100) + "%"; color: win.cText; font.family: win.fMono; font.pixelSize: 11 } }
                                Rectangle {
                                    Layout.fillWidth: true; Layout.preferredHeight: 12; color: Qt.rgba(1, 1, 1, 0.08); border.width: 1; border.color: win.cInk
                                    Rectangle { height: parent.height - 2; y: 1; x: 1; width: Math.max(0, (parent.width - 2) * win.sysCpu); color: win.cInk }
                                }
                            }

                            // RAM bar
                            ColumnLayout {
                                Layout.fillWidth: true; spacing: 4
                                RowLayout { Layout.fillWidth: true; Text { text: "MEMORY"; color: win.cAccent; font.family: win.fSilk; font.pixelSize: 8 } Item { Layout.fillWidth: true } Text { text: win.sysRamTxt; color: win.cText; font.family: win.fMono; font.pixelSize: 11 } }
                                Rectangle {
                                    Layout.fillWidth: true; Layout.preferredHeight: 12; color: Qt.rgba(1, 1, 1, 0.08); border.width: 1; border.color: win.cAccent
                                    Rectangle { height: parent.height - 2; y: 1; x: 1; width: Math.max(0, (parent.width - 2) * win.sysRam); color: win.cAccent }
                                }
                            }

                            Item { Layout.fillHeight: true }
                            Text {
                                Layout.fillWidth: true
                                text: "NOTE: Trace amplitude dynamically reacts to real-time CPU load."
                                wrapMode: Text.WordWrap
                                color: win.cInk; opacity: 0.65; font.family: win.fMono; font.pixelSize: 10
                            }
                        }
                    }
                }

                // ── TAB 3: Interactive 13-Layer Archive ──────────────────────
                RowLayout {
                    anchors.fill: parent
                    spacing: 14
                    visible: win.activeTab === 3

                    ListView {
                        Layout.preferredWidth: 340
                        Layout.fillHeight: true
                        model: win.layerCatalog
                        clip: true
                        spacing: 5

                        delegate: Rectangle {
                            required property int index
                            required property var modelData
                            readonly property bool sel: index === win.selectedArchive
                            readonly property bool active: modelData.id === win.info.id
                            width: ListView.view.width
                            height: 40
                            color: sel ? Qt.rgba(win.cInk.r, win.cInk.g, win.cInk.b, 0.18) : Qt.rgba(0, 0, 0, 0.50)
                            border.width: 1
                            border.color: active ? win.cYellow : (sel ? win.cInk : Qt.rgba(win.cInk.r, win.cInk.g, win.cInk.b, 0.22))

                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10; spacing: 8
                                Rectangle { width: 10; height: 10; color: modelData.accent || "#8bc8d6" }
                                Text { text: ("0" + modelData.num).slice(-2); color: win.cYellow; font.family: win.fSilk; font.pixelSize: 9 }
                                Text { text: modelData.title; color: win.cText; font.family: win.fMono; font.pixelSize: 12; Layout.fillWidth: true; elide: Text.ElideRight }
                                Text { visible: active; text: "LIVE"; color: win.cGreen; font.family: win.fSilk; font.pixelSize: 8 }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: { win.selectedArchive = index; win.playSfx("click"); }
                            }
                        }
                    }

                    Rectangle {
                        id: archiveDetail
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        color: Qt.rgba(0, 0, 0, 0.62)
                        border.width: 1
                        border.color: win.cInk

                        readonly property var item: win.layerCatalog[win.selectedArchive] || null

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 24
                            spacing: 12
                            visible: archiveDetail.item !== null

                            Text {
                                text: archiveDetail.item ? ("TACHIBANA ARCHIVE // FILE " + ("0" + archiveDetail.item.num).slice(-2)) : ""
                                color: win.cAccent; font.family: win.fSilk; font.pixelSize: 9; font.letterSpacing: 1.0
                            }
                            Text {
                                text: archiveDetail.item ? archiveDetail.item.label : ""
                                color: win.cText; font.family: win.fPixel; font.bold: true; font.pixelSize: 32
                            }
                            Row {
                                spacing: 8
                                visible: archiveDetail.item !== null
                                Rectangle { width: 28; height: 10; color: archiveDetail.item ? archiveDetail.item.accent : "#8bc8d6" }
                                Rectangle { width: 28; height: 10; color: archiveDetail.item ? archiveDetail.item.pink : "#c88a96" }
                                Rectangle { width: 28; height: 10; color: archiveDetail.item ? archiveDetail.item.green : "#8ec0a4" }
                                Rectangle { width: 28; height: 10; color: archiveDetail.item ? archiveDetail.item.crust : "#050908"; border.width: 1; border.color: "#ffffff44" }
                            }
                            Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: win.cInk; opacity: 0.3 }
                            Text {
                                Layout.fillWidth: true
                                text: archiveDetail.item ? ("“" + archiveDetail.item.quote + "”") : ""
                                color: win.cYellow; font.family: win.fMono; font.pixelSize: 15; wrapMode: Text.WordWrap
                            }
                            Text {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                text: archiveDetail.item ? (win.archiveNotes[archiveDetail.item.id] || "No archive summary recorded.") : ""
                                color: win.cText; opacity: 0.85; font.family: win.fMono; font.pixelSize: 13; wrapMode: Text.WordWrap; lineHeight: 1.4
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 10
                                Rectangle {
                                    Layout.preferredWidth: 200; Layout.preferredHeight: 36
                                    color: lnkMa.containsMouse ? Qt.lighter(win.cInk, 1.15) : win.cInk
                                    Text { anchors.centerIn: parent; text: "[ LINK LAYER NOW ]"; color: win.cBg; font.family: win.fPixel; font.bold: true; font.pixelSize: 15 }
                                    MouseArea {
                                        id: lnkMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            if (!archiveDetail.item) return;
                                            Quickshell.execDetached(["lain-theme", "switch", archiveDetail.item.id]);
                                            refreshSplashTimer.restart();
                                            win.playSfx("notify");
                                        }
                                    }
                                }
                                Rectangle {
                                    Layout.preferredWidth: 160; Layout.preferredHeight: 36
                                    color: rndMa.containsMouse ? Qt.rgba(win.cAccent.r, win.cAccent.g, win.cAccent.b, 0.25) : "transparent"
                                    border.width: 1; border.color: win.cAccent
                                    Text { anchors.centerIn: parent; text: "RANDOM LAYER"; color: win.cAccent; font.family: win.fSilk; font.pixelSize: 9 }
                                    MouseArea {
                                        id: rndMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            Quickshell.execDetached(["lain-theme", "random"]);
                                            refreshSplashTimer.restart();
                                            win.playSfx("notify");
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // ── TAB 4: Interactive NAVI Command Shell ────────────────────
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 10
                    visible: win.activeTab === 4

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        color: Qt.rgba(0, 0, 0, 0.72)
                        border.width: 1
                        border.color: win.cInk
                        clip: true

                        ListView {
                            id: logView
                            anchors.fill: parent
                            anchors.margins: 14
                            model: win.cmdLog
                            onCountChanged: positionViewAtEnd()
                            delegate: Text {
                                required property string modelData
                                width: logView.width
                                text: modelData
                                color: modelData.indexOf("navi@wired") === 0 ? win.cYellow : (modelData.indexOf("ERR:") !== -1 ? win.cAccent : win.cGreen)
                                font.family: win.fMono
                                font.pixelSize: 13
                                wrapMode: Text.WrapAnywhere
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        color: Qt.rgba(0, 0, 0, 0.84)
                        border.width: 1
                        border.color: win.cAccent

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 8

                            Text { text: "navi@wired:~$"; color: win.cYellow; font.family: win.fMono; font.pixelSize: 13 }
                            TextInput {
                                id: cmdInput
                                Layout.fillWidth: true
                                color: win.cText
                                selectionColor: win.cAccent
                                selectedTextColor: win.cBg
                                font.family: win.fMono
                                font.pixelSize: 13
                                clip: true
                                onAccepted: {
                                    win.runCmd(text);
                                    text = "";
                                }
                                Keys.onPressed: (event) => {
                                    if (event.key === Qt.Key_Escape) {
                                        Qt.quit();
                                        event.accepted = true;
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // ── Bottom Status Footer ─────────────────────────────────────────
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 28
                color: Qt.rgba(0, 0, 0, 0.55)
                Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; height: 1; color: win.cInk; opacity: 0.25 }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    Text { text: "close the world . open the nExt"; color: win.cYellow; font.family: win.fPixel; font.bold: true; font.pixelSize: 13 }
                    Item { Layout.fillWidth: true }
                    Text { text: "KEYS: [1-5] TABS  |  [ESC] CLOSE  |  ©1998 TACHIBANA LABS"; color: win.cInk; opacity: 0.6; font.family: win.fSilk; font.pixelSize: 8 }
                }
            }
        }
    }
}
