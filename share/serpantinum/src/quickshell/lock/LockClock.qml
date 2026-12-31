import QtQuick
import QtQuick.Layouts
import "../"

// Serial Experiments Lain idle standby screen:
// Chromatic phosphor CRT clock + "PRESENT DAY, PRESENT TIME." + Layer quote.
Item {
    id: clockModule
    required property var screenRoot

    anchors.fill: parent
    opacity: screenRoot.inputActive ? 0.0 : 1.0
    scale: screenRoot.inputActive ? 0.96 : 1.0
    visible: opacity > 0.01

    Behavior on opacity { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
    Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }

    property var currentTime: (typeof DateTime !== "undefined" && DateTime.now) ? DateTime.now : new Date()
    property bool cursorOn: true

    readonly property string timeStr: Qt.formatDateTime(currentTime, "HH:mm:ss")
    readonly property string dateStr: Qt.formatDateTime(currentTime, "dddd  //  yyyy-MM-dd").toUpperCase()
    readonly property int clockPx: screenRoot.height < 960 ? screenRoot.s(82) : screenRoot.s(104)

    Timer {
        interval: 560
        running: clockModule.visible && !screenRoot.isUnlocking
        repeat: true
        onTriggered: clockModule.cursorOn = !clockModule.cursorOn
    }

    Connections {
        target: typeof DateTime !== "undefined" ? DateTime : null
        function onNowChanged() {
            clockModule.currentTime = DateTime.now;
        }
    }

    ColumnLayout {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: screenRoot.s(-16)
        width: Math.min(parent.width - screenRoot.s(80), screenRoot.s(880))
        spacing: screenRoot.s(12)

        // Anime intro header
        Text {
            Layout.alignment: Qt.AlignHCenter
            text: "HELLO, NAVI  //  " + screenRoot.layerTag
            color: screenRoot.accentColor
            font.family: ThemeBackend.fontLabel
            font.pixelSize: screenRoot.s(11)
            font.letterSpacing: 2.2
            opacity: 0.92
        }

        // Giant CRT clock with chromatic phosphor echo
        Item {
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: mainClock.implicitWidth + screenRoot.s(8)
            implicitHeight: mainClock.implicitHeight

            // Red/pink chromatic ghost
            Text {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: -2
                anchors.verticalCenterOffset: 1
                text: clockModule.timeStr
                color: screenRoot.accentColor
                opacity: 0.34
                font.family: ThemeBackend.fontFamily
                font.pixelSize: clockModule.clockPx
                font.weight: Font.Bold
                font.letterSpacing: 4
            }
            // Cyan/blue chromatic ghost
            Text {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: 2
                anchors.verticalCenterOffset: -1
                text: clockModule.timeStr
                color: screenRoot.inkColor
                opacity: 0.30
                font.family: ThemeBackend.fontFamily
                font.pixelSize: clockModule.clockPx
                font.weight: Font.Bold
                font.letterSpacing: 4
            }
            // Crisp primary clock readout
            Text {
                id: mainClock
                anchors.centerIn: parent
                text: clockModule.timeStr
                color: "#eef8f6"
                font.family: ThemeBackend.fontFamily
                font.pixelSize: clockModule.clockPx
                font.weight: Font.Bold
                font.letterSpacing: 4
            }
        }

        // Date stamp
        Text {
            Layout.alignment: Qt.AlignHCenter
            text: clockModule.dateStr
            color: screenRoot.inkColor
            font.family: ThemeBackend.fontFamily
            font.pixelSize: screenRoot.s(14)
            font.letterSpacing: 3.0
            opacity: 0.88
        }

        // Thin signal divider
        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: screenRoot.s(360)
            Layout.preferredHeight: 1
            color: screenRoot.inkColor
            opacity: 0.40
        }

        // Iconic anime line + blinking CRT block cursor
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: screenRoot.s(6)

            Text {
                text: "PRESENT DAY, PRESENT TIME."
                color: screenRoot.beigeColor
                font.family: ThemeBackend.fontDisplay
                font.weight: Font.Bold
                font.pixelSize: screenRoot.height < 960 ? screenRoot.s(24) : screenRoot.s(28)
                font.letterSpacing: 1.6
            }
            Rectangle {
                Layout.preferredWidth: screenRoot.s(11)
                Layout.preferredHeight: screenRoot.s(20)
                color: screenRoot.beigeColor
                opacity: clockModule.cursorOn ? 0.9 : 0.0
            }
        }

        // Active layer episode quote
        Text {
            Layout.alignment: Qt.AlignHCenter
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: "“" + screenRoot.layerQuote + "”"
            color: screenRoot.inkColor
            font.family: ThemeBackend.fontFamily
            font.pixelSize: screenRoot.s(13)
            font.letterSpacing: 1.1
            opacity: 0.80
        }

        // Minimal idle signal indicator
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: screenRoot.s(6)
            Rectangle {
                Layout.preferredWidth: screenRoot.s(5)
                Layout.preferredHeight: screenRoot.s(5)
                color: screenRoot.greenColor
                opacity: 0.85
            }
            Text {
                text: "PROTOCOL: WIRED // STANDBY"
                color: screenRoot.greenColor
                font.family: ThemeBackend.fontLabel
                font.pixelSize: screenRoot.s(9)
                font.letterSpacing: 1.4
                opacity: 0.8
            }
        }

        Item { Layout.preferredHeight: screenRoot.s(4) }

        // Unlock trigger prompt
        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: promptText.implicitWidth + screenRoot.s(28)
            implicitHeight: screenRoot.s(32)
            radius: 0
            color: promptMa.containsMouse
                ? Qt.rgba(screenRoot.inkColor.r, screenRoot.inkColor.g, screenRoot.inkColor.b, 0.16)
                : Qt.rgba(screenRoot.bgColor.r, screenRoot.bgColor.g, screenRoot.bgColor.b, 0.72)
            border.width: 1
            border.color: Qt.rgba(screenRoot.inkColor.r, screenRoot.inkColor.g, screenRoot.inkColor.b, promptMa.containsMouse ? 0.95 : 0.50)

            Text {
                id: promptText
                anchors.centerIn: parent
                text: "[ PRESS ANY KEY TO ACCESS THE WIRED ]"
                color: screenRoot.greenColor
                font.family: ThemeBackend.fontLabel
                font.pixelSize: screenRoot.s(10)
                font.letterSpacing: 1.2
            }

            MouseArea {
                id: promptMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    screenRoot.inputActive = true;
                    screenRoot.restoreFocus();
                }
            }
        }
    }
}
