import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

ShellRoot {
    id: shell
    property string base: Quickshell.env("HOME") + "/.config/sakura"
    property string page: "dashboard"
    property bool opened: false
    property int pointerX: 960
    property int sequence: 0
    property var pending: ({})
    property var settings: ({city: "Rajahmundry", mood: "jade-dusk"})
    property var status: ({battery: {value: 0, status: "", estimate: ""}, audio: {value: 0, muted: false}, mic: {value: 0, muted: false}, brightness: 0, timer: {remaining: 1500, total: 1500, running: false}})
    property var weather: ({city: "Rajahmundry"})
    property var network: ({enabled: true, networks: [], profiles: []})
    property var bluetooth: ({available: true, enabled: false, devices: []})
    property var audio: ({devices: []})
    property var clipboard: ({entries: []})
    property string notice: ""
    property string busyAction: ""
    property date now: new Date()
    property int previewCount: 0
    property var panelScreen: null
    property bool osdOpen: false
    property string osdKind: "volume"
    property int osdValue: 0
    property bool osdMuted: false

    function request(type, data) {
        if (!bridge.running) { notice = "Desktop controls are starting…"; return 0; }
        let id = ++sequence;
        bridge.write(JSON.stringify({type: type, id: id, data: data || {}}) + "\n");
        return id;
    }
    function action(name, args) {
        let id = request("action", {name: name, args: args || {}});
        if (id) { pending[id] = name; busyAction = name; }
    }
    function refresh() {
        request("status");
        if (["network", "bluetooth", "audio", "clipboard"].indexOf(page) >= 0) request(page);
    }
    function open(name, x) {
        if (["dashboard", "overview", "network", "bluetooth", "audio", "brightness", "clipboard", "moods"].indexOf(name) < 0) return;
        if (opened && page === name) { close(); return; }
        page = name; pointerX = x; notice = ""; now = new Date();
        let monitor = Hyprland.focusedMonitor;
        panelScreen = monitor ? Quickshell.screens.find(s => s.name === monitor.name) : null;
        opened = true;
        Qt.callLater(() => { surface.forceActiveFocus(); if (page === "clipboard" && content.item) content.item.focusSearch(); });
        request("config"); refresh();
        if (name === "dashboard") request("weather");
        if (name === "overview") { Hyprland.refreshToplevels(); Hyprland.refreshWorkspaces(); }
    }
    function close() { opened = false; }
    onOpenedChanged: if (opened) Qt.callLater(() => surface.forceActiveFocus())
    function showOsd(kind, value, muted) {
        let monitor = Hyprland.focusedMonitor;
        panelScreen = monitor ? Quickshell.screens.find(s => s.name === monitor.name) : null;
        osdKind = kind; osdValue = value; osdMuted = muted; osdOpen = true; osdTimeout.restart();
        if (opened) request("status");
    }
    function receive(message) {
        if (message.type === "action") {
            let name = pending[message.id] || ""; delete pending[message.id]; busyAction = "";
            if (message.error) { notice = message.error; return; }
            notice = message.data.message || "";
            if (message.data.copied || ["network-editor", "bluetooth-editor", "apps", "wallpaper"].indexOf(name) >= 0) { close(); return; }
            if (name === "city") { request("config"); request("weather", {force: true}); }
            else if (name === "mood") { request("config"); notice = "Mood applied"; }
            else refresh();
            return;
        }
        if (message.error) { notice = message.error; return; }
        if (message.type === "contrast") return;
        if (message.type === "config") { settings = message.data.settings; Theme.apply(message.data.theme); }
        else shell[message.type] = message.data;
    }
    Process {
        id: bridge
        command: ["python3", shell.base + "/shell/backend.py"]
        stdinEnabled: true
        running: true
        stdout: SplitParser {
            onRead: line => { try { shell.receive(JSON.parse(line)); } catch (error) { console.warn("Invalid backend response:", error); } }
        }
        onStarted: { shell.request("config"); shell.request("status"); }
        onExited: { shell.notice = "Desktop controls stopped. Reopen the panel to retry."; restartBridge.restart(); }
    }
    Timer { id: restartBridge; interval: 2000; onTriggered: if (!bridge.running) bridge.running = true }
    Timer { interval: 1000; running: shell.opened || shell.status.timer.running; repeat: true; onTriggered: { shell.now = new Date(); if (shell.status.timer.running && shell.status.timer.deadline <= shell.now.getTime() / 1000) shell.request("status"); } }
    Timer { interval: 6000; running: shell.opened; repeat: true; onTriggered: shell.refresh() }
    Timer { interval: 30000; running: true; repeat: true; onTriggered: shell.request("contrast") }
    Timer { id: osdTimeout; interval: 1600; onTriggered: shell.osdOpen = false }
    IpcHandler {
        target: "sakura"
        function toggle(name: string, x: int): void { shell.open(name, x); }
        function close(): void { shell.close(); }
        function osd(kind: string, value: int, muted: bool): void { shell.showOsd(kind, value, muted); }
        function state(): string { return JSON.stringify({page: shell.page, opened: shell.opened, previews: shell.previewCount, backend: bridge.running, mood: shell.settings.mood, notice: shell.notice, osd: shell.osdOpen}); }
    }
    PanelWindow {
        id: panel
        screen: shell.panelScreen || Quickshell.screens[0]
        anchors { top: true; right: true; bottom: true; left: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "sakura-panels"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        color: "transparent"
        visible: shell.opened || surface.opacity > 0.01
        property bool large: ["overview", "dashboard", "clipboard", "moods"].indexOf(shell.page) >= 0
        Rectangle { anchors.fill: parent; color: panel.large ? "#50000000" : "transparent"; opacity: surface.opacity }
        MouseArea { anchors.fill: parent; onClicked: shell.close() }
        FocusScope {
            id: surface
            width: Math.min(panel.width - 48, shell.page === "overview" ? 1120 : shell.page === "dashboard" ? 900 : shell.page === "clipboard" ? 780 : shell.page === "moods" ? 820 : 420)
            height: Math.min(panel.height - 110, ({overview:560,dashboard:500,clipboard:510,moods:290,audio:480,brightness:220,network:430,bluetooth:430})[shell.page] + 96 + (shell.notice ? 38 : 0))
            x: panel.large ? (panel.width - width) / 2 : Math.max(14, Math.min(panel.width - width - 14, shell.pointerX - width / 2))
            y: (panel.large ? Math.max(64, (panel.height - height) / 2) : 62) + (shell.opened ? 0 : -12)
            opacity: shell.opened ? 1 : 0
            focus: shell.opened
            Keys.onEscapePressed: shell.close()
            Behavior on opacity { NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }
            Behavior on y { NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }
            Rectangle {
                anchors.fill: parent; radius: 24
                color: Theme.alpha(Theme.surface, 0.96)
                border.width: 1; border.color: Theme.alpha(Theme.border, 0.8)
                MouseArea { anchors.fill: parent }
            }
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 24; spacing: 14
                RowLayout {
                    Layout.fillWidth: true
                    SText { text: ({dashboard:"SANCTUARY", overview:"WORKSPACES", network:"WI-FI", bluetooth:"BLUETOOTH", audio:"SOUND", brightness:"LIGHT & POWER", clipboard:"CLIPBOARD", moods:"DESKTOP MOODS"})[shell.page]; color: Theme.gold; font.pixelSize: 11; font.letterSpacing: 3; Layout.fillWidth: true }
                    SButton { text: "×"; implicitWidth: 34; implicitHeight: 32; onClicked: shell.close(); Accessible.name: "Close panel" }
                }
                Loader {
                    id: content
                    Layout.fillWidth: true; Layout.fillHeight: true
                    sourceComponent: shell.page === "overview" ? overviewComponent : shell.page === "dashboard" ? dashboardComponent : shell.page === "clipboard" ? clipboardComponent : shell.page === "moods" ? moodsComponent : controlsComponent
                }
                SText { visible: shell.notice !== ""; text: shell.notice; color: Theme.pink; Layout.fillWidth: true; elide: Text.ElideRight; font.pixelSize: 11 }
            }
        }
    }
    Component { id: dashboardComponent; Dashboard { app: shell } }
    Component { id: overviewComponent; Overview { app: shell } }
    Component { id: clipboardComponent; Clipboard { app: shell } }
    Component { id: moodsComponent; Moods { app: shell } }
    Component { id: controlsComponent; Controls { app: shell } }
    PanelWindow {
        id: osd
        screen: shell.panelScreen || Quickshell.screens[0]
        anchors { bottom: true }
        margins.bottom: 76
        implicitWidth: 360; implicitHeight: 78
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "sakura-osd"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        mask: Region {}
        color: "transparent"
        visible: shell.osdOpen || osdBody.opacity > 0.01
        Rectangle {
            id: osdBody
            anchors.fill: parent; anchors.margins: 4; radius: 22
            opacity: shell.osdOpen ? 1 : 0
            color: Theme.alpha(Theme.surface, 0.96)
            border.width: 1; border.color: Theme.alpha(Theme.border, 0.8)
            Behavior on opacity { NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }
            RowLayout {
                anchors.fill: parent; anchors.margins: 18; spacing: 16
                SText { text: shell.osdKind === "brightness" ? "󰃠" : shell.osdKind === "mic" ? (shell.osdMuted ? "󰍭" : "󰍬") : (shell.osdMuted ? "󰝟" : "󰕾"); font.pixelSize: 24; color: shell.osdKind === "brightness" ? Theme.gold : Theme.pink }
                ColumnLayout {
                    Layout.fillWidth: true; spacing: 7
                    RowLayout {
                        SText { text: shell.osdKind === "brightness" ? "Brightness" : shell.osdKind === "mic" ? "Microphone" : "Volume"; font.pixelSize: 11; Layout.fillWidth: true }
                        SText { text: shell.osdMuted ? "Muted" : shell.osdValue + "%"; font.pixelSize: 11; color: Theme.muted }
                    }
                    Rectangle { Layout.fillWidth: true; height: 4; radius: 2; color: Theme.raised
                        Rectangle { width: parent.width * (shell.osdMuted ? 0 : Math.min(shell.osdValue, 100)) / 100; height: 4; radius: 2; color: shell.osdKind === "brightness" ? Theme.gold : Theme.pink; Behavior on width { NumberAnimation { duration: 100 } } }
                    }
                }
            }
        }
    }
}
