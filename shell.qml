pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

ShellRoot {
    PanelWindow {
        id: win

        property var imagePath: ""
        property real zoomLevel: 1.0
        property real minZoom: 0.1
        property real maxZoom: 5.0
        property real zoomStep: 0.1

        visible: imagePath !== ""

        IpcHandler {
            target: "viewer"

            function load(path: string): void {
                win.imagePath = path;
                win.zoomLevel = 1.0;
            }
        }

        // Make panel fill entire screen (no resize = no flickering)
        anchors.left: true
        anchors.right: true
        anchors.top: true
        anchors.bottom: true

        // Transparent background
        color: "transparent"

        // Region mask - only image area is interactive, clicks outside pass through
        mask: Region {
            item: container
        }

        HoverHandler {
            id: winHoverHandler
        }

        Item {
            id: container

            // Size container based on image dimensions and zoom (no longer affects window size)
            width: img.sourceSize.width * win.zoomLevel
            height: img.sourceSize.height * win.zoomLevel

            Image {
                id: img
                source: win.imagePath
                anchors.fill: parent

                onSourceSizeChanged: {
                    // Re-center image when source size changes (new image loaded)
                    container.x = (win.screen.width - img.sourceSize.width) / 2;
                    container.y = (win.screen.height - img.sourceSize.height) / 2;
                }

                // Use actual image dimensions
                fillMode: Image.PreserveAspectFit

                // Smooth scaling for better quality
                smooth: true
                mipmap: true

                onStatusChanged: {
                    if (status == Image.Error) {
                        console.log("Error loading image:", win.imagePath);
                    }
                }
            }

            WheelHandler {
                onWheel: event => {
                    var delta = event.angleDelta.y / 120;
                    var newZoom = win.zoomLevel + (delta * win.zoomStep);
                    win.zoomLevel = Math.max(win.minZoom, Math.min(win.maxZoom, newZoom));
                }
            }

            PinchHandler {
                // Disable default transform handling - we handle zoom manually
                target: null

                property real pinchStartZoom: 1.0
                property point centroidStart: Qt.point(0, 0)
                property point containerPosStart: Qt.point(0, 0)

                onActiveChanged: {
                    if (active) {
                        pinchStartZoom = win.zoomLevel;
                        centroidStart = centroid.position;
                        containerPosStart = Qt.point(container.x, container.y);
                    }
                }

                onScaleChanged: {
                    var newZoom = pinchStartZoom * activeScale;

                    // Update zoom
                    win.zoomLevel = Math.max(win.minZoom, Math.min(win.maxZoom, newZoom));

                    var effectiveZoom = win.zoomLevel / pinchStartZoom;

                    // Adjust container position to keep centroid point fixed
                    container.x = containerPosStart.x - centroidStart.x * (effectiveZoom - 1);
                    container.y = containerPosStart.y - centroidStart.y * (effectiveZoom - 1);
                }
            }

            DragHandler {
                target: container
            }

            // Close button
            Rectangle {
                id: closeButton
                width: 26
                height: 26
                radius: 13
                color: '#ffffff' // Semi-transparent black
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 15

                Text {
                    text: "✕"
                    font.pixelSize: 15
                    font.bold: true
                    color: "black"
                    anchors.centerIn: parent
                }

                TapHandler {
                    onTapped: {
                        win.imagePath = "";
                    }
                }

                // Hover effect
                HoverHandler {
                    id: hoverHandler
                }

                opacity: hoverHandler.hovered ? 1 : 0.8

                Behavior on opacity {
                    NumberAnimation {
                        duration: 150
                    }
                }
            }

            // Drag-to-external-app button
            Rectangle {
                id: dragButton
                width: 100
                height: 30
                radius: 15
                color: "#ffffff" // Semi-transparent black
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.margins: 20

                WrapperItem {
                    anchors.fill: parent
                    RowLayout {
                        Text {
                            text: "☰"
                            font.pixelSize: 15
                            font.bold: true
                            color: "black"
                            horizontalAlignment: Text.AlignHCenter
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                        }
                        Text {
                            text: "Drag"
                            font.pixelSize: 12
                            color: "black"
                            Layout.alignment: Qt.AlignVCenter
                        }
                        Text {
                            text: "☰"
                            font.pixelSize: 15
                            font.bold: true
                            color: "black"
                            horizontalAlignment: Text.AlignHCenter
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                        }
                    }
                }

                // Drag properties for external app drag-and-drop
                Drag.dragType: Drag.Automatic
                Drag.supportedActions: Qt.CopyAction
                Drag.mimeData: {
                    "text/uri-list": "file://" + win.imagePath
                }
                Drag.imageSource: win.imagePath
                Drag.imageSourceSize: Qt.size(128, 128)
                Drag.active: exportDragHandler.active

                Drag.onMimeDataChanged: {
                    console.log("Drag mime data changed:", Drag.mimeData["text/uri-list"]);
                }

                Drag.onTargetChanged: {
                    console.log("Drag target changed to", Drag.target);
                }

                Drag.onDragFinished: {
                    if (!winHoverHandler.hovered) {
                        win.imagePath = "";
                    }
                }

                DragHandler {
                    id: exportDragHandler
                }

                // Hover effect
                HoverHandler {
                    id: dragHoverHandler
                    cursorShape: Qt.ClosedHandCursor
                }

                opacity: dragHoverHandler.hovered ? 1 : 0.8

                Behavior on opacity {
                    NumberAnimation {
                        duration: 150
                    }
                }
            }
        }
    }
}
