import QtQuick

Rectangle {
    id: root
    property string label
    property color textColor: "#e8f4f0"
    property color fillColor: "#30ffffff"
    property bool active: true
    signal clicked()

    implicitWidth: lbl.implicitWidth + 24
    implicitHeight: 30
    radius: 8
    opacity: active ? 1 : 0.4
    color: active && mouse.containsMouse ? Qt.lighter(fillColor, 1.4) : fillColor

    Text {
        id: lbl
        anchors.centerIn: parent
        text: root.label
        color: root.textColor
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 13
        font.weight: Font.Bold
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.active
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
