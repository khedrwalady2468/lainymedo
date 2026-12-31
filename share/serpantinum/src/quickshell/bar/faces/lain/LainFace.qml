import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../../"
import "../../../reusables"

// NAVI layer badge: [L//12] LANDSCAPE / present-day status.
// Click opens Settings -> Lain control tab.
Item {
    id: root
    property var widget: null
    property var module: null
    property var barModule: null

    readonly property bool isVertical: widget ? widget.orientation === "vertical" : false
    readonly property bool compact: widget ? widget.isCompact : false
    readonly property bool narrow: (widget && widget.barWindow && widget.barWindow.width) ? widget.barWindow.width < 1700 : false
    readonly property bool hovered: faceMouse.containsMouse

    function s(val) {
        if (widget && typeof widget.s === "function") return widget.s(val);
        if (typeof Scaler !== "undefined" && Scaler.s) return Math.round(Scaler.s(val));
        return val;
    }

    implicitWidth: isVertical ? s(26) : faceRow.implicitWidth + s(14)
    implicitHeight: isVertical ? faceRow.implicitHeight + s(8) : (widget && widget.thickness ? widget.thickness : s(30))
    width: implicitWidth
    height: implicitHeight
    scale: faceMouse.containsMouse ? 1.035 : 1.0
    transformOrigin: Item.Center
    Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

    Row {
        id: faceRow
        anchors.centerIn: parent
        spacing: root.s(7)

        // soft double-frame glow that wakes on hover
        Rectangle {
            anchors.centerIn: badge
            width: badge.width + root.s(6)
            height: badge.height + root.s(6)
            color: "transparent"
            border.width: 1
            border.color: Qt.alpha(ThemeBackend.lainBlue, root.hovered ? 0.45 : 0.0)
            Behavior on border.color { ColorAnimation { duration: 160 } }
        }

        Rectangle {
            id: badge
            anchors.verticalCenter: parent.verticalCenter
            width: badgeText.implicitWidth + root.s(12)
            height: root.s(21)
            radius: 0
            clip: true
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: root.hovered ? Qt.alpha(ThemeBackend.lainBlue, 0.22) : Qt.alpha(ThemeBackend.lainCrust, 0.86) }
                GradientStop { position: 1.0; color: root.hovered ? Qt.alpha(ThemeBackend.lainPink, 0.14) : Qt.alpha(ThemeBackend.lainSurface0, 0.72) }
            }
            border.width: 1
            border.color: root.hovered ? ThemeBackend.lainYellow : ThemeBackend.lainBlue
            Behavior on border.color { ColorAnimation { duration: 150 } }

            // faint scanline ghost inside the badge
            Column {
                anchors.fill: parent
                anchors.topMargin: root.s(3)
                spacing: root.s(3)
                opacity: 0.16
                Repeater {
                    model: 4
                    Rectangle { width: badge.width; height: 1; color: ThemeBackend.lainBlue }
                }
            }

            Text {
                id: badgeText
                anchors.centerIn: parent
                text: "L//" + ("0" + ThemeBackend.lainNum).slice(-2)
                color: root.hovered ? ThemeBackend.text : ThemeBackend.lainYellow
                font.family: ThemeBackend.fontLabel
                font.pixelSize: root.s(9)
                font.weight: Font.Bold
                font.letterSpacing: 0.4
                Behavior on color { ColorAnimation { duration: 150 } }
            }

            // corner ticks
            Rectangle { width: root.s(4); height: 1; color: ThemeBackend.lainPink; anchors.left: parent.left; anchors.top: parent.top }
            Rectangle { width: 1; height: root.s(4); color: ThemeBackend.lainPink; anchors.left: parent.left; anchors.top: parent.top }
            Rectangle { width: root.s(4); height: 1; color: ThemeBackend.lainPink; anchors.right: parent.right; anchors.bottom: parent.bottom }
            Rectangle { width: 1; height: root.s(4); color: ThemeBackend.lainPink; anchors.right: parent.right; anchors.bottom: parent.bottom }
        }

        Column {
            visible: !root.isVertical && !root.narrow
            anchors.verticalCenter: parent.verticalCenter
            spacing: -1

            Text {
                text: ThemeBackend.lainTitle
                color: root.hovered ? ThemeBackend.text : ThemeBackend.lainBlue
                font.family: ThemeBackend.fontDisplay
                font.weight: Font.Bold
                font.pixelSize: root.s(root.compact ? 12 : 14)
                font.letterSpacing: 0.6
                style: root.hovered ? Text.Raised : Text.Normal
                styleColor: Qt.alpha(ThemeBackend.lainBlue, 0.45)
                Behavior on color { ColorAnimation { duration: 150 } }
            }

            Row {
                spacing: root.s(4)
                Rectangle {
                    width: root.s(5)
                    height: root.s(5)
                    anchors.verticalCenter: parent.verticalCenter
                    color: ThemeBackend.lainGreen
                    opacity: 0.35
                    SequentialAnimation on opacity {
                        loops: Animation.Infinite
                        NumberAnimation { from: 0.35; to: 1.0; duration: 900; easing.type: Easing.InOutSine }
                        NumberAnimation { from: 1.0; to: 0.35; duration: 1100; easing.type: Easing.InOutSine }
                    }
                }
                Text {
                    text: ThemeBackend.lainQuote2
                    color: ThemeBackend.subtext0
                    font.family: ThemeBackend.fontFamily
                    font.pixelSize: root.s(root.compact ? 7.5 : 8.5)
                    font.letterSpacing: 0.5
                    elide: Text.ElideRight
                    width: Math.min(implicitWidth, root.s(190))
                }
            }
        }
    }

    MouseArea {
        id: faceMouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: (mouse) => {
            if (mouse.button === Qt.RightButton) {
                Quickshell.execDetached(["lain-wired"]);
            } else if (mouse.button === Qt.MiddleButton) {
                Quickshell.execDetached(["lain-wired", "--ambient"]);
            } else {
                Quickshell.execDetached(["bash", "-c", Caching.serpantinumDir + "/scripts/qs_manager.sh open guide lain"]);
            }
        }
    }
}
