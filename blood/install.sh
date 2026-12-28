#!/bin/sh
# Install a built cam binary as convert-anything-md (and the short alias cam).
# Usage: sh blood/install.sh [path-to-cam-binary]
set -eu

SRC="${1:-blood/cam/cam}"
if [ ! -x "$SRC" ]; then
    echo "error: $SRC is not an executable; build it first: (cd blood/cam && blood build --release -o cam)" >&2
    exit 1
fi

BIN="${HOME}/.local/bin"
mkdir -p "$BIN"
install -m 0755 "$SRC" "$BIN/convert-anything-md"
ln -sf "$BIN/convert-anything-md" "$BIN/cam"
"$BIN/convert-anything-md" --version
echo "Installed to $BIN/convert-anything-md (alias: cam)."
echo "Check optional helpers with: cam deps"
