import QtQuick
import QtQuick.Controls
Slider {
    id: slider
    property real externalValue: 0
    property color accentColor: Theme.pink
    property int pendingValue: 0
    property bool awaiting: false
    signal requested(int percent)
    from: 0; to: 100; stepSize: 1
    implicitHeight: 32
    Binding { target: slider; property: "value"; value: slider.externalValue; when: !slider.pressed && !delay.running && !slider.awaiting; restoreMode: Binding.RestoreNone }
    onMoved: { pendingValue = Math.round(value); awaiting = true; delay.restart(); release.restart(); }
    onExternalValueChanged: if (awaiting && Math.abs(externalValue - pendingValue) < 1) { awaiting = false; release.stop(); }
    Timer { id: release; interval: 1500; onTriggered: slider.awaiting = false }
    Timer { id: delay; interval: 100; onTriggered: slider.requested(slider.pendingValue) }
    background: Rectangle {
        x: slider.leftPadding; y: slider.topPadding + slider.availableHeight / 2 - 3
        width: slider.availableWidth; height: 6; radius: 3; color: Theme.raised
        Rectangle { width: slider.visualPosition * parent.width; height: parent.height; radius: 3; color: slider.accentColor }
    }
    handle: Rectangle { x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width); y: slider.topPadding + slider.availableHeight / 2 - height / 2; implicitWidth: 16; implicitHeight: 16; radius: 8; color: Theme.text; border.width: slider.activeFocus ? 2 : 0; border.color: slider.accentColor }
}
