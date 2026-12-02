import QtQuick
import QtQuick.Layouts

Item {
    id: moods
    required property var app
    implicitHeight: 290
    property var choices: [
        {key:"blossom-dawn",name:"Blossom Dawn",description:"Warm cream. Rose ink.\nA little morning light.",bg:"#F3E6E9",fg:"#39252E",pink:"#9B3D5D",jade:"#3C6659",gold:"#876126"},
        {key:"jade-dusk",name:"Jade Dusk",description:"Plum shadows. Soft jade.\nYour Sakura palette.",bg:"#211E28",fg:"#F4EAF0",pink:"#F2A7B5",jade:"#8CCBB5",gold:"#D5B77A"},
        {key:"ink-night",name:"Ink Night",description:"Deep ink. Dusty petals.\nQuiet after dark.",bg:"#111116",fg:"#EFE3EC",pink:"#DA97B0",jade:"#A8C3BB",gold:"#C7B38B"}
    ]
    ColumnLayout {
        anchors.fill: parent; spacing: 14
        SText { text: "Choose the atmosphere."; font.pixelSize: 25 }
        RowLayout {
            Layout.fillWidth: true; Layout.fillHeight: true; spacing: 12
            Repeater {
                model: moods.choices
                Rectangle {
                    required property var modelData
                    Layout.fillWidth: true; Layout.fillHeight: true; radius: 18; color: modelData.bg
                    border.width: app.settings.mood === modelData.key ? 2 : 1
                    border.color: app.settings.mood === modelData.key ? Theme.pink : Theme.border
                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: 18; spacing: 14
                        Row {
                            spacing: 6
                            Repeater { model: [modelData.pink,modelData.jade,modelData.gold]; Rectangle { required property string modelData; width: 18; height: 18; radius: 9; color: modelData } }
                        }
                        SText { text: modelData.name; color: modelData.fg; font.pixelSize: 16; Layout.fillWidth: true }
                        SText { text: modelData.description; color: modelData.fg; opacity: 0.75; font.pixelSize: 11; Layout.fillWidth: true; wrapMode: Text.WordWrap; lineHeight: 1.4 }
                        Item { Layout.fillHeight: true }
                        SButton { Layout.fillWidth: true; text: app.settings.mood === modelData.key ? "Selected" : "Apply"; enabled: app.busyAction !== "mood"; onClicked: app.action("mood", {name:modelData.key}) }
                    }
                }
            }
        }
        SText { text: "Wallpaper stays with skwd. Fonts and icon choices stay yours."; color: Theme.muted; font.pixelSize: 10 }
    }
}
