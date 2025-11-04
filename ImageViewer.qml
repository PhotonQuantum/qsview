pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Widgets

Item {
    id: root

    // Properties
    property string filePath: ""
    property int fileIndex: -1

    // Local zoom state
    property real zoomLevel: 1.0
    readonly property real minZoom: 0.1
    readonly property real maxZoom: 5.0
    readonly property real zoomStep: 0.1

    readonly property real fixedScale: 0.5

    // Signals
    signal requestToTop()
    signal closeRequested(int index)

    Rectangle {
        id: borderRect
        anchors.fill: parent
        color: "transparent"
        border.color: "#f38ba8"
        border.width: 1.5 
        z: 99
        opacity: rootHoverHandler.hovered ? 1 : 0
        MultiEffect {
            source: borderRect
            anchors.fill: borderRect
            shadowEnabled: true
            shadowColor: "#f38ba8"
            shadowBlur: 1.0
        }

        Behavior on opacity {
            NumberAnimation {
                duration: 150
            }
        }
    }

    // Size based on image dimensions and zoom
    width: img.sourceSize.width * fixedScale * zoomLevel
    height: img.sourceSize.height * fixedScale * zoomLevel

    // Click detection for bringing to front
    TapHandler {
        enabled: rootHoverHandler.hovered
        onTapped: root.requestToTop()
    }

    HoverHandler {
        id: rootHoverHandler
    }

    Image {
        id: img
        source: root.filePath
        anchors.fill: parent

        property bool isFirstLoad: true

        onSourceSizeChanged: {
            // Reset zoom when new image loads
            root.zoomLevel = 1.0;

            // Center image on first load if fileIndex is 0
            if (isFirstLoad && root.fileIndex === 0 && root.parent) {
                var parentWidth = root.parent.width;
                var parentHeight = root.parent.height;
                root.x = (parentWidth - root.width) / 2;
                root.y = (parentHeight - root.height) / 2;
                isFirstLoad = false;
            }
        }

        // Use actual image dimensions
        fillMode: Image.PreserveAspectFit

        // Smooth scaling for better quality
        smooth: true
        mipmap: true

        onStatusChanged: {
            if (status == Image.Error) {
                console.log("Error loading image:", root.filePath);
            }
        }
    }

    WheelHandler {
        onWheel: event => {
            var delta = event.angleDelta.y / 120;
            var newZoom = root.zoomLevel + (delta * root.zoomStep);
            root.zoomLevel = Math.max(root.minZoom, Math.min(root.maxZoom, newZoom));
        }
    }

    PinchHandler {
        // Disable default transform handling - we handle zoom manually
        target: null
        id: pinchHandler

        enabled: rootHoverHandler.hovered

        property real pinchStartZoom: 1.0
        property point centroidStart: Qt.point(0, 0)
        property point containerPosStart: Qt.point(0, 0)

        grabPermissions: PinchHandler.TakeOverForbidden

        onActiveChanged: {
            if (active) {
                pinchStartZoom = root.zoomLevel;
                centroidStart = centroid.position;
                containerPosStart = Qt.point(root.x, root.y);
            }
        }

        onScaleChanged: {
            var newZoom = pinchStartZoom * activeScale;

            // Update zoom
            root.zoomLevel = Math.max(root.minZoom, Math.min(root.maxZoom, newZoom));

            var effectiveZoom = root.zoomLevel / pinchStartZoom;

            // Adjust container position to keep centroid point fixed
            root.x = containerPosStart.x - centroidStart.x * (effectiveZoom - 1);
            root.y = containerPosStart.y - centroidStart.y * (effectiveZoom - 1);
        }
    }

    DragHandler {
        target: root
        onActiveChanged: {
            if (active) {
                root.requestToTop();
            }
        }
    }

    // Close button
    Rectangle {
        id: closeButton
        width: 26
        height: 26
        radius: 13
        color: '#ffffff'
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
            enabled: rootHoverHandler.hovered
            onTapped: {
                root.closeRequested(root.fileIndex);
            }
        }

        // Hover effect
        HoverHandler {
            id: hoverHandler
            cursorShape: Qt.PointingHandCursor
        }

        opacity: rootHoverHandler.hovered ? (hoverHandler.hovered ? 1 : 0.8): 0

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
        color: "#ffffff"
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
            "text/uri-list": "file://" + root.filePath
        }
        Drag.imageSource: root.filePath
        Drag.imageSourceSize: Qt.size(128, 128)
        Drag.active: exportDragHandler.active

        Drag.onMimeDataChanged: {
            console.log("Drag mime data changed:", Drag.mimeData["text/uri-list"]);
        }

        Drag.onTargetChanged: {
            console.log("Drag target changed to", Drag.target);
        }

        Drag.onDragFinished: dropAction => {
            // Close this viewer after successful drag
            root.closeRequested(root.fileIndex);
        }

        DragHandler {
            id: exportDragHandler
            enabled: rootHoverHandler.hovered
        }

        // Hover effect
        HoverHandler {
            id: dragHoverHandler
            cursorShape: Qt.ClosedHandCursor
        }

        opacity: rootHoverHandler.hovered ? (dragHoverHandler.hovered ? 1 : 0.8) : 0

        Behavior on opacity {
            NumberAnimation {
                duration: 150
            }
        }
    }
}
