import QtQuick
import QtQuick.Layouts
import "../"

// Compact square CRT power controls pinned cleanly bottom-right.
// Two-step click-to-confirm prevents accidental suspend/reboot/shutdown.
Item {
    id: controls
    required property var screenRoot

    anchors.fill: parent
    z: 40

    property string armedAction: ""

    Timer {
        id: disarmTimer
        interval: 4000
        repeat: false
        onTriggered: controls.armedAction = ""
    }

    function pressAction(id, proc) {
        if (controls.armedAction === id) {
            controls.armedAction = "";
            disarmTimer.stop();
            proc.running = true;
        } else {
            controls.armedAction = id;
            disarmTimer.restart();
        }
        screenRoot.restoreFocus();
    }

    Row {
        id: powerRow
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: screenRoot.s(26)
        anchors.bottomMargin: screenRoot.s(54)
        spacing: screenRoot.s(8)
        opacity: screenRoot.inputActive ? 1.0 : 0.55
        Behavior on opacity { NumberAnimation { duration: 140 } }

        // SUSPEND
        Rectangle {
            readonly property bool armed: controls.armedAction === "suspend"
            implicitWidth: susTxt.implicitWidth + screenRoot.s(18)
            implicitHeight: screenRoot.s(26)
            radius: 0
            color: armed
                ? Qt.rgba(screenRoot.beigeColor.r, screenRoot.beigeColor.g, screenRoot.beigeColor.b, 0.24)
                : (susMa.containsMouse ? Qt.rgba(screenRoot.inkColor.r, screenRoot.inkColor.g, screenRoot.inkColor.b, 0.16) : Qt.rgba(screenRoot.bgColor.r, screenRoot.bgColor.g, screenRoot.bgColor.b, 0.80))
            border.width: 1
            border.color: armed ? screenRoot.beigeColor : (susMa.containsMouse ? screenRoot.inkColor : Qt.rgba(screenRoot.inkColor.r, screenRoot.inkColor.g, screenRoot.inkColor.b, 0.38))
            Text {
                id: susTxt
                anchors.centerIn: parent
                text: parent.armed ? "CONFIRM SUSPEND?" : "SUSPEND"
                color: parent.armed ? screenRoot.beigeColor : screenRoot.inkColor
                font.family: ThemeBackend.fontLabel
                font.pixelSize: screenRoot.s(9)
                font.letterSpacing: 0.8
            }
            MouseArea {
                id: susMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: controls.pressAction("suspend", screenRoot.suspendProcess)
            }
        }

        // REBOOT
        Rectangle {
            readonly property bool armed: controls.armedAction === "reboot"
            implicitWidth: rebTxt.implicitWidth + screenRoot.s(18)
            implicitHeight: screenRoot.s(26)
            radius: 0
            color: armed
                ? Qt.rgba(screenRoot.inkColor.r, screenRoot.inkColor.g, screenRoot.inkColor.b, 0.24)
                : (rebMa.containsMouse ? Qt.rgba(screenRoot.inkColor.r, screenRoot.inkColor.g, screenRoot.inkColor.b, 0.16) : Qt.rgba(screenRoot.bgColor.r, screenRoot.bgColor.g, screenRoot.bgColor.b, 0.80))
            border.width: 1
            border.color: armed ? screenRoot.inkColor : (rebMa.containsMouse ? screenRoot.inkColor : Qt.rgba(screenRoot.inkColor.r, screenRoot.inkColor.g, screenRoot.inkColor.b, 0.38))
            Text {
                id: rebTxt
                anchors.centerIn: parent
                text: parent.armed ? "CONFIRM REBOOT?" : "REBOOT"
                color: screenRoot.inkColor
                font.family: ThemeBackend.fontLabel
                font.pixelSize: screenRoot.s(9)
                font.letterSpacing: 0.8
            }
            MouseArea {
                id: rebMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: controls.pressAction("reboot", screenRoot.reloadProcess)
            }
        }

        // SHUTDOWN
        Rectangle {
            readonly property bool armed: controls.armedAction === "poweroff"
            implicitWidth: pwrTxt.implicitWidth + screenRoot.s(18)
            implicitHeight: screenRoot.s(26)
            radius: 0
            color: armed
                ? Qt.rgba(screenRoot.accentColor.r, screenRoot.accentColor.g, screenRoot.accentColor.b, 0.28)
                : (pwrMa.containsMouse ? Qt.rgba(screenRoot.accentColor.r, screenRoot.accentColor.g, screenRoot.accentColor.b, 0.16) : Qt.rgba(screenRoot.bgColor.r, screenRoot.bgColor.g, screenRoot.bgColor.b, 0.80))
            border.width: 1
            border.color: armed ? screenRoot.accentColor : (pwrMa.containsMouse ? screenRoot.accentColor : Qt.rgba(screenRoot.accentColor.r, screenRoot.accentColor.g, screenRoot.accentColor.b, 0.48))
            Text {
                id: pwrTxt
                anchors.centerIn: parent
                text: parent.armed ? "CONFIRM POWEROFF?" : "SHUTDOWN"
                color: screenRoot.accentColor
                font.family: ThemeBackend.fontLabel
                font.pixelSize: screenRoot.s(9)
                font.letterSpacing: 0.8
            }
            MouseArea {
                id: pwrMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: controls.pressAction("poweroff", screenRoot.poweroffProcess)
            }
        }
    }
}
