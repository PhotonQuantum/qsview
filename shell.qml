import Quickshell
import Quickshell.Wayland
import QtQuick

pragma ComponentBehavior: Bound

ShellRoot {
    PanelWindow {
        id: win

        property string imagePath: "/home/lightquantum/Pictures/screenshot-20251026-220603.png"
        property real zoomLevel: 1.0
        property real minZoom: 0.1
        property real maxZoom: 5.0
        property real zoomStep: 0.1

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

        Item {
            id: container

            // Size container based on image dimensions and zoom (no longer affects window size)
            width: img.sourceSize.width * win.zoomLevel
            height: img.sourceSize.height * win.zoomLevel

            Component.onCompleted: {
                // Center the image on screen (use screen dimensions, not window)
                x = (win.screen.width - width) / 2
                y = (win.screen.height - height) / 2
            }

            Image {
                id: img
                source: win.imagePath
                anchors.fill: parent

                // Use actual image dimensions
                fillMode: Image.PreserveAspectFit

                // Smooth scaling for better quality
                smooth: true
                mipmap: true

                onStatusChanged: {
                    if (status == Image.Error) {
                        console.log("Error loading image:", win.imagePath)
                    }
                }
            }

            WheelHandler {
                onWheel: (event) => {
                    var delta = event.angleDelta.y / 120
                    var newZoom = win.zoomLevel + (delta * win.zoomStep)
                    win.zoomLevel = Math.max(win.minZoom, Math.min(win.maxZoom, newZoom))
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
                        pinchStartZoom = win.zoomLevel
                        centroidStart = centroid.position
                        containerPosStart = Qt.point(container.x, container.y)
                    }
                }

                onScaleChanged: {
                    var newZoom = pinchStartZoom * activeScale

                    // Update zoom
                    win.zoomLevel = Math.max(win.minZoom, Math.min(win.maxZoom, newZoom))

                    var effectiveZoom = win.zoomLevel / pinchStartZoom

                    // Adjust container position to keep centroid point fixed
                    container.x = containerPosStart.x - centroidStart.x * (effectiveZoom - 1)
                    container.y = containerPosStart.y - centroidStart.y * (effectiveZoom - 1)
                }
            }

            DragHandler {
                target: container
            }

            // Close button
            Rectangle {
                id: closeButton
                width: 30
                height: 30
                radius: 15
                color: "#80000000" // Semi-transparent black
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 20

                Text {
                    text: "✕"
                    font.pixelSize: 15
                    font.bold: true
                    color: "white"
                    anchors.centerIn: parent
                }

                TapHandler {
                    onTapped: Qt.quit()
                }

                // Hover effect
                HoverHandler {
                    id: hoverHandler
                }

                opacity: hoverHandler.hovered ? 0.9 : 0.6

                Behavior on opacity {
                    NumberAnimation { duration: 150 }
                }
            }
        }
    }
}