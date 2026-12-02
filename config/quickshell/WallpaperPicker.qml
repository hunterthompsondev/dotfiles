import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

Scope {
    id: root
    property string textColor: "#e8f4f0"
    property string bgColor: "#f20d1117"
    property string accentColor: "#5e81ac"

    LazyLoader {
        active: WallpaperService.open

        PanelWindow {
            screen: WallpaperService.modalScreen ?? Quickshell.screens[0]
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            Item {
                anchors.fill: parent
                focus: true
                Keys.onEscapePressed: WallpaperService.close()

                // Click outside the modal to dismiss
                MouseArea {
                    anchors.fill: parent
                    onClicked: WallpaperService.close()
                }

                Rectangle {
                    id: modal
                    width: 640
                    height: 460
                    y: 60
                    anchors.horizontalCenter: parent.horizontalCenter
                    radius: 16
                    color: root.bgColor
                    border.color: "#403b4252"
                    border.width: 2

                    // Swallow clicks so they don't dismiss the modal
                    MouseArea {
                        anchors.fill: parent
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                text: "Wallpapers"
                                color: root.textColor
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 16
                                font.weight: Font.Bold
                            }

                            Item { Layout.fillWidth: true }

                            PillButton {
                                label: "\uf074  Random"
                                textColor: root.textColor
                                active: WallpaperService.wallpapers.length > 0
                                onClicked: WallpaperService.random()
                            }

                            PillButton {
                                label: "Apply"
                                textColor: root.textColor
                                fillColor: root.accentColor
                                active: WallpaperService.pending !== ""
                                onClicked: WallpaperService.apply(WallpaperService.pending)
                            }

                            PillButton {
                                label: "\uf00d"
                                textColor: root.textColor
                                onClicked: WallpaperService.close()
                            }
                        }

                        GridView {
                            id: grid
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true
                            boundsBehavior: Flickable.StopAtBounds
                            cellWidth: Math.floor(width / 3)
                            cellHeight: Math.floor(cellWidth * 0.62)
                            model: WallpaperService.wallpapers

                            Connections {
                                target: WallpaperService
                                function onPendingChanged() {
                                    var i = WallpaperService.wallpapers.indexOf(WallpaperService.pending)
                                    if (i >= 0)
                                        grid.positionViewAtIndex(i, GridView.Contain)
                                }
                            }

                            delegate: Item {
                                id: cell
                                required property string modelData
                                width: grid.cellWidth
                                height: grid.cellHeight

                                readonly property bool isPending: WallpaperService.pending === modelData
                                readonly property bool isCurrent: WallpaperService.current === modelData

                                ClippingWrapperRectangle {
                                    anchors.fill: parent
                                    anchors.margins: 5
                                    radius: 10
                                    color: "#20000000"

                                    Image {
                                        anchors.fill: parent
                                        source: WallpaperService.fileUrl(cell.modelData)
                                        sourceSize.width: 320
                                        fillMode: Image.PreserveAspectCrop
                                        asynchronous: true
                                        smooth: true
                                        cache: true
                                    }
                                }

                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 5
                                    radius: 10
                                    color: "transparent"
                                    border.width: cell.isPending ? 3 : (hover.containsMouse || cell.isCurrent ? 2 : 0)
                                    border.color: cell.isPending ? root.accentColor : "#80e8f4f0"
                                }

                                MouseArea {
                                    id: hover
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: WallpaperService.apply(cell.modelData)
                                }
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: WallpaperService.wallpapers.length === 0
                                text: "No images found in Pictures/wallpapers"
                                color: root.textColor
                                opacity: 0.6
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 13
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            elide: Text.ElideMiddle
                            color: root.textColor
                            opacity: 0.6
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 12
                            text: WallpaperService.pending !== ""
                                  ? WallpaperService.baseName(WallpaperService.pending)
                                  : "Click a wallpaper to apply it, or hit Random to browse"
                        }
                    }
                }
            }
        }
    }
}
