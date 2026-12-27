import QtQuick

Rectangle {
    id: button

    required property var colours
    required property string icon
    required property string label
    property bool filled
    signal clicked

    width: 30
    height: width
    radius: width / 2
    color: filled ? colours.m3primary : Qt.alpha(colours.m3onSurface, mouse.containsMouse ? 0.16 : 0.08)
    scale: mouse.pressed ? 0.88 : 1
    Accessible.role: Accessible.Button
    Accessible.name: label
    Accessible.onPressAction: clicked()

    Behavior on scale { NumberAnimation { duration: 120 } }

    Text {
        anchors.centerIn: parent
        text: button.icon
        color: button.filled ? button.colours.m3onPrimary : button.colours.m3onSurface
        font.family: "Material Symbols Rounded"
        font.pixelSize: button.width * 0.6
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}
