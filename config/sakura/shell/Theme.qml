pragma Singleton
import QtQuick
QtObject {
    property color bg: "#101014"
    property color surface: "#211E28"
    property color raised: "#302A36"
    property color text: "#F4EAF0"
    property color muted: "#C8BAC6"
    property color pink: "#F2A7B5"
    property color jade: "#8CCBB5"
    property color gold: "#D5B77A"
    property color border: "#50424E"
    property bool dark: true
    readonly property string font: "Maple Mono NF"
    readonly property int duration: 180
    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a); }
    function apply(values) { for (let key in values) if (key !== "font" && key !== "duration" && key !== "alpha" && key !== "apply") this[key] = values[key]; }
}
