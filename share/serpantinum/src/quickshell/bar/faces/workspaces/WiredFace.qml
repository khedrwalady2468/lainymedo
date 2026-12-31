import QtQuick
import QtQuick.Layouts
import "../../../reusables"
import "../../../"

// Copland OS / The Wired workspace strip — named persistent workspaces,
// square phosphor blocks, 1px borders, zero rounded pills and zero idle animation.
Item {
    id: wiredFaceRoot
    property var module: null
    property var widget: null

    readonly property bool isVertical: widget ? widget.orientation === "vertical" : false
    readonly property bool compact: widget ? widget.isCompact : false
    readonly property var labels: ["01:WIRED", "02:NAVI", "03:CYBERIA", "04:COPLAND", "05:SIGNAL", "06:NOISE"]

    function s(val) {
        if (widget && typeof widget.s === "function") return widget.s(val);
        if (typeof Scaler !== "undefined" && typeof Scaler.s === "function") return Math.round(Scaler.s(val));
        return val;
    }

    function labelFor(index) {
        return index < labels.length ? labels[index] : ("0" + (index + 1)).slice(-2);
    }

    function isShown(index) {
        if (!widget) return false;
        if (typeof widget.isShown === "function") return widget.isShown(index);
        return true;
    }

    implicitWidth: wsLayout.implicitWidth
    implicitHeight: wsLayout.implicitHeight

    AxisFlow {
        id: wsLayout
        vertical: wiredFaceRoot.isVertical
        anchors.centerIn: parent
        spacing: wiredFaceRoot.s(wiredFaceRoot.compact ? 3 : 4)

        Repeater {
            model: widget ? widget.workspaceCount : 0

            delegate: Item {
                id: wsCell
                required property int index

                readonly property bool shown: wiredFaceRoot.isShown(index)
                readonly property bool isActive: widget ? (index === widget.activeIndex) : false
                readonly property bool isOccupied: widget ? widget.isOccupied(index) : false

                visible: shown
                width: shown ? cellRect.width : 0
                height: shown ? cellRect.height : 0

                Rectangle {
                    id: cellRect
                    width: cellText.implicitWidth + wiredFaceRoot.s(wiredFaceRoot.compact ? 8 : 10)
                    height: wiredFaceRoot.s(wiredFaceRoot.compact ? 17 : 19)
                    radius: 0
                    color: wsCell.isActive
                        ? ThemeBackend.lainBlue
                        : (wsCell.isHovered
                            ? Qt.alpha(ThemeBackend.lainBlue, 0.18)
                            : "transparent")
                    border.width: 1
                    border.color: wsCell.isActive
                        ? ThemeBackend.lainBlue
                        : (wsCell.isOccupied
                            ? Qt.alpha(ThemeBackend.lainBlue, 0.55)
                            : Qt.alpha(ThemeBackend.lainBlue, 0.18))

                    Text {
                        id: cellText
                        anchors.centerIn: parent
                        text: wiredFaceRoot.labelFor(wsCell.index)
                        color: wsCell.isActive
                            ? ThemeBackend.lainCrust
                            : (wsCell.isOccupied ? ThemeBackend.lainBlue : Qt.alpha(ThemeBackend.lainBlue, 0.55))
                        font.family: ThemeBackend.fontFamily || "Departure Mono"
                        font.weight: wsCell.isActive ? Font.Bold : Font.Normal
                        font.pixelSize: wiredFaceRoot.s(wiredFaceRoot.compact ? 8 : 9)
                        font.letterSpacing: 0.4
                    }

                    // 1px active phosphor underline beneath the solid block
                    Rectangle {
                        visible: wsCell.isActive
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.bottom
                        height: 1
                        color: ThemeBackend.lainBlue
                    }
                }

                property bool isHovered: cellMouse.containsMouse

                MouseArea {
                    id: cellMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (widget) widget.focusWorkspace(wsCell.index);
                    }
                }
            }
        }
    }
}
