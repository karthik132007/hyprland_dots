import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: controls
    required property var app
    implicitHeight: app.page === "audio" ? 480 : app.page === "brightness" ? 220 : 430
    ColumnLayout {
        anchors.fill: parent; spacing: 14
        RowLayout {
            Layout.fillWidth: true
            SText { text: ({network:"Your connections", bluetooth:"Nearby companions", audio:"Make yourself heard", brightness:"A softer light"})[app.page]; font.pixelSize: 20; Layout.fillWidth: true }
        }
        ColumnLayout {
            visible: app.page === "audio"; Layout.fillWidth: true; Layout.fillHeight: true; spacing: 12
            RowLayout { SText { text: "Output"; color: Theme.pink; Layout.fillWidth: true }
SButton { text: app.status.audio.muted ? "Unmute" : "Mute"; implicitHeight: 32; onClicked: app.action("mute") }
SText { text: app.status.audio.value + "%"; color: Theme.muted; font.pixelSize: 11 } }
            SSlider { Layout.fillWidth: true; externalValue: app.status.audio.value; onRequested: percent => app.action("volume", {value:percent}); Accessible.name: "Output volume" }
            RowLayout { SText { text: "Microphone"; color: Theme.jade; Layout.fillWidth: true }
SButton { text: app.status.mic.muted ? "Unmute" : "Mute"; implicitHeight: 32; onClicked: app.action("mute", {mic:true}) }
SText { text: app.status.mic.value + "%"; color: Theme.muted; font.pixelSize: 11 } }
            SSlider { Layout.fillWidth: true; externalValue: app.status.mic.value; accentColor: Theme.jade; onRequested: percent => app.action("volume", {value:percent,mic:true}); Accessible.name: "Microphone volume" }
            SText { text: "DEVICES"; color: Theme.gold; font.pixelSize: 10; font.letterSpacing: 2 }
            ScrollView {
                Layout.fillWidth: true; Layout.fillHeight: true; clip: true
                contentWidth: availableWidth
                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
                ColumnLayout {
                    width: controls.width; spacing: 8
                    Repeater {
                        model: app.audio.devices || []
                        SButton { required property var modelData; Layout.fillWidth: true; Layout.minimumWidth: 0; Layout.maximumWidth: controls.width; text: (modelData.active ? "● " : "○ ") + modelData.name + " · " + modelData.kind; accent: modelData.active; onClicked: app.action("audio-default", {id:modelData.id}) }
                    }
                }
            }
        }
        ColumnLayout {
            visible: app.page === "brightness"; Layout.fillWidth: true; Layout.fillHeight: true; spacing: 14
            RowLayout { SText { text: "Display brightness"; color: Theme.gold; Layout.fillWidth: true }
SText { text: app.status.brightness + "%"; color: Theme.muted } }
            SSlider { Layout.fillWidth: true; from: 5; externalValue: app.status.brightness; accentColor: Theme.gold; onRequested: percent => app.action("brightness", {value:percent}); Accessible.name: "Display brightness" }
            SCard {
                Layout.fillWidth: true; Layout.fillHeight: true
                Column { anchors.centerIn: parent; spacing: 8
                    SText { text: "󰁹  " + app.status.battery.value + "% · " + app.status.battery.status; color: Theme.jade }
                    SText { text: app.status.battery.estimate ? app.status.battery.estimate + " estimated" : "Connected to power"; color: Theme.muted; font.pixelSize: 11 }
                }
            }
        }
        ColumnLayout {
            visible: app.page === "network"; Layout.fillWidth: true; Layout.fillHeight: true; spacing: 12
            RowLayout { SText { text: app.network.enabled ? "Wi-Fi is on" : "Wi-Fi is off"; color: Theme.jade; Layout.fillWidth: true }
SButton { text: app.network.enabled ? "Turn off" : "Turn on"; implicitHeight: 34; onClicked: app.action("wifi", {enabled:!app.network.enabled}) } }
            ScrollView {
                Layout.fillWidth: true; Layout.fillHeight: true; clip: true
                contentWidth: availableWidth
                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
                ColumnLayout {
                    width: controls.width; spacing: 8
                    Repeater {
                        model: app.network.networks || []
                        SButton {
                            required property var modelData
                            Layout.fillWidth: true; Layout.minimumWidth: 0; Layout.maximumWidth: controls.width; implicitHeight: 52
                            text: (modelData.active ? "● " : "󰖩 ") + modelData.ssid + "  ·  " + modelData.signal + "%" + (modelData.active ? "" : modelData.uuid ? "  Connect" : "  Set up")
                            accent: modelData.active
                            onClicked: if (!modelData.active) app.action(modelData.uuid ? "network-connect" : "network-editor", {uuid:modelData.uuid})
                        }
                    }
                    SText { visible: !(app.network.networks || []).length; text: app.network.enabled ? "No networks found. Open settings to scan." : "Turn on Wi-Fi to see networks."; color: Theme.muted; font.pixelSize: 11; Layout.fillWidth: true; wrapMode: Text.WordWrap }
                }
            }
            SButton { text: "Network settings & new connections"; Layout.fillWidth: true; onClicked: app.action("network-editor") }
        }
        ColumnLayout {
            visible: app.page === "bluetooth"; Layout.fillWidth: true; Layout.fillHeight: true; spacing: 12
            RowLayout { SText { text: !app.bluetooth.available ? "No Bluetooth adapter" : app.bluetooth.enabled ? "Bluetooth is on" : "Bluetooth is off"; color: Theme.jade; Layout.fillWidth: true }
SButton { text: app.bluetooth.enabled ? "Turn off" : "Turn on"; implicitHeight: 34; enabled: app.bluetooth.available; onClicked: app.action("bluetooth-power", {enabled:!app.bluetooth.enabled}) } }
            ScrollView {
                Layout.fillWidth: true; Layout.fillHeight: true; clip: true
                contentWidth: availableWidth
                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
                ColumnLayout {
                    width: controls.width; spacing: 8
                    Repeater {
                        model: app.bluetooth.devices || []
                        SButton { required property var modelData; Layout.fillWidth: true; Layout.minimumWidth: 0; Layout.maximumWidth: controls.width; implicitHeight: 52; text: (modelData.connected ? "● " : " ") + modelData.name + (modelData.connected ? "  Disconnect" : "  Connect"); accent: modelData.connected; enabled: app.bluetooth.enabled; onClicked: app.action("bluetooth-connect", {address:modelData.address,connect:!modelData.connected}) }
                    }
                    SText { visible: !(app.bluetooth.devices || []).length; text: "Pair a device to keep it here."; color: Theme.muted; font.pixelSize: 12 }
                }
            }
            SButton { text: "Pair a new device…"; Layout.fillWidth: true; enabled: app.bluetooth.available; onClicked: app.action("bluetooth-editor") }
        }
        SText { visible: app.busyAction !== ""; text: "Working…"; color: Theme.muted; font.pixelSize: 10 }
    }
}
