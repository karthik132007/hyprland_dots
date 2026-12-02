import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Hyprland
import Quickshell.Wayland

Item {
    id: overview
    required property var app
    implicitHeight: 560
    property var workspaces: {
        let ids = [1,2,3,4,5,6];
        for (let ws of Hyprland.workspaces.values) if (ws.id > 0 && ids.indexOf(ws.id) < 0) ids.push(ws.id);
        return ids.sort((a,b) => a-b);
    }
    ColumnLayout {
        anchors.fill: parent; spacing: 16
        RowLayout {
            Layout.fillWidth: true
            SText { text: "A place for everything."; font.pixelSize: 25; Layout.fillWidth: true }
            SText { text: "Click a window to return · Esc to close"; font.pixelSize: 10; color: Theme.muted }
        }
        Flickable {
            Layout.fillWidth: true; Layout.fillHeight: true
            contentHeight: grid.height; clip: true
            ScrollBar.vertical: ScrollBar {}
            Grid {
                id: grid
                width: parent.width; columns: width > 760 ? 3 : 2; spacing: 14
                Repeater {
                    model: overview.workspaces
                    Rectangle {
                        id: card
                        required property int modelData
                        width: (grid.width - grid.spacing * (grid.columns - 1)) / grid.columns
                        height: 230; radius: 16; color: Theme.alpha(Theme.bg, 0.65)
                        border.width: 1
                        border.color: Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id === modelData ? Theme.pink : Theme.border
                        property var windows: Hyprland.toplevels.values.filter(t => t.workspace && t.workspace.id === modelData)
                        property var ws: Hyprland.workspaces.values.find(w => w.id === modelData)
                        MouseArea {
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            onClicked: { app.close(); Hyprland.dispatch('hl.dsp.focus({workspace=' + JSON.stringify(String(card.modelData)) + '})'); }
                        }
                        RowLayout {
                            x: 14; y: 12; width: parent.width - 28
                            SText { text: String(card.modelData).padStart(2,"0"); color: Theme.pink; font.pixelSize: 16; Layout.fillWidth: true }
                            SText { text: card.windows.length + (card.windows.length === 1 ? " window" : " windows"); color: Theme.muted; font.pixelSize: 10 }
                        }
                        Item {
                            id: canvas
                            x: 10; y: 46; width: parent.width - 20; height: parent.height - 58; clip: true
                            SText { anchors.centerIn: parent; text: "Open workspace"; visible: card.windows.length === 0; color: Theme.alpha(Theme.muted, 0.55); font.pixelSize: 11 }
                            Repeater {
                                model: card.windows
                                Item {
                                    id: windowTile
                                    required property var modelData
                                    property var geometry: modelData.lastIpcObject || ({})
                                    property var monitor: modelData.monitor ? modelData.monitor.lastIpcObject : ({})
                                    property real scaleX: canvas.width / (monitor.width || 1920)
                                    property real scaleY: canvas.height / (monitor.height || 1080)
                                    x: Math.max(0, ((geometry.at || [0,0])[0] - (monitor.x || 0)) * scaleX)
                                    y: Math.max(0, ((geometry.at || [0,0])[1] - (monitor.y || 0)) * scaleY)
                                    width: Math.max(60, (geometry.size || [1500,900])[0] * scaleX)
                                    height: Math.max(45, (geometry.size || [1500,900])[1] * scaleY)
                                    Rectangle { anchors.fill: parent; color: Theme.raised; radius: 6 }
                                    ScreencopyView {
                                        id: capture
                                        anchors.fill: parent
                                        captureSource: windowTile.modelData.wayland
                                        live: overview.app.opened && overview.app.page === "overview"
                                        constraintSize: Qt.size(Math.ceil(width), Math.ceil(height))
                                        property bool counted: false
                                        onHasContentChanged: if (hasContent && !counted) { counted = true; app.previewCount++; }
                                        Component.onDestruction: if (counted) app.previewCount--
                                    }
                                    SText { anchors.centerIn: parent; width: parent.width - 12; text: windowTile.modelData.title; visible: !capture.hasContent; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; font.pixelSize: 10 }
                                    Rectangle {
                                        anchors.bottom: parent.bottom; width: parent.width; height: 24; color: "#D0101014"; visible: tileMouse.containsMouse
                                        SText { anchors.fill: parent; anchors.margins: 5; text: windowTile.modelData.title; elide: Text.ElideRight; color: "#F4EAF0"; font.pixelSize: 9 }
                                    }
                                    MouseArea { id: tileMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { app.close(); if (windowTile.modelData.wayland) windowTile.modelData.wayland.activate(); else Hyprland.dispatch('hl.dsp.focus({window="address:' + windowTile.modelData.address + '"})'); } }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
