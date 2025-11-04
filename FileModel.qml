import QtQuick

QtObject {
    id: root

    // ListModel to track all open files
    property ListModel files: ListModel { }

    // Track the highest z-index for stacking order
    property int maxZ: 0

    // Stagger offset for new files (pixels)
    readonly property int staggerOffset: 30

    // Add a new file to the model
    function addFile(path) {
        console.log("Adding file:", path);
        files.append({
            filePath: path,
            modelX: files.count * staggerOffset,
            modelY: files.count * staggerOffset,
            modelZ: maxZ++
        });
        console.log("File added. Total files:", files.count);
        console.log("Current files:");
        for (var i = 0; i < files.count; i++) {
            console.log("File", i, ":", files.get(i).filePath);
        }
    }

    // Remove a file from the model by index
    function removeFile(index) {
        if (index >= 0 && index < files.count) {
            files.remove(index);
        }
    }

    // Bring a file to the front by setting its z-index to the highest value
    function bringToFront(index) {
        if (index >= 0 && index < files.count) {
            files.setProperty(index, "modelZ", maxZ++);
        }
    }

    // Get the total number of files
    readonly property int count: files.count
}
