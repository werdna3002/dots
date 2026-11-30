// Rounded background shared by every module group (waybar's "pills")
import QtQuick

Rectangle {
    default property alias content: row.data
    property int hpad: 10
    property alias spacing: row.spacing

    implicitWidth: row.implicitWidth + hpad * 2
    implicitHeight: 30
    radius: height / 2
    color: Theme.pill

    Row {
        id: row
        anchors.centerIn: parent
    }
}
