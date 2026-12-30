pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Pipewire
import "../../"

Item {
    id: controller

    property bool isVisible: false
    property string kind: "volume"
    property int briVal: 0
    property string stateVal: "off"
    property var screen: null
    property bool isHovered: false
    property bool isFullscreen: false
    // Names of outputs that currently contain a fullscreen toplevel. Cached from
    // ToplevelManager signal handlers so UI bindings never read the Wayland
    // toplevel model directly (that caused QML binding loops in DockWindow).
    property var fullscreenScreens: []
    property bool _fsUpdateQueued: false

    Connections {
        target: (typeof ToplevelManager !== "undefined" && ToplevelManager.toplevels) ? ToplevelManager.toplevels : null
        function onValuesChanged() { controller._queueFullscreenUpdate(); }
    }

    Connections {
        target: (typeof ToplevelManager !== "undefined") ? ToplevelManager : null
        function onActiveToplevelChanged() { controller._queueFullscreenUpdate(); }
    }

    Connections {
        target: (typeof ToplevelManager !== "undefined") ? ToplevelManager.activeToplevel : null
        function onFullscreenChanged() { controller._queueFullscreenUpdate(); }
    }

    Component.onCompleted: controller._queueFullscreenUpdate()

    readonly property PwNode activeSink: Audio.defaultSink || (Audio.outputs && Audio.outputs.length > 0 ? Audio.outputs[0] : null)
    readonly property real sysVolume: activeSink && activeSink.audio ? Math.round(activeSink.audio.volume * 100) : 0
    readonly property bool sysMuted: activeSink && activeSink.audio ? activeSink.audio.muted : false

    readonly property PwNode activeSource: Audio.defaultSource || (Audio.inputs && Audio.inputs.length > 0 ? Audio.inputs[0] : null)
    readonly property real sysMicVolume: activeSource && activeSource.audio ? Math.round(activeSource.audio.volume * 100) : 0
    readonly property bool sysMicMuted: activeSource && activeSource.audio ? activeSource.audio.muted : false

    readonly property bool wifiRadioEnabled: Networking.wifiEnabled
    readonly property bool btRadioEnabled: Boolean(Bluetooth.defaultAdapter && Bluetooth.defaultAdapter.enabled)
    readonly property bool sysAirplane: !wifiRadioEnabled && !btRadioEnabled

    property int sysBrightness: 0

    property real lastVolume: -1
    property bool lastMuted: false
    property real lastMicVolume: -1
    property bool lastMicMuted: false
    property bool lastAirplane: false
    property int lastCapsLock: -1
    property int lastNumLock: -1
    property int lastBrightness: -1
    property bool brightnessInitialized: false
    property bool kbInitialized: false
    property bool isInitialized: false

    Timer {
        id: hideTimer
        interval: 1800
        repeat: false
        onTriggered: {
            if (!controller.isHovered) {
                controller.isVisible = false;
            }
        }
    }

    Timer {
        id: initTimer
        interval: 800
        running: true
        repeat: false
        onTriggered: {
            controller.lastVolume = controller.sysVolume;
            controller.lastMuted = controller.sysMuted;
            controller.lastMicVolume = controller.sysMicVolume;
            controller.lastMicMuted = controller.sysMicMuted;
            controller.lastAirplane = controller.sysAirplane;
            controller.lastBrightness = controller.sysBrightness;
            controller.isInitialized = true;
        }
    }

    onSysVolumeChanged: {
        if (!controller.isInitialized) return;
        if (controller.lastVolume !== controller.sysVolume) {
            controller.lastVolume = controller.sysVolume;
            controller.show("volume");
        }
    }

    onSysMutedChanged: {
        if (!controller.isInitialized) return;
        if (controller.lastMuted !== controller.sysMuted) {
            controller.lastMuted = controller.sysMuted;
            controller.show("volume");
        }
    }

    onSysMicVolumeChanged: {
        if (!controller.isInitialized) return;
        if (controller.lastMicVolume !== controller.sysMicVolume) {
            controller.lastMicVolume = controller.sysMicVolume;
            controller.show("mic");
        }
    }

    onSysMicMutedChanged: {
        if (!controller.isInitialized) return;
        if (controller.lastMicMuted !== controller.sysMicMuted) {
            controller.lastMicMuted = controller.sysMicMuted;
            controller.show("mic");
        }
    }

    onSysAirplaneChanged: {
        if (!controller.isInitialized) return;
        if (controller.lastAirplane !== controller.sysAirplane) {
            controller.lastAirplane = controller.sysAirplane;
            controller.show("airplane", controller.sysAirplane ? "on" : "off");
        }
    }

    onSysBrightnessChanged: {
        if (!controller.isInitialized) return;
        if (controller.lastBrightness !== controller.sysBrightness) {
            controller.lastBrightness = controller.sysBrightness;
            controller.show("brightness");
        }
    }

    Process {
        id: kbWatcher
        running: true
        command: ["bash", Caching.qsDir + "/watchers/kb_locks.sh", "watch"]
        stdout: SplitParser {
            onRead: data => {
                let line = data.trim();
                if (!line) return;

                let parts = line.split(/\s+/);
                if (parts.length >= 2) {
                    let k = parts[0];
                    let stateStr = parts[1];
                    let stateNum = (stateStr === "1" || stateStr === "on") ? 1 : 0;
                    if (k === "capslock") {
                        controller.lastCapsLock = stateNum;
                        controller.show("capslock", stateNum === 1 ? "on" : "off");
                    } else if (k === "numlock") {
                        controller.lastNumLock = stateNum;
                        controller.show("numlock", stateNum === 1 ? "on" : "off");
                    }
                }
            }
        }
    }

    Process {
        id: kbFetcher
        running: true
        command: ["bash", Caching.qsDir + "/watchers/kb_locks.sh", "get"]
        stdout: StdioCollector {
            onStreamFinished: {
                let out = this.text.trim().split(/\s+/);
                if (out.length >= 2) {
                    let caps = parseInt(out[0]);
                    let num = parseInt(out[1]);
                    if (!isNaN(caps)) controller.lastCapsLock = caps;
                    if (!isNaN(num)) controller.lastNumLock = num;
                    controller.kbInitialized = true;
                }
            }
        }
    }

    Process {
        id: briWatcher
        running: true
        command: ["bash", Caching.qsDir + "/../scripts/brightness.sh", "watch"]
        stdout: SplitParser {
            onRead: data => {
                briFetchDebounce.restart();
            }
        }
    }

    Timer {
        id: briFetchDebounce
        interval: 30
        repeat: false
        onTriggered: {
            briFetcher.running = false;
            briFetcher.running = true;
        }
    }

    Process {
        id: briFetcher
        running: true
        command: ["bash", Caching.qsDir + "/../scripts/brightness.sh", "get"]
        stdout: StdioCollector {
            onStreamFinished: {
                let out = this.text.trim();
                if (out !== "") {
                    let val = parseInt(out);
                    if (!isNaN(val)) {
                        if (!controller.brightnessInitialized) {
                            controller.lastBrightness = val;
                            controller.brightnessInitialized = true;
                        }
                        controller.sysBrightness = val;
                        controller.briVal = val;
                    }
                }
            }
        }
    }

    function _collectFullscreenScreens() {
        let names = [];
        try {
            if (typeof ToplevelManager === "undefined") return names;
            let vals = [];
            try {
                if (ToplevelManager.toplevels && ToplevelManager.toplevels.values) vals = ToplevelManager.toplevels.values;
            } catch (e) {}
            function addScreens(t) {
                if (!t || !t.fullscreen) return;
                if (t.screens && t.screens.length > 0) {
                    for (let j = 0; j < t.screens.length; j++) {
                        let sn = t.screens[j] ? t.screens[j].name : "";
                        if (sn && names.indexOf(sn) === -1) names.push(sn);
                    }
                }
            }
            for (let i = 0; i < vals.length; i++) addScreens(vals[i]);
            addScreens(ToplevelManager.activeToplevel);
        } catch (e) {}
        return names;
    }

    function _updateFullscreenScreens() {
        let next = _collectFullscreenScreens();
        if (JSON.stringify(next) !== JSON.stringify(controller.fullscreenScreens)) {
            controller.fullscreenScreens = next;
        }
    }

    // Defer model reads/writes to the next event-loop turn so updating
    // fullscreenScreens never re-enters a QML binding mid-evaluation.
    function _queueFullscreenUpdate() {
        if (controller._fsUpdateQueued) return;
        controller._fsUpdateQueued = true;
        Qt.callLater(function() {
            controller._fsUpdateQueued = false;
            controller._updateFullscreenScreens();
        });
    }

    // True when any mapped toplevel is fullscreen on the given screen. Checking
    // all toplevels (not just the active one) keeps fullscreen on one monitor
    // from hiding bars/docks/launchers on another monitor under Niri.
    function isScreenFullscreen(screen) {
        if (!screen || !screen.name) return controller.fullscreenScreens.length > 0;
        return controller.fullscreenScreens.indexOf(screen.name) !== -1;
    }

    function _screenByName(name) {
        if (!name || typeof Quickshell === "undefined" || !Quickshell.screens) return null;
        for (let i = 0; i < Quickshell.screens.length; i++) {
            if (Quickshell.screens[i] && Quickshell.screens[i].name === name) {
                return Quickshell.screens[i];
            }
        }
        return null;
    }

    function getFocusedScreen() {
        try {
            if (typeof NiriState !== "undefined" && NiriState.isNiri && NiriState.focusedOutput) {
                let ns = _screenByName(NiriState.focusedOutput);
                if (ns) return ns;
            }
        } catch (e) {}
        try {
            if (typeof ToplevelManager !== "undefined" && ToplevelManager.activeToplevel && ToplevelManager.activeToplevel.screens && ToplevelManager.activeToplevel.screens.length > 0) {
                let atl = ToplevelManager.activeToplevel.screens[0];
                let ts = _screenByName(atl ? atl.name : "");
                if (ts) return ts;
            }
        } catch (e) {}
        return null;
    }

    function show(k, v, scr) {
        controller.kind = k || "volume";
        if (controller.kind === "brightness" && v !== undefined) {
            controller.briVal = parseInt(v) || 0;
        } else if (v !== undefined) {
            controller.stateVal = v.toString();
        }
        if (scr !== undefined && scr !== null) {
            controller.screen = scr;
        } else {
            let focused = getFocusedScreen();
            if (focused !== null && focused !== undefined) {
                controller.screen = focused;
            }
        }
        controller.isVisible = true;
        hideTimer.restart();
    }

    function display(k, v, scr) {
        show(k, v, scr);
    }

    function hide() {
        hideTimer.stop();
        controller.isVisible = false;
    }

    function requestHide() {
        if (!controller.isHovered) {
            hideTimer.restart();
        }
    }

    function cancelHide() {
        hideTimer.stop();
    }

    function restartTimer() {
        if (controller.isVisible) {
            hideTimer.restart();
        }
    }

    function toggle(k, v, scr) {
        if (controller.isVisible && controller.kind === k) {
            hide();
        } else {
            show(k, v, scr);
        }
    }
}
