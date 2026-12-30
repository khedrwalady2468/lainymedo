import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../../../"
import "../../../reusables"
import "../../../reusables/guide"

BarModuleCard {
    id: card
    title: I18n.t("guide.bar.modules.bitchord", "BitChord")
    moduleId: "bitchord"
    previewSideHeight: 160

    widgetComponent: Component {
        BarPreviewWidget {
            property string bitchordInfoMode: tab.bitchordInfoMode
            property int bitchordWidth: tab.bitchordWidth
            property bool bitchordShowIcon: tab.bitchordShowIcon
            property bool bitchordShowControls: tab.bitchordShowControls
        }
    }

    SettingsRow {
        rootObj: card.rootObj
        settingId: "bar_bitchord_info_mode"
        searchKeywords: "bitchord music song track duration time position length author artist"
        baseColor: Qt.alpha(ThemeBackend.surface1, 0.35)
        icon: "󰥔"
        title: I18n.t("guide.bar.media.info_mode.title", "Secondary info")
        description: I18n.t("guide.bar.media.info_mode.desc", "Choose whether to show the song duration or its author")
        visible: !card.tab.isSideBar
        searchable: !card.tab.isSideBar
        hiddenByConfig: card.tab.isSideBar

        Switch {
            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
            implicitWidth: rootObj.s(200)
            implicitHeight: rootObj.s(32)
            cornerRadius: ThemeBackend.borderRadius
            fontPixelSize: rootObj.s(11)
            options: [
                I18n.t("guide.bar.media.info_mode.duration", "Duration"),
                I18n.t("guide.bar.media.info_mode.author", "Author")
            ]
            currentIndex: card.tab.bitchordInfoMode === "author" ? 1 : 0
            accentColor: ThemeBackend.mauve
            baseColor: ThemeBackend.surface0
            textColor: ThemeBackend.text
            activeTextColor: ThemeBackend.crust
            onToggled: function(idx) {
                card.tab.setBitchordInfoMode(idx === 1 ? "author" : "duration");
            }
        }
    }

    SettingsRow {
        rootObj: card.rootObj
        settingId: "bar_bitchord_width"
        searchKeywords: "bitchord music song track size width length resize"
        baseColor: Qt.alpha(ThemeBackend.surface1, 0.35)
        icon: "󰩨"
        title: I18n.t("guide.bar.media.width.title", "Width")
        description: I18n.t("guide.bar.media.width.desc", "Width of the song title area")
        visible: !card.tab.isSideBar
        searchable: !card.tab.isSideBar
        hiddenByConfig: card.tab.isSideBar

        Draggable {
            id: bitchordSizeSlider
            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
            Layout.rightMargin: rootObj.s(8)
            implicitWidth: rootObj.s(220)
            implicitHeight: rootObj.s(18)
            from: 80
            to: 300
            stepSize: 1
            defaultValue: 154
            showValueBubble: true
            valueFormatter: function(v) { return Math.round(v) + "px" }
            value: card.tab.bitchordWidth
            backgroundColor: ThemeBackend.surface0
            accentColor: ThemeBackend.mauve
            handleColor: ThemeBackend.text
            handleBorderColor: ThemeBackend.mantle
            onMoved: function(val) {
                card.tab.bitchordWidth = Math.round(val);
            }
            onDragFinished: {
                card.tab.setBitchordWidth(card.tab.bitchordWidth);
            }
        }
    }

    SettingsRow {
        rootObj: card.rootObj
        settingId: "bar_bitchord_show_icon"
        searchKeywords: "bitchord music song track icon album art cover thumbnail"
        baseColor: Qt.alpha(ThemeBackend.surface1, 0.35)
        icon: "󰎈"
        title: I18n.t("guide.bar.media.show_icon.title", "Show icon")
        description: I18n.t("guide.bar.media.show_icon.desc", "Display the album art or music icon")

        Toggle {
            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
            checked: card.tab.bitchordShowIcon
            accentColor: ThemeBackend.mauve
            baseColor: ThemeBackend.surface1
            handleColor: ThemeBackend.crust
            handleOffColor: ThemeBackend.text
            onToggled: function(c) {
                card.tab.setBitchordShowIcon(c);
            }
        }
    }

    SettingsRow {
        rootObj: card.rootObj
        settingId: "bar_bitchord_show_controls"
        searchKeywords: "bitchord music song track controls buttons play pause previous next"
        baseColor: Qt.alpha(ThemeBackend.surface1, 0.35)
        icon: "󰐊"
        title: I18n.t("guide.bar.media.show_controls.title", "Show controls")
        description: I18n.t("guide.bar.media.show_controls.desc", "Display the previous, play and next buttons")

        Toggle {
            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
            checked: card.tab.bitchordShowControls
            accentColor: ThemeBackend.mauve
            baseColor: ThemeBackend.surface1
            handleColor: ThemeBackend.crust
            handleOffColor: ThemeBackend.text
            onToggled: function(c) {
                card.tab.setBitchordShowControls(c);
            }
        }
    }
}
