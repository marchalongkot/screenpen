#!/bin/bash
# Builds "ScreenPen by March.app" into ./build next to this script.
# Install: drag build/ScreenPen by March.app into your Applications folder.
set -e
SRC="$(cd "$(dirname "$0")" && pwd)"
APP="$SRC/build/ScreenPen by March.app"
mkdir -p "$APP/Contents/MacOS"
swiftc -swift-version 5 -O "$SRC/main.swift" -o "$APP/Contents/MacOS/ScreenPen" -framework Cocoa -framework Carbon
cp "$SRC/Info.plist" "$APP/Contents/Info.plist"
codesign --force --deep -s - "$APP"
echo "built $APP"
