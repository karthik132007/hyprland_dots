import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: dashboard
    required property var app
    implicitHeight: 500
    property int monthOffset: 0
    property date month: new Date(app.now.getFullYear(), app.now.getMonth() + monthOffset, 1)
    property int firstDay: (month.getDay() + 6) % 7
    property int focusSeconds: app.status.timer.running ? Math.max(0, Math.ceil(app.status.timer.deadline - app.now.getTime() / 1000)) : app.status.timer.remaining
    RowLayout {
        anchors.fill: parent; spacing: 22
        ColumnLayout {
            Layout.preferredWidth: (dashboard.width - 22) / 2; Layout.minimumWidth: 0; Layout.maximumWidth: (dashboard.width - 22) / 2; Layout.fillHeight: true; spacing: 16
            SCard {
                Layout.fillWidth: true; Layout.preferredHeight: 192
                Image { source: "assets/blossom.svg"; anchors.right: parent.right; anchors.bottom: parent.bottom; width: 210; height: 158; opacity: Theme.dark ? 0.48 : 0.7 }
                Column {
                    anchors.left: parent.left; anchors.top: parent.top; anchors.margins: 22; spacing: 8
                    SText { text: app.now.getHours() < 12 ? "Good morning." : app.now.getHours() < 17 ? "Good afternoon." : "Good evening."; color: Theme.muted; font.pixelSize: 13 }
                    SText { text: Qt.formatTime(app.now, "HH:mm"); font.pixelSize: 54; font.weight: Font.Normal }
                    SText { text: Qt.formatDate(app.now, "dddd, d MMMM"); color: Theme.pink; font.pixelSize: 13 }
                }
            }
            SCard {
                Layout.fillWidth: true; Layout.preferredHeight: 150
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 18; spacing: 8
                    RowLayout {
                        SText { text: app.weather.city || app.settings.city; color: Theme.jade; Layout.fillWidth: true }
                        SButton { text: "↻"; implicitHeight: 28; implicitWidth: 30; Accessible.name: "Refresh weather"; onClicked: app.request("weather", {force: true}) }
                    }
                    RowLayout {
                        SText { text: app.weather.temperature !== undefined ? app.weather.temperature + "°" : "—"; font.pixelSize: 36 }
                        ColumnLayout {
                            Layout.fillWidth: true
                            SText { text: app.weather.description || app.weather.error || "Fetching weather…"; Layout.fillWidth: true; wrapMode: Text.WordWrap; font.pixelSize: 12 }
                            SText { text: app.weather.high !== undefined ? "H " + app.weather.high + "°  L " + app.weather.low + "°  ·  " + app.weather.humidity + "% humidity" : ""; color: Theme.muted; font.pixelSize: 10 }
                        }
                    }
                    SText { text: "Open-Meteo" + (app.weather.stale ? " · cached / offline" : ""); color: Theme.muted; font.pixelSize: 9 }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                SField { id: city; text: app.settings.city; placeholderText: "Weather city"; Layout.fillWidth: true; implicitHeight: 38; onAccepted: app.action("city", {city: text}); Accessible.name: "Weather city" }
                SButton { text: "Set"; implicitHeight: 38; onClicked: app.action("city", {city: city.text}) }
            }
            Item { Layout.fillHeight: true }
            RowLayout {
                SButton { text: "Apps"; onClicked: { app.close(); app.action("apps"); } }
                SButton { text: "Moods"; onClicked: app.open("moods", 960) }
                SButton { text: "Clipboard"; onClicked: app.open("clipboard", 960) }
            }
        }
        ColumnLayout {
            Layout.fillWidth: true; Layout.minimumWidth: 0; Layout.fillHeight: true; spacing: 16
            SCard {
                Layout.fillWidth: true; Layout.preferredHeight: 272
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 18; spacing: 12
                    RowLayout {
                        SButton { text: "‹"; implicitWidth: 28; implicitHeight: 28; onClicked: dashboard.monthOffset-- }
                        SText { text: Qt.formatDate(dashboard.month, "MMMM yyyy"); Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; color: Theme.gold }
                        SButton { text: "›"; implicitWidth: 28; implicitHeight: 28; onClicked: dashboard.monthOffset++ }
                    }
                    GridLayout {
                        columns: 7; rowSpacing: 5; columnSpacing: 5; Layout.fillWidth: true; Layout.fillHeight: true
                        Repeater { model: ["M","T","W","T","F","S","S"]; SText { required property string modelData; text: modelData; color: Theme.muted; Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; font.pixelSize: 10 } }
                        Repeater {
                            model: 42
                            Rectangle {
                                required property int index
                                property date day: new Date(dashboard.month.getFullYear(), dashboard.month.getMonth(), index - dashboard.firstDay + 1)
                                property bool today: day.toDateString() === app.now.toDateString()
                                Layout.fillWidth: true; Layout.fillHeight: true; Layout.minimumHeight: 22
                                radius: 6; color: today ? Theme.pink : "transparent"
                                SText { anchors.centerIn: parent; text: parent.day.getDate(); font.pixelSize: 11; color: parent.today ? Theme.bg : parent.day.getMonth() === dashboard.month.getMonth() ? Theme.text : Theme.alpha(Theme.muted, 0.35) }
                            }
                        }
                    }
                }
            }
            SCard {
                Layout.fillWidth: true; Layout.preferredHeight: 122
                RowLayout {
                    anchors.fill: parent; anchors.margins: 18; spacing: 16
                    ColumnLayout {
                        Layout.fillWidth: true
                        SText { text: "FOCUS"; color: Theme.pink; font.pixelSize: 10; font.letterSpacing: 2 }
                        SText { text: String(Math.floor(dashboard.focusSeconds / 60)).padStart(2, "0") + ":" + String(dashboard.focusSeconds % 60).padStart(2, "0"); font.pixelSize: 28 }
                        SText { text: dashboard.focusSeconds === 0 ? "Session complete. Take a breath." : "One thing at a time."; color: Theme.muted; font.pixelSize: 10 }
                    }
                    ColumnLayout {
                        SButton { text: app.status.timer.running ? "Pause" : dashboard.focusSeconds === 0 ? "Again" : "Start"; accent: true; implicitHeight: 34; onClicked: app.action("timer", {action:"toggle"}) }
                        SButton { text: "Reset"; implicitHeight: 30; onClicked: app.action("timer", {action:"reset"}) }
                    }
                }
            }
            SCard {
                Layout.fillWidth: true; Layout.fillHeight: true; Layout.minimumHeight: 72
                RowLayout {
                    anchors.fill: parent; anchors.margins: 18
                    SText { text: "󰁹"; color: Theme.jade; font.pixelSize: 26 }
                    ColumnLayout {
                        Layout.fillWidth: true
                        SText { text: app.status.battery.value + "%  ·  " + app.status.battery.status; font.pixelSize: 12 }
                        SText { text: app.status.battery.estimate ? app.status.battery.estimate + " estimated" : "Power at a glance"; font.pixelSize: 10; color: Theme.muted }
                    }
                }
            }
        }
    }
}
