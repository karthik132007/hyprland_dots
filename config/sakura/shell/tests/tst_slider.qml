import QtQuick
import QtTest
import ".."

TestCase {
    name: "SakuraSlider"
    when: windowShown
    width: 360; height: 100; visible: true
    SSlider {
        id: slider
        x: 20; y: 20; width: 300; externalValue: 55
        property int emitted: -1
        onRequested: percent => emitted = percent
    }
    function test_drag_emits_user_value() {
        mouseDrag(slider, 164, 16, 86, 0, Qt.LeftButton, Qt.NoModifier, 50);
        wait(200);
        verify(slider.emitted > 75 && slider.emitted < 95);
        verify(slider.emitted !== 55);
        slider.externalValue = slider.emitted;
        tryCompare(slider, "awaiting", false);
        compare(slider.value, slider.externalValue);
    }
}
