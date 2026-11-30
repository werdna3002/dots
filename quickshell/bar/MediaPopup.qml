// Media popover under the centre pill, opened by left-clicking the track.
// Same click-outside-to-close trick as Dashboard.qml.
import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: popup

    signal closeRequested()

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    color: "transparent"

    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-media"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    MouseArea {
        anchors.fill: parent
        focus: true
        onClicked: popup.closeRequested()
        Keys.onEscapePressed: popup.closeRequested()
    }

    Rectangle {
        anchors.top: parent.top
        anchors.topMargin: 46
        anchors.horizontalCenter: parent.horizontalCenter

        width: 340
        height: mediaCard.implicitHeight + 16
        radius: 18
        color: Theme.glass
        border.color: Theme.glassEdge
        border.width: 1

        // Swallow clicks on the card so they don't reach the catcher behind
        MouseArea { anchors.fill: parent }

        MediaCard {
            id: mediaCard
            anchors.fill: parent
            anchors.margins: 8
            visualiserActive: popup.visible
            color: "transparent"
        }
    }
}
