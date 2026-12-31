import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

Scope {
    id: picker

    property var layers: []
    property int selected: 0
    property bool applying: false
    property string currentId: ""
    readonly property bool ready: layers.length > 0 && selected >= 0 && selected < layers.length
    function previewUrl(p) {
        if (!p) return "";
        if (p.indexOf("file:") === 0) return p;
        if (p.charAt(0) === "/") return "file://" + p;
        return "file://" + Quickshell.env("HOME") + "/.local/share/lain-themes/" + p;
    }

    readonly property var cur: ready ? layers[selected] : ({})
    readonly property string accent: ready ? (layers[selected].accent || "#8bc8d6") : "#8bc8d6"
    readonly property color cInk: cur.text ? cur.text : "#e8f4f5"
    readonly property color cSub: cur.subtext0 ? cur.subtext0 : "#a8c4c8"
    readonly property color cPink: cur.pink ? cur.pink : "#c88a96"
    readonly property color cYellow: cur.yellow ? cur.yellow : "#d8c89e"
    readonly property color cGreen: cur.green ? cur.green : "#8fbfa8"
    readonly property color cRed: cur.red ? cur.red : "#cf7d7d"
    readonly property color cCrust: cur.crust ? cur.crust : "#04090b"
    readonly property color cBase: cur.base ? cur.base : "#0d1416"
    readonly property color cSurface0: cur.surface0 ? cur.surface0 : "#162124"
    readonly property color cSurface1: cur.surface1 ? cur.surface1 : "#1f2f33"
    readonly property color cOverlay0: cur.overlay0 ? cur.overlay0 : "#628d94"
    readonly property color cOverlay1: cur.overlay1 ? cur.overlay1 : "#729aa0"

    function move(delta) {
        if (layers.length === 0) return;
        selected = (selected + delta + layers.length) % layers.length;
        sfx.running = false;
        sfx.running = true;
    }
    function select(i) {
        if (i < 0 || i >= layers.length) return;
        if (i === selected) return;
        selected = i;
    }
    function apply() {
        if (applying || layers.length === 0) return;
        applying = true;
        let id = layers[selected].id;
        applySfx.running = false;
        applySfx.running = true;
        applyTimer.idToApply = id;
        applyTimer.restart();
    }

    Process {
        id: stateProc
        command: ["cat", Quickshell.env("HOME") + "/.local/state/serpantinum/lain-layer"]
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                let id = this.text.trim();
                picker.currentId = id;
                for (let i = 0; i < picker.layers.length; i++) {
                    if (picker.layers[i].id === id) { picker.selected = i; break; }
                }
            }
        }
    }
    FileView {
        id: layerData
        path: Quickshell.env("HOME") + "/.local/share/lain-themes/layers.json"
        onLoaded: {
            try {
                let parsed = JSON.parse(text());
                if (Array.isArray(parsed) && parsed.length > 0) {
                    picker.layers = parsed;
                    stateProc.running = true;
                }
            } catch (e) {}
        }
    }
    Process {
        id: sfx
        command: ["pw-play", "--volume=0.30", Quickshell.env("HOME") + "/.local/share/serpantinum/src/assets/sounds/lain/click.wav"]
        running: false
    }
    Process {
        id: applySfx
        command: ["pw-play", "--volume=0.55", Quickshell.env("HOME") + "/.local/share/serpantinum/src/assets/sounds/lain/notify.wav"]
        running: false
    }
    Timer {
        id: applyTimer
        interval: 280
        repeat: false
        property string idToApply: ""
        onTriggered: {
            if (idToApply !== "")
                Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/lain-theme", "switch", idToApply]);
            Qt.quit();
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win
            required property var modelData
            screen: modelData

            WlrLayershell.namespace: "lain-layers"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            WlrLayershell.exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            focusable: true
            color: picker.cCrust
            visible: true
            Behavior on color { ColorAnimation { duration: 140 } }

            function s(v) { return Math.round(v * Math.min(width / 1920, height / 1080)); }

            FocusScope {
                id: keyScope
                anchors.fill: parent
                focus: true
                Keys.onUpPressed: picker.move(-1)
                Keys.onDownPressed: picker.move(1)
                Keys.onLeftPressed: picker.move(-1)
                Keys.onRightPressed: picker.move(1)
                Keys.onReturnPressed: picker.apply()
                Keys.onEnterPressed: picker.apply()
                Keys.onEscapePressed: Qt.quit()
                Component.onCompleted: forceActiveFocus()

                WheelHandler {
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                    onWheel: (event) => picker.move(event.angleDelta.y > 0 ? -1 : 1)
                }

                // ── ambient backdrop: selected layer art, darkened ─────────────
                Image {
                    anchors.fill: parent
                    source: picker.ready ? picker.previewUrl(picker.layers[picker.selected].preview) : ""
                    fillMode: Image.PreserveAspectCrop
                    smooth: true
                    mipmap: true
                    asynchronous: true
                    opacity: 0.22
                    Behavior on opacity { NumberAnimation { duration: 160 } }
                }
                Rectangle { anchors.fill: parent; color: picker.cBase; opacity: 0.60 }

                // faint grid in the active layer accent
                Canvas {
                    id: grid
                    anchors.fill: parent
                    opacity: 0.06
                    onPaint: {
                        var ctx = getContext("2d");
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = picker.accent;
                        ctx.lineWidth = 1;
                        for (var x = 0; x < width; x += 32) { ctx.beginPath(); ctx.moveTo(x, 0); ctx.lineTo(x, height); ctx.stroke(); }
                        for (var y = 0; y < height; y += 32) { ctx.beginPath(); ctx.moveTo(0, y); ctx.lineTo(width, y); ctx.stroke(); }
                    }
                    onWidthChanged: requestPaint()
                    onHeightChanged: requestPaint()
                }
                Connections {
                    target: picker
                    function onAccentChanged() { grid.requestPaint(); }
                }

                // old CRT scanlines, tinted to the selected layer
                Column {
                    anchors.fill: parent
                    opacity: 0.13
                    spacing: 3
                    Repeater {
                        model: Math.ceil(parent.height / 4)
                        Rectangle { width: win.width; height: 1; color: picker.accent }
                    }
                }
                // soft phosphor haze behind the deck
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width * 0.62
                    height: parent.height * 0.62
                    opacity: 0.05
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: "transparent" }
                        GradientStop { position: 0.5; color: picker.cPink }
                        GradientStop { position: 1.0; color: "transparent" }
                    }
                }

                // ── header ────────────────────────────────────────────────────
                Item {
                    id: header
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.topMargin: win.s(20)
                    height: win.s(86)

                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: win.s(44)
                        anchors.top: parent.top
                        anchors.topMargin: win.s(10)
                        width: win.s(4)
                        height: win.s(46)
                        color: picker.accent
                    }
                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: win.s(60)
                        anchors.top: parent.top
                        anchors.topMargin: win.s(8)
                        text: "NAVI // LAYER STACK"
                        color: picker.accent
                        font.family: "Departure Mono"
                        font.pixelSize: win.s(14)
                        font.letterSpacing: 3
                    }
                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: win.s(60)
                        anchors.top: parent.top
                        anchors.topMargin: win.s(28)
                        text: "SERIAL EXPERIMENTS LAIN  //  13 LAYERS  //  PRESENT DAY . PRESENT TIME"
                        color: picker.cYellow
                        font.family: "Departure Mono"
                        font.pixelSize: win.s(11)
                        font.letterSpacing: 2
                        opacity: 0.8
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.top
                        anchors.topMargin: win.s(2)
                        text: "SELECT LAYER"
                        color: picker.cInk
                        font.family: "Pixelify Sans"; font.weight: Font.Bold
                        font.pixelSize: win.s(50)
                        font.letterSpacing: 4
                    }
                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: win.s(44)
                        anchors.top: parent.top
                        anchors.topMargin: win.s(12)
                        text: "[UP/DOWN] BROWSE   [ENTER] APPLY   [ESC] EXIT"
                        color: picker.cSub
                        font.family: "Departure Mono"
                        font.pixelSize: win.s(12)
                        font.letterSpacing: 1
                    }
                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: win.s(44)
                        anchors.rightMargin: win.s(44)
                        anchors.bottom: parent.bottom
                        height: 1
                        color: Qt.alpha(picker.accent, 0.38)
                    }
                }

                // ── left layer list ───────────────────────────────────────────
                Column {
                    id: layerList
                    anchors.left: parent.left
                    anchors.leftMargin: win.s(44)
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: win.s(16)
                    spacing: win.s(4)

                    Repeater {
                        model: picker.layers
                        delegate: Rectangle {
                            id: row
                            required property var modelData
                            required property int index
                            readonly property bool active: index === picker.selected
                            readonly property bool current: modelData.id === picker.currentId
                            readonly property color acc: modelData.accent || "#8bc8d6"

                            width: win.s(372)
                            height: win.s(38)
                            radius: 0
                            color: active ? Qt.alpha(row.acc, 0.16) : (rowHover.containsMouse ? Qt.alpha(row.acc, 0.08) : "transparent")
                            Behavior on color { ColorAnimation { duration: 120 } }
                            border.width: active ? 1 : 0
                            border.color: acc

                            Rectangle {
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                width: win.s(4)
                                color: row.active ? row.acc : (row.current ? picker.cGreen : "transparent")
                            }
                            Text {
                                anchors.left: parent.left
                                anchors.leftMargin: win.s(14)
                                anchors.verticalCenter: parent.verticalCenter
                                text: ("0" + modelData.num).slice(-2)
                                color: row.active ? row.acc : picker.cOverlay1
                                font.family: "Departure Mono"
                                font.pixelSize: win.s(14)
                                font.bold: row.active
                            }
                            Text {
                                anchors.left: parent.left
                                anchors.leftMargin: win.s(48)
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.title
                                color: row.active ? picker.cInk : picker.cSub
                                font.family: "Departure Mono"
                                font.pixelSize: win.s(13)
                                font.letterSpacing: 1.5
                                font.bold: row.active
                            }
                            Row {
                                anchors.right: parent.right
                                anchors.rightMargin: win.s(10)
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: win.s(4)
                                Rectangle { width: win.s(6); height: win.s(6); color: modelData.accent || "#8bc8d6"; opacity: row.active ? 1.0 : 0.55 }
                                Rectangle { width: win.s(6); height: win.s(6); color: modelData.pink || "#c88a96"; opacity: row.active ? 1.0 : 0.55 }
                                Rectangle { width: win.s(6); height: win.s(6); color: modelData.green || "#8fbfa8"; opacity: row.active ? 1.0 : 0.55 }
                            }
                            MouseArea {
                                id: rowHover
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: picker.select(index)
                                onClicked: picker.select(index)
                                onDoubleClicked: { picker.select(index); picker.apply(); }
                            }
                        }
                    }
                }

                // ── stacked anime-style layer deck ────────────────────────────
                Item {
                    id: deck
                    anchors.left: parent.left
                    anchors.leftMargin: win.s(440)
                    anchors.right: parent.right
                    anchors.rightMargin: win.s(36)
                    anchors.top: parent.top
                    anchors.topMargin: win.s(132)
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: win.s(96)

                    readonly property real cardW: win.s(720)
                    readonly property real cardH: win.s(405)

                    Repeater {
                        model: picker.layers
                        delegate: Item {
                            id: outer
                            required property var modelData
                            required property int index
                            readonly property int d: index - picker.selected
                            readonly property int ad: Math.abs(d)
                            readonly property bool isActive: d === 0
                            readonly property bool isCurrent: modelData.id === picker.currentId
                            readonly property color acc: modelData.accent || "#8bc8d6"
                            readonly property real cardScale: isActive ? 1.0 : (ad === 1 ? 0.86 : (ad === 2 ? 0.76 : 0.68))
                            readonly property real xOffset: isActive ? 0 : Math.sign(d) * win.s(ad === 1 ? 210 : (ad === 2 ? 370 : 490))
                            readonly property real yOffset: isActive ? 0 : win.s(ad === 1 ? 14 : (ad === 2 ? 28 : 40))

                            visible: ad <= 3
                            width: deck.cardW
                            height: deck.cardH
                            x: deck.width / 2 - width / 2 + xOffset
                            y: deck.height / 2 - height / 2 + yOffset - (isActive ? win.s(8) : 0)
                            z: 100 - ad
                            scale: cardScale
                            rotation: isActive ? 0 : d * 2.8
                            opacity: isActive ? 1.0 : (ad === 1 ? 0.92 : (ad === 2 ? 0.82 : 0.72))
                            transformOrigin: Item.Center

                            Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                            Behavior on y { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                            Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                            Behavior on rotation { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                            Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

                            // layer-tinted halo behind the active card
                            Rectangle {
                                anchors.fill: card
                                anchors.margins: -win.s(7)
                                color: "transparent"
                                border.width: 1
                                border.color: Qt.alpha(outer.acc, outer.isActive ? 0.42 : 0.0)
                                opacity: outer.isActive ? 1.0 : 0.0
                                Behavior on opacity { NumberAnimation { duration: 160 } }
                            }

                            Rectangle {
                                id: card
                                anchors.fill: parent
                                color: picker.cCrust
                                border.width: outer.isActive ? 2 : 1
                                border.color: outer.acc
                                clip: true
                                antialiasing: true
                                Behavior on border.color { ColorAnimation { duration: 140 } }

                                Image {
                                    anchors.fill: parent
                                    source: picker.previewUrl(outer.modelData.preview)
                                    fillMode: Image.PreserveAspectCrop
                                    smooth: true
                                    mipmap: true
                                    asynchronous: true
                                    opacity: 1.0
                                }
                                // subtle CRT scanline / phosphor film on the card
                                Image {
                                    anchors.fill: parent
                                    source: "file://" + Quickshell.env("HOME") + "/.local/share/lain-themes/terminal-scanline.png"
                                    fillMode: Image.Tile
                                    smooth: false
                                    opacity: outer.isActive ? 0.26 : 0.14
                                }
                                Rectangle {
                                    visible: outer.isActive
                                    anchors.fill: parent
                                    color: Qt.alpha(outer.acc, 0.05)
                                }
                                // active card: calibration corner ticks
                                Item {
                                    visible: outer.isActive
                                    anchors.fill: parent
                                    anchors.margins: win.s(10)
                                    Rectangle { anchors.top: parent.top; anchors.left: parent.left; width: win.s(18); height: 1; color: picker.cYellow; opacity: 0.8 }
                                    Rectangle { anchors.top: parent.top; anchors.left: parent.left; width: 1; height: win.s(18); color: picker.cYellow; opacity: 0.8 }
                                    Rectangle { anchors.top: parent.top; anchors.right: parent.right; width: win.s(18); height: 1; color: outer.acc; opacity: 0.8 }
                                    Rectangle { anchors.top: parent.top; anchors.right: parent.right; width: 1; height: win.s(18); color: outer.acc; opacity: 0.8 }
                                    Rectangle { anchors.bottom: parent.bottom; anchors.left: parent.left; width: win.s(18); height: 1; color: outer.acc; opacity: 0.8 }
                                    Rectangle { anchors.bottom: parent.bottom; anchors.left: parent.left; width: 1; height: win.s(18); color: outer.acc; opacity: 0.8 }
                                    Rectangle { anchors.bottom: parent.bottom; anchors.right: parent.right; width: win.s(18); height: 1; color: picker.cYellow; opacity: 0.8 }
                                    Rectangle { anchors.bottom: parent.bottom; anchors.right: parent.right; width: 1; height: win.s(18); color: picker.cYellow; opacity: 0.8 }
                                }

                                // readability gradients on the active card only
                                Rectangle {
                                    visible: outer.isActive
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.top: parent.top
                                    height: parent.height * 0.40
                                    gradient: Gradient {
                                        GradientStop { position: 0.0; color: Qt.rgba(0.0196, 0.0431, 0.0510, 0.88) }
                                        GradientStop { position: 0.55; color: Qt.rgba(0.0196, 0.0431, 0.0510, 0.42) }
                                        GradientStop { position: 1.0; color: Qt.rgba(0.0196, 0.0431, 0.0510, 0.0) }
                                    }
                                }
                                Rectangle {
                                    visible: outer.isActive
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom
                                    height: parent.height * 0.30
                                    gradient: Gradient {
                                        GradientStop { position: 0.0; color: Qt.rgba(0.0196, 0.0431, 0.0510, 0.0) }
                                        GradientStop { position: 1.0; color: Qt.rgba(0.0196, 0.0431, 0.0510, 0.92) }
                                    }
                                }

                                // active card: full layer identity
                                Column {
                                    visible: outer.isActive
                                    anchors.left: parent.left
                                    anchors.leftMargin: win.s(24)
                                    anchors.top: parent.top
                                    anchors.topMargin: win.s(14)
                                    spacing: 0
                                    Text {
                                        text: "LAYER:" + ("0" + outer.modelData.num).slice(-2)
                                        color: outer.acc
                                        font.family: "Pixelify Sans"; font.weight: Font.Bold
                                        font.pixelSize: win.s(60)
                                        font.letterSpacing: 1
                                    }
                                    Text {
                                        text: outer.modelData.title
                                        color: picker.cInk
                                        font.family: "Departure Mono"
                                        font.pixelSize: win.s(17)
                                        font.letterSpacing: 3
                                    }
                                    Text {
                                        text: outer.modelData.quote || ""
                                        color: outer.modelData.pink || picker.cPink
                                        font.family: "Pixelify Sans"; font.weight: Font.Bold
                                        font.pixelSize: win.s(25)
                                        wrapMode: Text.Wrap
                                        width: win.s(540)
                                        lineHeight: 0.95
                                        topPadding: win.s(4)
                                    }
                                }

                                // active card: footer strip (quote2 + palette swatches)
                                Rectangle {
                                    visible: outer.isActive
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom
                                    height: win.s(42)
                                    color: Qt.alpha(picker.cCrust, 0.90)
                                    border.color: Qt.alpha(outer.acc, 0.35)
                                    border.width: 1

                                    Text {
                                        anchors.left: parent.left
                                        anchors.leftMargin: win.s(20)
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: outer.modelData.quote2 || ""
                                        color: outer.modelData.yellow || picker.cYellow
                                        font.family: "Departure Mono"
                                        font.pixelSize: win.s(12)
                                        font.letterSpacing: 1.5
                                    }
                                    Row {
                                        anchors.right: parent.right
                                        anchors.rightMargin: win.s(16)
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: win.s(5)
                                        Rectangle { width: win.s(12); height: win.s(12); color: outer.modelData.crust || picker.cCrust; border.color: outer.acc; border.width: 1 }
                                        Rectangle { width: win.s(12); height: win.s(12); color: outer.modelData.accent || picker.accent }
                                        Rectangle { width: win.s(12); height: win.s(12); color: outer.modelData.pink || picker.cPink }
                                        Rectangle { width: win.s(12); height: win.s(12); color: outer.modelData.green || picker.cGreen }
                                        Rectangle { width: win.s(12); height: win.s(12); color: outer.modelData.yellow || picker.cYellow }
                                        Rectangle { width: win.s(12); height: win.s(12); color: outer.modelData.red || picker.cRed }
                                    }
                                }

                                // active card: NOW ACTIVE badge
                                Rectangle {
                                    visible: outer.isActive && outer.isCurrent
                                    anchors.right: parent.right
                                    anchors.top: parent.top
                                    anchors.margins: win.s(14)
                                    width: win.s(136)
                                    height: win.s(28)
                                    color: Qt.alpha(picker.cCrust, 0.88)
                                    border.color: picker.cGreen
                                    border.width: 1
                                    Rectangle {
                                        anchors.left: parent.left
                                        anchors.leftMargin: win.s(8)
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: win.s(7); height: win.s(7); radius: win.s(4)
                                        color: picker.cGreen
                                    }
                                    Text {
                                        anchors.centerIn: parent
                                        anchors.horizontalCenterOffset: win.s(5)
                                        text: "NOW ACTIVE"
                                        color: picker.cGreen
                                        font.family: "Departure Mono"
                                        font.pixelSize: win.s(11)
                                        font.letterSpacing: 2
                                    }
                                }

                                // neighbor cards: edge tab on the visible side
                                Rectangle {
                                    visible: !outer.isActive
                                    anchors.top: parent.top
                                    anchors.bottom: parent.bottom
                                    anchors.left: outer.d < 0 ? parent.left : undefined
                                    anchors.right: outer.d > 0 ? parent.right : undefined
                                    width: win.s(170)
                                    color: Qt.alpha(picker.cCrust, 0.66)

                                    Rectangle {
                                        width: win.s(3)
                                        height: parent.height
                                        color: outer.acc
                                        opacity: 0.9
                                        anchors.left: outer.d < 0 ? parent.left : undefined
                                        anchors.right: outer.d > 0 ? parent.right : undefined
                                    }
                                    Column {
                                        anchors.top: parent.top
                                        anchors.topMargin: win.s(20)
                                        anchors.left: outer.d < 0 ? parent.left : undefined
                                        anchors.right: outer.d > 0 ? parent.right : undefined
                                        anchors.leftMargin: win.s(18)
                                        anchors.rightMargin: win.s(14)
                                        spacing: win.s(2)
                                        Text {
                                            text: ("0" + outer.modelData.num).slice(-2)
                                            color: outer.acc
                                            font.family: "Pixelify Sans"; font.weight: Font.Bold
                                            font.pixelSize: win.s(58)
                                            font.letterSpacing: 1
                                        }
                                        Text {
                                            text: "LAYER"
                                            color: picker.cSub
                                            font.family: "Departure Mono"
                                            font.pixelSize: win.s(11)
                                            font.letterSpacing: 2.5
                                        }
                                        Text {
                                            text: outer.modelData.title
                                            color: picker.cInk
                                            font.family: "Departure Mono"
                                            font.pixelSize: win.s(12)
                                            font.letterSpacing: 1.5
                                            wrapMode: Text.Wrap
                                            width: win.s(132)
                                        }
                                        Rectangle {
                                            visible: outer.isCurrent
                                            width: win.s(48)
                                            height: win.s(18)
                                            color: Qt.alpha(picker.cCrust, 0.88)
                                            border.color: picker.cGreen
                                            border.width: 1
                                            Text {
                                                anchors.centerIn: parent
                                                text: "NOW"
                                                color: picker.cGreen
                                                font.family: "Departure Mono"
                                                font.pixelSize: win.s(9)
                                                font.letterSpacing: 1.5
                                            }
                                        }
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: { if (!outer.isActive) picker.select(outer.index); }
                                    onDoubleClicked: { picker.select(outer.index); picker.apply(); }
                                }
                            }
                        }
                    }
                }

                // ── bottom status bar ─────────────────────────────────────────
                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: win.s(52)
                    color: Qt.alpha(picker.cCrust, 0.90)
                    border.color: Qt.alpha(picker.accent, 0.35)
                    border.width: 1

                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: win.s(44)
                        anchors.verticalCenter: parent.verticalCenter
                        width: win.s(10)
                        height: win.s(10)
                        radius: 5
                        color: picker.cGreen
                    }
                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: win.s(64)
                        anchors.verticalCenter: parent.verticalCenter
                        text: picker.ready ? ("CONNECTED  //  " + picker.layers[picker.selected].label + "  //  " + picker.layers[picker.selected].quote) : "LOADING LAYERS..."
                        color: picker.ready ? picker.accent : "#8bc8d6"
                        Behavior on color { ColorAnimation { duration: 120 } }
                        font.family: "Departure Mono"
                        font.pixelSize: win.s(13)
                        font.letterSpacing: 1
                    }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: win.s(5)
                        Repeater {
                            model: picker.layers.length
                            delegate: Rectangle {
                                required property int index
                                width: win.s(22)
                                height: win.s(5)
                                color: index === picker.selected ? picker.accent : (picker.layers[index] && picker.layers[index].id === picker.currentId ? picker.cGreen : picker.cSurface1)
                                Behavior on color { ColorAnimation { duration: 120 } }
                            }
                        }
                    }
                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: win.s(44)
                        anchors.verticalCenter: parent.verticalCenter
                        text: "PROTOCOL 7  //  " + (picker.ready ? ("0" + (picker.selected + 1)).slice(-2) + " / 13" : "-- / 13")
                        color: picker.cYellow
                        font.family: "Departure Mono"
                        font.pixelSize: win.s(12)
                        font.letterSpacing: 1.5
                    }
                }
            }
        }
    }
}
