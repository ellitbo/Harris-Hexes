#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT_BIN="${GODOT_BIN:-/Applications/Godot.app/Contents/MacOS/Godot}"
BUILDS_DIR="$PROJECT_DIR/builds"
RELEASE_DIR="$PROJECT_DIR/release"

mkdir -p "$BUILDS_DIR" "$RELEASE_DIR"
rm -f "$BUILDS_DIR"/* "$RELEASE_DIR"/*

"$GODOT_BIN" --headless --path "$PROJECT_DIR" --export-release "macOS" "$BUILDS_DIR/SimplifiedHexes-macOS.zip"
"$GODOT_BIN" --headless --path "$PROJECT_DIR" --export-release "Windows" "$BUILDS_DIR/SimplifiedHexes-windows.exe"
"$GODOT_BIN" --headless --path "$PROJECT_DIR" --export-release "Linux" "$BUILDS_DIR/SimplifiedHexes-linux.x86_64"

cp "$BUILDS_DIR/SimplifiedHexes-macOS.zip" "$RELEASE_DIR/SimplifiedHexes-macOS.zip"

cd "$BUILDS_DIR"
zip -q "$RELEASE_DIR/SimplifiedHexes-windows.zip" "SimplifiedHexes-windows.exe"
zip -q "$RELEASE_DIR/SimplifiedHexes-linux.zip" "SimplifiedHexes-linux.x86_64"

echo "Release archives written to $RELEASE_DIR"
