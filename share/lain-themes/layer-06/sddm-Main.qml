import QtQuick
import QtQuick.Layouts
import QtMultimedia
import SddmComponents 2.0

Rectangle {
    color: "black"
    width: Window.width
    height: Window.height

    readonly property string ink: "#9abed0"
    readonly property string accent: "#c8a4a0"
    FontLoader { source: "/home/devilman/.local/share/fonts/lain/PixelifySans-Bold.ttf" }
    FontLoader { source: "/home/devilman/.local/share/fonts/lain/DepartureMono-Regular.otf" }
    FontLoader { source: "/home/devilman/.local/share/fonts/lain/Silkscreen-Bold.ttf" }

    Connections {
        target: sddm
        onLoginFailed: denied.play()
    }

    AnimatedImage {
        anchors.fill: parent
        fillMode: Image.Tile
        source: "bgN5.gif"
    }

    // Subtle CRT scanlines over the Wired background.
    Column {
        anchors.fill: parent
        spacing: 3
        opacity: 0.08
        Repeater {
            model: Math.ceil(parent.height / 4)
            Rectangle { width: parent.width; height: 1; color: "#9ebe9a" }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        AnimatedImage {
            Layout.alignment: Qt.AlignCenter
            Layout.topMargin: 2
            width: 192
            height: 192
            source: "WiredLogIn.gif"
        }
        AnimatedImage {
            Layout.alignment: Qt.AlignCenter
            Layout.bottomMargin: 20
            height: 50
            source: "whoIsUser.gif"
        }

        Text {
            Layout.alignment: Qt.AlignCenter
            text: "USER ID:"
            color: ink
            font.pixelSize: 12
            font.family: "Silkscreen"
        }
        Rectangle {
            Layout.alignment: Qt.AlignCenter
            width: 200
            height: 32
            color: "black"
            border.color: accent
            border.width: 1
            TextInput {
                id: username
                anchors.fill: parent
                anchors.margins: 6
                color: ink
                font.pixelSize: 14
                font.family: "Departure Mono"
                text: userModel.lastUser
                KeyNavigation.backtab: shutdownBtn
                KeyNavigation.tab: password
                Keys.onReturnPressed: sddm.login(username.text, password.text, session.index)
                Keys.onEnterPressed: sddm.login(username.text, password.text, session.index)
            }
        }

        Text {
            Layout.alignment: Qt.AlignCenter
            text: "PASSWORD:"
            color: ink
            font.pixelSize: 12
            font.family: "Silkscreen"
        }
        Rectangle {
            Layout.alignment: Qt.AlignCenter
            width: 200
            height: 32
            color: "black"
            border.color: accent
            border.width: 1
            TextInput {
                id: password
                anchors.fill: parent
                anchors.margins: 6
                echoMode: TextInput.Password
                color: ink
                font.pixelSize: 14
                font.family: "Departure Mono"
                KeyNavigation.backtab: username
                KeyNavigation.tab: session
                Keys.onReturnPressed: sddm.login(username.text, password.text, session.index)
                Keys.onEnterPressed: sddm.login(username.text, password.text, session.index)
            }
        }

        Rectangle {
            Layout.alignment: Qt.AlignCenter
            Layout.topMargin: 4
            Layout.bottomMargin: 50
            width: 200
            height: 40
            color: accent
            Text {
                anchors.centerIn: parent
                text: "LOGIN"
                color: "#0a0506"
                font.pixelSize: 20
                font.family: "Pixelify Sans"
                font.bold: true
            }
            MouseArea {
                anchors.fill: parent
                onClicked: sddm.login(username.text, password.text, session.index)
            }
        }
    }

    AnimatedImage {
        id: shutdownBtn
        height: 80
        width: 80
        y: 10
        x: Window.width - width - 10
        source: "VisLain.gif"
        fillMode: Image.PreserveAspectFit
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onClicked: sddm.powerOff()
            onEntered: {
                var c = Qt.createComponent("ShutdownToolTip.qml");
                if (c.status === Component.Ready) {
                    var t = c.createObject(shutdownBtn);
                    t.x = -45; t.y = 60;
                    t.destroy(600);
                }
            }
        }
    }

    AnimatedImage {
        id: rebootBtn
        anchors.right: shutdownBtn.left
        anchors.rightMargin: 5
        y: shutdownBtn.y + 10
        height: 70
        width: 60
        source: "lain_myese.gif"
        fillMode: Image.PreserveAspectFit
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onClicked: sddm.reboot()
            onEntered: {
                var c = Qt.createComponent("RebootToolTip.qml");
                if (c.status === Component.Ready) {
                    var t = c.createObject(rebootBtn);
                    t.x = -45; t.y = 50;
                    t.destroy(600);
                }
            }
        }
    }

    ComboBox {
        id: session
        height: 30
        width: 200
        x: 15
        y: 20
        model: sessionModel
        index: sessionModel.lastIndex
        color: "black"
        borderColor: accent
        focusColor: accent
        hoverColor: accent
        textColor: ink
        arrowIcon: "angle-down.png"
        KeyNavigation.backtab: password
        KeyNavigation.tab: rebootBtn
    }

    MediaPlayer {
        id: bgMusic
        source: "bg_music.wav"
        autoPlay: true
        loops: MediaPlayer.Infinite
        audioOutput: AudioOutput { volume: 0.45 }
    }
    MediaPlayer {
        id: welcome
        source: "welcome.wav"
        autoPlay: true
        audioOutput: AudioOutput { volume: 0.6 }
    }
    MediaPlayer {
        id: denied
        source: "denied.wav"
        audioOutput: AudioOutput { volume: 0.6 }
    }

    Component.onCompleted: {
        if (username.text === "") username.focus = true;
        else password.focus = true;
    }
}
