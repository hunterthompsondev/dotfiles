import QtQuick

Item {
    id: root
    required property string widgetTextColor
    property var targetScreen
    property int outerMargin: 4

    implicitWidth: pill.width + outerMargin * 2
    implicitHeight: parent.height

    Rectangle {
        id: pill
        anchors.centerIn: parent
        width: 30
        height: 30
        radius: 10
        color: mouse.containsMouse ? "#70000000" : "#50000000"

        Rectangle {
            anchors.fill: parent
            color: "transparent"
            radius: 10
            border.color: "#403b4252"
            border.width: 2
        }

        Text {
            anchors.centerIn: parent
            text: "\uf03e"
            color: root.widgetTextColor
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 14
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: WallpaperService.openOn(root.targetScreen)
        }
    }
}
