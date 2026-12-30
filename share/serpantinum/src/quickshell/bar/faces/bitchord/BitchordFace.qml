import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import QtQuick.Controls
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Mpris
import "../../../reusables"
import "../../../"

/*
 * BitChord pill for the serpantinum bar.
 *
 * - Idle (BitChord closed or nothing loaded): a compact BitChord icon shortcut.
 * - Track loaded: expands to artwork/logo, scrolling title, artist or
 *   position/duration, and previous/play-pause/next controls.
 *
 * Left click opens/toggles the BitChord window through the desktop launcher CLI,
 * right click toggles playback. Transport buttons talk to BitChord's MPRIS player
 * directly so they stay instant, and fall back to the launcher CLI when needed.
 */
Item {
    id: root

    property var module: null
    property var widget: module

    property string orientation: (activeTarget && activeTarget.orientation !== undefined) ? activeTarget.orientation : "horizontal"
    readonly property bool isVertical: orientation === "vertical"

    readonly property var activeTarget: widget || module
    readonly property bool isCompact: activeTarget ? activeTarget.isCompact : false
    readonly property var barWindow: activeTarget ? activeTarget.barWindow : null
    readonly property bool isPreview: activeTarget ? Boolean(activeTarget.isPreview) : false
    readonly property bool isRightBar: module ? module.isRightBar : (barWindow ? (barWindow.barPosition === "right") : false)
    readonly property real barOpacity: ThemeBackend.elementOpacity

    property int configRevision: 0

    Connections {
        target: (typeof Config !== "undefined") ? Config : null
        function onSettingsLoaded() { root.configRevision++; }
        function onRawSettingsChanged() { root.configRevision++; }
    }

    function readBool(widgetKey, configKey, fallback) {
        if (widget && widget !== root && widget[widgetKey] !== undefined) return Boolean(widget[widgetKey]);
        if (module && module[widgetKey] !== undefined) return Boolean(module[widgetKey]);
        let dummy = configRevision;
        if (typeof Config !== "undefined" && Config.rawSettings && Config.rawSettings.bar) {
            let bs = Config.rawSettings.bar;
            if (bs[configKey] !== undefined) return Boolean(bs[configKey]);
        }
        return fallback;
    }

    function readValue(widgetKey, configKey, fallback) {
        if (widget && widget !== root && widget[widgetKey] !== undefined) return widget[widgetKey];
        if (module && module[widgetKey] !== undefined) return module[widgetKey];
        let dummy = configRevision;
        if (typeof Config !== "undefined" && Config.rawSettings && Config.rawSettings.bar) {
            let bs = Config.rawSettings.bar;
            if (bs[configKey] !== undefined) return bs[configKey];
        }
        return fallback;
    }

    readonly property bool showControls: readBool("bitchordShowControls", "bitchordShowControls", true)
    readonly property bool showIcon: isVertical
        ? (readBool("bitchordShowIcon", "bitchordShowIcon", true) || !showControls)
        : readBool("bitchordShowIcon", "bitchordShowIcon", true)
    readonly property string infoMode: String(readValue("bitchordInfoMode", "bitchordInfoMode", readValue("mediaInfoMode", "mediaInfoMode", "duration")))
    readonly property real configuredWidthRaw: Number(readValue("bitchordWidth", "bitchordWidth", readValue("mediaWidth", "mediaWidth", 154)))
    readonly property real configuredWidth: isNaN(configuredWidthRaw) || configuredWidthRaw <= 0 ? 154 : configuredWidthRaw

    function sc(v) {
        if (barWindow && typeof barWindow.cs === "function") return barWindow.cs(v);
        if (barWindow && typeof barWindow.s === "function") return barWindow.s(v);
        return v;
    }

    // ---------- BitChord MPRIS player discovery ----------

    readonly property var mprisPlayers: (typeof Mpris !== "undefined" && Mpris.players && Mpris.players.values) ? Mpris.players.values : []

    // Reading every field in a binding makes QML re-evaluate when the player list or
    // any player property changes (add/remove, metadata, playback state, art, ...).
    function playerBusName(p) {
        if (!p) return "";
        return String(p.dbusName || p.busName || "");
    }

    readonly property var playerWatch: {
        let vals = (typeof Mpris !== "undefined" && Mpris.players && Mpris.players.values) ? Mpris.players.values : [];
        let states = [];
        for (let i = 0; i < vals.length; i++) {
            let p = vals[i];
            if (!p) continue;
            states.push(
                p.dbusName || p.busName || "",
                p.identity || "",
                p.desktopEntry || "",
                p.isPlaying,
                p.playbackState,
                p.trackTitle || "",
                p.trackArtist || "",
                p.trackArtUrl || "",
                p.canControl,
                p.canGoNext,
                p.canGoPrevious,
                p.canTogglePlaying,
                p.length
            );
        }
        return states;
    }

    function isBitChordPlayer(p) {
        if (!p) return false;
        let bus = playerBusName(p).toLowerCase();
        let identity = String(p.identity || "").toLowerCase();
        let entry = String(p.desktopEntry || "").toLowerCase();
        return bus === "org.mpris.mediaplayer2.bitchord"
            || bus.indexOf("bitchord") !== -1
            || entry.indexOf("bitchord") !== -1
            || identity === "bitchord";
    }

    readonly property var player: {
        let _ = playerWatch;
        let vals = mprisPlayers;
        for (let i = 0; i < vals.length; i++) {
            if (isBitChordPlayer(vals[i])) return vals[i];
        }
        return null;
    }

    readonly property bool hasPlayer: player !== null
    readonly property string trackTitle: {
        let _ = playerWatch;
        return (hasPlayer && player.trackTitle) ? String(player.trackTitle) : "";
    }
    readonly property string trackArtist: {
        let _ = playerWatch;
        return (hasPlayer && player.trackArtist) ? String(player.trackArtist) : "";
    }
    readonly property bool hasTrack: hasPlayer && trackTitle !== ""
    readonly property bool isPlaying: {
        let _ = playerWatch;
        if (!hasPlayer) return false;
        return player.playbackState === MprisPlaybackState.Playing || player.isPlaying === true;
    }
    readonly property real trackLength: {
        let _ = playerWatch;
        if (!hasPlayer) return 0;
        let len = Number(player.length || 0);
        return isNaN(len) || len < 0 ? 0 : len;
    }
    readonly property string rawArtUrl: {
        let _ = playerWatch;
        if (!hasPlayer) return "";
        if (player.trackArtUrl) return String(player.trackArtUrl);
        let meta = player.metadata;
        if (meta) {
            if (meta["mpris:artUrl"]) return String(meta["mpris:artUrl"]);
            if (meta["artUrl"]) return String(meta["artUrl"]);
        }
        return "";
    }
    readonly property string artUrl: {
        if (!hasTrack || !rawArtUrl) return "";
        if (rawArtUrl.startsWith("file://") || rawArtUrl.startsWith("http")) return rawArtUrl;
        return "file://" + rawArtUrl;
    }
    readonly property bool hasArt: !isPreview && hasTrack && artUrl !== ""

    readonly property string logoUrl: {
        let home = (typeof Caching !== "undefined" && Caching.home) ? Caching.home : "";
        if (!home) return "";
        return "file://" + home + "/.local/share/icons/hicolor/256x256/apps/bitchord-desktop-revived.png";
    }

    // ---------- Position clock ----------

    property real livePosition: 0

    function syncPosition() {
        if (!root.player) {
            root.livePosition = 0;
            return;
        }
        let p = Number(root.player.position || 0);
        root.livePosition = (isNaN(p) || p < 0) ? 0 : p;
    }

    onPlayerChanged: syncPosition()
    onHasTrackChanged: if (!root.hasTrack) root.livePosition = 0

    Connections {
        target: root.player
        function onPositionChanged() { root.syncPosition(); }
        function onPlaybackStateChanged() { root.syncPosition(); }
        function onPostTrackChanged() { root.syncPosition(); }
        function onMetadataChanged() { root.syncPosition(); }
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.visible && root.isPlaying
        onTriggered: {
            if (root.player) {
                root.player.positionChanged();
                root.syncPosition();
            }
        }
    }

    // ---------- Actions ----------

    function runCli(flag) {
        Quickshell.execDetached(["bitchord-desktop-revived", flag]);
    }

    function toggleWindow() {
        if (root.isPreview) return;
        root.runCli("--toggle");
    }

    function togglePlayback() {
        if (root.isPreview) return;
        if (root.player && root.player.canTogglePlaying) {
            root.player.togglePlaying();
        } else {
            root.runCli("--play-pause");
        }
    }

    function controlPrevious() {
        if (root.isPreview) return;
        if (root.player && root.player.canGoPrevious) root.player.previous();
        else root.runCli("--previous");
    }

    function controlPlayPause() {
        if (root.isPreview) return;
        if (root.player && root.player.canTogglePlaying) root.player.togglePlaying();
        else root.runCli("--play-pause");
    }

    function controlNext() {
        if (root.isPreview) return;
        if (root.player && root.player.canGoNext) root.player.next();
        else root.runCli("--next");
    }

    // ---------- Sizing ----------

    readonly property real sidePadding: sc(isCompact ? 6 : 8)
    readonly property real innerSpacing: sc(isCompact ? 6 : 8)
    readonly property real btnSpacing: sc(isCompact ? 3 : 4)
    readonly property real infoGap: sc(isCompact ? 8 : 10)
    readonly property real thumbSize: sc(isCompact ? 26 : 28)
    readonly property real colWidth: sc(configuredWidth - (isCompact ? 4 : 0))
    readonly property real btnSize: sc(isCompact ? 28 : 30)

    readonly property real baseHeight: {
        let h = sc(isCompact ? 8 : 9);
        if (showIcon || !hasTrack) h += thumbSize;
        if ((showIcon || !hasTrack) && showControls && hasTrack) h += sc(isCompact ? 4 : 5);
        if (showControls && hasTrack) {
            h += sc(isCompact ? 24 : 26) + sc(isCompact ? 3 : 4)
               + sc(isCompact ? 26 : 28) + sc(isCompact ? 3 : 4)
               + sc(isCompact ? 24 : 26);
        }
        return h;
    }

    property real targetLength: {
        if (module && !module.moduleActive) return 0;
        let expanded = root.isPreview || root.hasTrack;
        if (root.isVertical) {
            if (!expanded) return root.sc(8) * 2 + root.thumbSize;
            return root.baseHeight;
        }
        if (!expanded) return root.sidePadding * 2 + root.thumbSize;
        let iconW = 0;
        if (root.showIcon) iconW = root.thumbSize + root.infoGap;
        let btnW = 0;
        if (root.showControls) btnW = root.btnSize * 3 + root.btnSpacing * 2 + root.innerSpacing;
        return iconW + root.colWidth + btnW + root.sidePadding * 2;
    }

    implicitWidth: isVertical ? (isPreview ? sc(56) : (activeTarget ? activeTarget.width : 0)) : targetLength
    implicitHeight: isVertical ? targetLength : sc(isCompact ? 40 : 44)

    // ---------- Display helpers ----------

    function formatTime(sec) {
        sec = Math.max(0, Math.floor(sec || 0));
        let h = Math.floor(sec / 3600);
        let m = Math.floor((sec % 3600) / 60);
        let s = sec % 60;
        let mm = (m < 10 ? "0" : "") + m;
        let ss = (s < 10 ? "0" : "") + s;
        return h > 0 ? (h + ":" + mm + ":" + ss) : (mm + ":" + ss);
    }

    readonly property string titleText: {
        if (root.isPreview) {
            return typeof I18n !== "undefined" ? I18n.t("guide.bar.media.preview.title", "Song title") : "Song title";
        }
        return root.hasTrack ? root.trackTitle : "";
    }

    readonly property string secondaryText: {
        if (root.isPreview) {
            if (root.infoMode === "author") {
                return typeof I18n !== "undefined" ? I18n.t("guide.bar.media.preview.author", "Song artist") : "Song artist";
            }
            return "01:24 / 03:42";
        }
        if (!root.hasTrack) return "";
        if (root.infoMode === "author") {
            return root.trackArtist !== "" ? root.trackArtist : "BitChord";
        }
        if (root.trackLength > 0) {
            return root.formatTime(root.livePosition) + " / " + root.formatTime(root.trackLength);
        }
        return root.trackArtist !== "" ? root.trackArtist : "BitChord";
    }

    readonly property bool expanded: isPreview || hasTrack

    // ---------- Shared chrome ----------

    Rectangle {
        anchors.fill: parent
        radius: ThemeBackend.borderRadius
        color: ThemeBackend.surface1
        opacity: (!root.isPreview && pillMouse.containsMouse) ? 0.35 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
    }

    MouseArea {
        id: pillMouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: (mouse) => {
            if (root.isPreview) return;
            if (mouse.button === Qt.RightButton) root.togglePlayback();
            else root.toggleWindow();
        }
    }

    Loader {
        anchors.fill: parent
        sourceComponent: root.isVertical ? verticalBody : horizontalBody
    }

    Component {
        id: horizontalBody

        Item {
            Item {
                id: layoutContainer
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: root.sidePadding
                anchors.right: parent.right
                anchors.rightMargin: root.sidePadding
                height: parent.height
                clip: true

                Row {
                    id: innerLayout
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: root.innerSpacing

                    Row {
                        id: identityRow
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: root.infoGap

                        Rectangle {
                            id: thumbBox
                            visible: root.showIcon || !root.expanded
                            width: root.thumbSize
                            height: root.thumbSize
                            radius: root.sc(root.isCompact ? 9 : 10)
                            color: thumbGlass.active ? "transparent" : (root.isCompact ? Qt.lighter(ThemeBackend.surface1, 1.1) : ThemeBackend.surface1)
                            border.width: thumbGlass.active && !root.isPlaying ? 0 : 1
                            border.color: root.isPlaying
                                ? ThemeBackend.mauve
                                : (root.hasPlayer ? ThemeBackend.overlay0 : (root.isCompact ? ThemeBackend.surface2 : ThemeBackend.surface1))
                            clip: !thumbGlass.active
                            anchors.verticalCenter: parent.verticalCenter

                            GlassFill {
                                id: thumbGlass
                                anchors.fill: parent
                                radius: parent.radius
                                tintColor: ThemeBackend.surface1
                                tintAmount: 0.3
                            }

                            Text {
                                anchors.centerIn: parent
                                text: "󰎈"
                                font.family: ThemeBackend.fontFamily
                                font.pixelSize: root.sc(root.isCompact ? 13 : 14)
                                color: root.isCompact ? ThemeBackend.text : ThemeBackend.subtext0
                                visible: !(root.hasArt && artImg.status === Image.Ready) && logoImg.status !== Image.Ready
                            }

                            Image {
                                id: logoImg
                                anchors.centerIn: parent
                                width: parent.width * 0.8
                                height: width
                                source: root.logoUrl
                                fillMode: Image.PreserveAspectFit
                                asynchronous: true
                                visible: status === Image.Ready && !(root.hasArt && artImg.status === Image.Ready)
                            }

                            Image {
                                id: artImg
                                anchors.fill: parent
                                source: root.hasArt ? root.artUrl : ""
                                fillMode: Image.PreserveAspectCrop
                                visible: false
                                cache: true
                                asynchronous: true
                            }

                            MultiEffect {
                                anchors.fill: artImg
                                source: artImg
                                maskEnabled: true
                                maskSource: artMask
                                visible: root.hasArt && artImg.status === Image.Ready
                            }

                            Item {
                                id: artMask
                                anchors.fill: parent
                                layer.enabled: true
                                visible: false

                                Rectangle {
                                    anchors.fill: parent
                                    radius: thumbBox.radius
                                    color: "black"
                                }
                            }

                            Rectangle {
                                anchors.fill: parent
                                radius: parent.radius
                                color: ThemeBackend.surface0
                                opacity: 0.15
                                visible: root.hasArt && artImg.status === Image.Ready
                            }
                        }

                        Column {
                            visible: root.expanded
                            spacing: -2
                            anchors.verticalCenter: parent.verticalCenter
                            width: root.colWidth

                            MarqueeText {
                                width: parent.width
                                text: root.titleText
                                color: ThemeBackend.text
                                font.family: ThemeBackend.fontFamily
                                font.weight: Font.Black
                                font.pixelSize: root.sc(root.isCompact ? 11 : 12)
                                marqueeSpacing: root.sc(40)
                                speed: 30
                                active: Boolean(root.visible && (!root.barWindow || root.barWindow.visible !== false) && (!root.module || root.module.moduleActive !== false) && root.isPlaying)
                            }

                            Text {
                                text: root.secondaryText
                                font.family: ThemeBackend.fontFamily
                                font.weight: Font.Black
                                font.pixelSize: root.sc(root.isCompact ? 9 : 10)
                                color: root.isCompact ? ThemeBackend.overlay2 : ThemeBackend.subtext0
                                width: parent.width
                                elide: Text.ElideRight
                                visible: root.expanded
                            }
                        }
                    }

                    Row {
                        id: buttonRow
                        visible: root.showControls && root.expanded
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: root.btnSpacing

                        IconButton {
                            id: prevButton
                            width: root.btnSize
                            height: root.btnSize
                            cornerRadius: root.sc(root.isCompact ? 9 : 10)
                            buttonIcon: "󰒮"
                            iconFontSize: root.sc(root.isCompact ? 7 : 8)
                            accentColor: root.isCompact ? Qt.lighter(ThemeBackend.surface0, 1.18) : ThemeBackend.surface0
                            bgOpacity: ThemeBackend.liquidGlass ? 1.0 : root.barOpacity
                            textColor: isHoveredOrHighlighted ? ThemeBackend.text : (root.isCompact ? ThemeBackend.subtext0 : ThemeBackend.overlay2)
                            anchors.verticalCenter: parent.verticalCenter
                            onClicked: root.controlPrevious()
                        }

                        IconButton {
                            id: playButton
                            width: root.btnSize
                            height: root.btnSize
                            cornerRadius: root.sc(root.isCompact ? 9 : 10)
                            buttonIcon: root.isPlaying ? "󰏤" : "󰐊"
                            iconFontSize: root.sc(root.isCompact ? 9 : 10)
                            accentColor: root.isCompact ? Qt.lighter(ThemeBackend.surface0, 1.18) : ThemeBackend.surface0
                            bgOpacity: ThemeBackend.liquidGlass ? 1.0 : root.barOpacity
                            textColor: isHoveredOrHighlighted ? ThemeBackend.green : (root.isCompact ? Qt.lighter(ThemeBackend.text, 1.1) : ThemeBackend.text)
                            anchors.verticalCenter: parent.verticalCenter
                            onClicked: root.controlPlayPause()
                        }

                        IconButton {
                            id: nextButton
                            width: root.btnSize
                            height: root.btnSize
                            cornerRadius: root.sc(root.isCompact ? 9 : 10)
                            buttonIcon: "󰒭"
                            iconFontSize: root.sc(root.isCompact ? 7 : 8)
                            accentColor: root.isCompact ? Qt.lighter(ThemeBackend.surface0, 1.18) : ThemeBackend.surface0
                            bgOpacity: ThemeBackend.liquidGlass ? 1.0 : root.barOpacity
                            textColor: isHoveredOrHighlighted ? ThemeBackend.text : (root.isCompact ? ThemeBackend.subtext0 : ThemeBackend.overlay2)
                            anchors.verticalCenter: parent.verticalCenter
                            onClicked: root.controlNext()
                        }
                    }
                }
            }
        }
    }

    Component {
        id: verticalBody

        Item {
            Column {
                id: baseCol
                anchors.centerIn: parent
                spacing: root.sc(root.isCompact ? 4 : 5)

                Rectangle {
                    id: vThumbBox
                    visible: root.showIcon || !root.expanded
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: root.thumbSize
                    height: root.thumbSize
                    radius: root.sc(root.isCompact ? 7 : 8)
                    color: vThumbGlass.active ? "transparent" : (root.isCompact ? Qt.lighter(ThemeBackend.surface1, 1.1) : ThemeBackend.surface1)
                    border.width: vThumbGlass.active && !root.isPlaying ? 0 : 1
                    border.color: root.isPlaying
                        ? ThemeBackend.mauve
                        : (root.hasPlayer ? ThemeBackend.overlay0 : (root.isCompact ? ThemeBackend.surface2 : ThemeBackend.surface1))
                    clip: !vThumbGlass.active

                    GlassFill {
                        id: vThumbGlass
                        anchors.fill: parent
                        radius: parent.radius
                        tintColor: ThemeBackend.surface1
                        tintAmount: 0.3
                    }

                    Text {
                        anchors.centerIn: parent
                        text: "󰎈"
                        font.family: ThemeBackend.fontFamily
                        font.pixelSize: root.sc(root.isCompact ? 12 : 13)
                        color: root.isCompact ? ThemeBackend.text : ThemeBackend.subtext0
                        visible: !(root.hasArt && vArtImg.status === Image.Ready) && vLogoImg.status !== Image.Ready
                    }

                    Image {
                        id: vLogoImg
                        anchors.centerIn: parent
                        width: parent.width * 0.8
                        height: width
                        source: root.logoUrl
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                        visible: status === Image.Ready && !(root.hasArt && vArtImg.status === Image.Ready)
                    }

                    Image {
                        id: vArtImg
                        anchors.fill: parent
                        source: root.hasArt ? root.artUrl : ""
                        fillMode: Image.PreserveAspectCrop
                        visible: false
                        cache: true
                        asynchronous: true
                    }

                    MultiEffect {
                        anchors.fill: vArtImg
                        source: vArtImg
                        maskEnabled: true
                        maskSource: vArtMask
                        visible: root.hasArt && vArtImg.status === Image.Ready
                    }

                    Item {
                        id: vArtMask
                        anchors.fill: parent
                        layer.enabled: true
                        visible: false

                        Rectangle {
                            anchors.fill: parent
                            radius: vThumbBox.radius
                            color: "black"
                        }
                    }

                    Rectangle {
                        anchors.fill: parent
                        radius: parent.radius
                        color: ThemeBackend.surface0
                        opacity: 0.15
                        visible: root.hasArt && vArtImg.status === Image.Ready
                    }
                }

                Column {
                    visible: root.showControls && root.expanded
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: root.sc(root.isCompact ? 3 : 4)

                    IconButton {
                        width: root.sc(root.isCompact ? 24 : 26)
                        height: width
                        cornerRadius: root.sc(root.isCompact ? 7 : 8)
                        buttonIcon: "󰒮"
                        iconFontSize: root.sc(root.isCompact ? 6 : 7)
                        accentColor: root.isCompact ? Qt.lighter(ThemeBackend.surface0, 1.18) : ThemeBackend.surface0
                        bgOpacity: ThemeBackend.liquidGlass ? 1.0 : root.barOpacity
                        textColor: isHoveredOrHighlighted ? ThemeBackend.text : (root.isCompact ? ThemeBackend.subtext0 : ThemeBackend.overlay2)
                        anchors.horizontalCenter: parent.horizontalCenter
                        onClicked: root.controlPrevious()
                    }

                    IconButton {
                        width: root.sc(root.isCompact ? 26 : 28)
                        height: width
                        cornerRadius: root.sc(root.isCompact ? 7 : 8)
                        buttonIcon: root.isPlaying ? "󰏤" : "󰐊"
                        iconFontSize: root.sc(root.isCompact ? 8 : 9)
                        accentColor: root.isCompact ? Qt.lighter(ThemeBackend.surface0, 1.18) : ThemeBackend.surface0
                        bgOpacity: ThemeBackend.liquidGlass ? 1.0 : root.barOpacity
                        textColor: isHoveredOrHighlighted ? ThemeBackend.green : (root.isCompact ? Qt.lighter(ThemeBackend.text, 1.1) : ThemeBackend.text)
                        anchors.horizontalCenter: parent.horizontalCenter
                        onClicked: root.controlPlayPause()
                    }

                    IconButton {
                        width: root.sc(root.isCompact ? 24 : 26)
                        height: width
                        cornerRadius: root.sc(root.isCompact ? 7 : 8)
                        buttonIcon: "󰒭"
                        iconFontSize: root.sc(root.isCompact ? 6 : 7)
                        accentColor: root.isCompact ? Qt.lighter(ThemeBackend.surface0, 1.18) : ThemeBackend.surface0
                        bgOpacity: ThemeBackend.liquidGlass ? 1.0 : root.barOpacity
                        textColor: isHoveredOrHighlighted ? ThemeBackend.text : (root.isCompact ? ThemeBackend.subtext0 : ThemeBackend.overlay2)
                        anchors.horizontalCenter: parent.horizontalCenter
                        onClicked: root.controlNext()
                    }
                }
            }
        }
    }
}
