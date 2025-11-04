pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import QtQuick

ShellRoot {
    FileModel {
        id: fileModel
    }

    PanelWindow {
        id: win

        // Window is visible when there are files loaded
        visible: fileModel.count > 0

        IpcHandler {
            target: "viewer"

            function load(path: string): void {
                fileModel.addFile(path);
            }
        }

        // Make panel fill entire screen
        anchors.left: true
        anchors.right: true
        anchors.top: true
        anchors.bottom: true

        // Transparent background
        color: "transparent"

        Variants {
            id: viewerRegions
            model: win.activeViewers
            delegate: Region {
                required property Item modelData
                Region {
                    x: modelData.x
                    y: modelData.y
                    width: modelData.width
                    height: modelData.height
                }
            }
        }

        // TODO: Implement proper nested Region mask
        // For now, no mask - entire window is interactive
        mask: Region { 
            regions: viewerRegions.instances
        }

        property list<ImageViewer> activeViewers : []

        // Create ImageViewer instances for each file
        Repeater {
            id: imageViewerRepeater
            model: fileModel.files

            delegate: ImageViewer {
                required property var modelData

                Component.onCompleted: {
                    win.activeViewers.push(this);
                }

                Component.onDestruction: {
                    // Remove from active viewers list
                    win.activeViewers = win.activeViewers.filter(v => v !== this);
                }

                x: modelData.modelX
                y: modelData.modelY
                z: modelData.modelZ

                filePath: modelData.filePath
                fileIndex: modelData.index

                onZChanged: {
                   console.log("Viewer", modelData.index, "z changed to:", z);
                }

                onRequestToTop: {
                    fileModel.bringToFront(modelData.index);
                }

                onCloseRequested: closeIndex => {
                    fileModel.removeFile(closeIndex);
                }
            }
        }
    }
}
