#!/usr/bin/env bash

# temporary path
DEST=$(realpath "$HOME/Pictures/screenshot-$(date +%Y%m%d-%H%M%S).png")

# capture region
grim -g "$(slurp)" "$DEST" || exit 1

# menu
qs -p "$HOME/Projects/qsscr/shell.qml" ipc call viewer load "$DEST"