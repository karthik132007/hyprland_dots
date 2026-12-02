import QtQuick
import QtQuick.Controls
Button {
    id: button
    property bool accent: false
    implicitHeight: 40
    implicitWidth: Math.max(44, label.implicitWidth + 28)
    focusPolicy: Qt.StrongFocus
    hoverEnabled: true
    contentItem: SText {
        id: label
        text: button.text
        color: button.accent ? (Theme.dark ? Theme.bg : "#FFF8FC") : Theme.text
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
    background: Rectangle {
        radius: 11
        color: button.accent ? Theme.pink : (button.hovered || button.down ? Theme.alpha(Theme.pink, 0.16) : Theme.alpha(Theme.raised, 0.75))
        border.width: button.activeFocus ? 2 : 1
        border.color: button.activeFocus ? Theme.pink : Theme.alpha(Theme.border, 0.75)
        Behavior on color { ColorAnimation { duration: Theme.duration } }
    }
    Accessible.name: text
}
