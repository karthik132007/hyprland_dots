import QtQuick
import QtQuick.Controls
TextField {
    id: field
    implicitHeight: 44
    leftPadding: 14
    rightPadding: 14
    font.family: Theme.font
    font.pixelSize: 13
    color: Theme.text
    placeholderTextColor: Theme.muted
    selectionColor: Theme.pink
    selectedTextColor: Theme.bg
    background: Rectangle {
        radius: 12
        color: Theme.alpha(Theme.bg, 0.7)
        border.width: 1
        border.color: field.activeFocus ? Theme.pink : Theme.border
    }
}
