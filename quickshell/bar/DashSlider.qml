// Minimal horizontal slider: a track, a filled part and a round knob.
// It doesn't store its own value; the owner binds `value` and reacts to
// `moved`, so the slider always shows the real system state.
import QtQuick

Item {
    id: slider

    property real value: 0              // 0..1, bound by the owner
    property color fillColor: Theme.accent
    signal moved(real value)            // emitted while clicking or dragging

    implicitHeight: 20

    // Background track
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 6
        radius: 3
        color: Theme.pillHover

        // Filled portion up to the current value
        Rectangle {
            width: parent.width * slider.value
            height: parent.height
            radius: parent.radius
            color: slider.fillColor
        }
    }

    // Knob, kept inside the track at both ends
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        x: slider.value * (slider.width - width)
        width: 16
        height: 16
        radius: 8
        color: Theme.fg
    }

    MouseArea {
        anchors.fill: parent

        function update(x) {
            slider.moved(Math.max(0, Math.min(1, x / width)));
        }

        onPressed: mouse => update(mouse.x)
        onPositionChanged: mouse => update(mouse.x)  // only fires while pressed
    }
}
