import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: clips
    required property var app
    implicitHeight: 510
    function focusSearch() { search.forceActiveFocus(); }
    property var filtered: (app.clipboard.entries || []).filter(e => e.text.toLowerCase().indexOf(search.text.toLowerCase()) >= 0)
    ColumnLayout {
        anchors.fill: parent; spacing: 14
        RowLayout {
            Layout.fillWidth: true
            SField { id: search; placeholderText: "Search copied text or images…"; Layout.fillWidth: true; focus: true; onAccepted: if (clips.filtered.length) app.action("clipboard-copy", {key:clips.filtered[0].key}); Accessible.name: "Search clipboard" }
            SButton { text: "↻"; onClicked: app.request("clipboard"); Accessible.name: "Refresh clipboard" }
        }
        SText { text: "Click to copy · Pin items you want to keep"; color: Theme.muted; font.pixelSize: 11 }
        ListView {
            id: list
            Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 9
            model: clips.filtered
            ScrollBar.vertical: ScrollBar {}
            delegate: SCard {
                required property var modelData
                width: list.width - 12; height: modelData.kind === "image" && modelData.image ? 130 : 72
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: app.action("clipboard-copy", {key:modelData.key}) }
                RowLayout {
                    anchors.fill: parent; anchors.margins: 12; spacing: 14
                    Image { visible: modelData.kind === "image" && modelData.image !== ""; source: visible ? modelData.image : ""; Layout.preferredWidth: 140; Layout.fillHeight: true; fillMode: Image.PreserveAspectFit; asynchronous: true; cache: false }
                    ColumnLayout {
                        Layout.fillWidth: true; spacing: 6
                        SText { text: modelData.pinned ? "PINNED" : modelData.kind === "image" ? "IMAGE" : "TEXT"; color: modelData.pinned ? Theme.gold : Theme.jade; font.pixelSize: 9; font.letterSpacing: 2 }
                        SText { text: modelData.text.replace(/\s+/g, " "); Layout.fillWidth: true; maximumLineCount: modelData.kind === "image" ? 3 : 2; wrapMode: Text.WrapAnywhere; elide: Text.ElideRight; font.pixelSize: 12 }
                    }
                    SButton { text: modelData.pinned ? "Unpin" : "Pin"; implicitWidth: 60; implicitHeight: 34; onClicked: app.action("clipboard-pin", {key:modelData.key}) }
                }
            }
            SText { anchors.centerIn: parent; visible: clips.filtered.length === 0; text: search.text ? "No matching items." : "Copy text or an image to see it here."; color: Theme.muted; font.pixelSize: 12 }
        }
    }
}
