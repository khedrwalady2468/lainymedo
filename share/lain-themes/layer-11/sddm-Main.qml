// lainymedo SDDM theme — self-contained (background.png + fonts/ next to this file).
// Generated per LAYER from scripts/lain-sddm-template.qml. Own theme directory:
// /usr/share/sddm/themes/lainymedo/ — install with `lain-sddm-install`.
import QtQuick
import QtQuick.Layouts
import SddmComponents 2.0

Rectangle {
    id: root
    width: Window.width
    height: Window.height
    color: "#060909"

    readonly property string ink: "#8ec0dc"
    readonly property string accent: "#c098ac"
    readonly property string scan: "#90bca8"
    readonly property string layerLabel: "Layer:11 INFORNOGRAPHY"

    FontLoader { id: pixelFont; source: "fonts/PixelifySans-Bold.ttf" }
    FontLoader { id: monoFont; source: "fonts/DepartureMono-Regular.otf" }
    FontLoader { id: silkFont; source: "fonts/Silkscreen-Bold.ttf" }

    Connections {
        target: sddm
        function onLoginFailed() {
            errorText.text = "ACCESS DENIED // TRY AGAIN";
            password.text = "";
            password.focus = true;
        }
    }

    // Layer wallpaper (copied as background.png by lain-sddm-install).
    Rectangle {
        anchors.fill: parent
        color: root.color
    }
    Image {
        anchors.fill: parent
        source: "background.png"
        fillMode: Image.PreserveAspectCrop
        asynchronous: false
        opacity: 0.75
    }
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0.02, 0.03, 0.035, 0.45)
    }

    // CRT scanlines.
    Column {
        anchors.fill: parent
        spacing: 3
        opacity: 0.10
        Repeater {
            model: Math.ceil(parent.height / 4)
            Rectangle { width: parent.width; height: 1; color: root.scan }
        }
    }

    // Vignette edges.
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.55) }
            GradientStop { position: 0.25; color: Qt.rgba(0, 0, 0, 0.0) }
            GradientStop { position: 0.75; color: Qt.rgba(0, 0, 0, 0.0) }
            GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.65) }
        }
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 10
        width: Math.min(root.width - 80, 420)

        Text {
            Layout.alignment: Qt.AlignCenter
            text: "lainymedo"
            color: root.ink
            font.pixelSize: 34
            font.family: pixelFont.name
            font.bold: true
        }
        Text {
            Layout.alignment: Qt.AlignCenter
            text: root.layerLabel
            color: root.accent
            font.pixelSize: 13
            font.family: silkFont.name
        }
        Text {
            Layout.alignment: Qt.AlignCenter
            text: "PRESENT DAY, PRESENT TIME"
            color: Qt.rgba(1, 1, 1, 0.55)
            font.pixelSize: 11
            font.family: monoFont.name
        }
        Item { Layout.preferredHeight: 14; Layout.fillWidth: true }

        Text {
            Layout.alignment: Qt.AlignCenter
            text: "USER ID:"
            color: root.ink
            font.pixelSize: 12
            font.family: silkFont.name
        }
        Rectangle {
            Layout.alignment: Qt.AlignCenter
            Layout.preferredWidth: 260
            Layout.preferredHeight: 36
            color: Qt.rgba(0, 0, 0, 0.72)
            border.color: root.accent
            border.width: 1
            TextInput {
                id: username
                anchors.fill: parent
                anchors.margins: 8
                verticalAlignment: TextInput.AlignVCenter
                color: root.ink
                selectionColor: root.accent
                selectedTextColor: "#060909"
                font.pixelSize: 15
                font.family: monoFont.name
                text: userModel.lastUser
                focus: true
                KeyNavigation.backtab: shutdownBtn
                KeyNavigation.tab: password
                Keys.onReturnPressed: sddm.login(username.text, password.text, session.index)
                Keys.onEnterPressed: sddm.login(username.text, password.text, session.index)
            }
        }

        Text {
            Layout.alignment: Qt.AlignCenter
            text: "PASSWORD:"
            color: root.ink
            font.pixelSize: 12
            font.family: silkFont.name
        }
        Rectangle {
            Layout.alignment: Qt.AlignCenter
            Layout.preferredWidth: 260
            Layout.preferredHeight: 36
            color: Qt.rgba(0, 0, 0, 0.72)
            border.color: root.accent
            border.width: 1
            TextInput {
                id: password
                anchors.fill: parent
                anchors.margins: 8
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                color: root.ink
                selectionColor: root.accent
                selectedTextColor: "#060909"
                font.pixelSize: 15
                font.family: monoFont.name
                KeyNavigation.backtab: username
                KeyNavigation.tab: session
                Keys.onReturnPressed: sddm.login(username.text, password.text, session.index)
                Keys.onEnterPressed: sddm.login(username.text, password.text, session.index)
            }
        }

        Text {
            id: errorText
            Layout.alignment: Qt.AlignCenter
            text: ""
            color: root.accent
            font.pixelSize: 10
            font.family: monoFont.name
        }

        Rectangle {
            Layout.alignment: Qt.AlignCenter
            Layout.preferredWidth: 260
            Layout.preferredHeight: 38
            Layout.topMargin: 4
            color: root.accent
            Text {
                anchors.centerIn: parent
                text: "LOGIN"
                color: "#0a0506"
                font.pixelSize: 18
                font.family: pixelFont.name
                font.bold: true
            }
            MouseArea {
                anchors.fill: parent
                onClicked: sddm.login(username.text, password.text, session.index)
            }
        }

        RowLayout {
            Layout.alignment: Qt.AlignCenter
            spacing: 10
            Text {
                text: "SESSION:"
                color: Qt.rgba(1, 1, 1, 0.55)
                font.pixelSize: 10
                font.family: monoFont.name
            }
            ComboBox {
                id: session
                Layout.preferredWidth: 200
                Layout.preferredHeight: 28
                model: sessionModel
                index: sessionModel.lastIndex
                color: Qt.rgba(0, 0, 0, 0.72)
                borderColor: root.accent
                focusColor: root.accent
                hoverColor: root.accent
                textColor: root.ink
                KeyNavigation.backtab: password
                KeyNavigation.tab: rebootBtn
            }
        }
    }

    // Power controls (plain text so no external gifs/assets are needed).
    Rectangle {
        id: shutdownBtn
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 16
        width: 78
        height: 30
        color: Qt.rgba(0, 0, 0, 0.55)
        border.color: root.accent
        border.width: 1
        Text {
            anchors.centerIn: parent
            text: "POWER"
            color: root.ink
            font.pixelSize: 10
            font.family: silkFont.name
        }
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onClicked: sddm.powerOff()
        }
    }
    Rectangle {
        id: rebootBtn
        anchors.top: parent.top
        anchors.right: shutdownBtn.left
        anchors.topMargin: 16
        anchors.rightMargin: 8
        width: 78
        height: 30
        color: Qt.rgba(0, 0, 0, 0.55)
        border.color: root.accent
        border.width: 1
        Text {
            anchors.centerIn: parent
            text: "REBOOT"
            color: root.ink
            font.pixelSize: 10
            font.family: silkFont.name
        }
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onClicked: sddm.reboot()
        }
    }

    Component.onCompleted: {
        if (username.text === "") username.focus = true;
        else password.focus = true;
    }
}
