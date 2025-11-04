#!/usr/bin/env bash

# Where to save the screenshot
DEST=$(realpath "$HOME/Pictures/screenshot-$(date +%Y%m%d-%H%M%S).png")
# Path to QML file for the menu
QS_QML="$HOME/Projects/qsview/shell.qml"

# capture region
grim -g "$(slurp)" "$DEST" || exit 1

# open in qsview
qs -p "$QS_QML" ipc call viewer load "$DEST"
