#!/bin/bash
# Builds a universal (Apple Silicon + Intel) app and packs it into a DMG.
# Usage: Scripts/make_dmg.sh [output folder]   (default: dist)
set -euo pipefail

cd "$(dirname "$0")/.."

OUT="${1:-dist}"
VERSION="$(plutil -extract CFBundleShortVersionString raw Info.plist)"
DMG="$OUT/hidetouchbar-$VERSION.dmg"

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
ROOT="$STAGE/root"
APP="$ROOT/hidetouchbar.app"
mkdir -p "$OUT" "$APP/Contents/MacOS" "$APP/Contents/Resources"

swiftc -O -target arm64-apple-macosx13.0 Sources/*.swift -o "$STAGE/arm64" &
ARM=$!
swiftc -O -target x86_64-apple-macosx13.0 Sources/*.swift -o "$STAGE/x86_64" &
INTEL=$!
wait "$ARM"
wait "$INTEL"

lipo -create "$STAGE/arm64" "$STAGE/x86_64" -output "$APP/Contents/MacOS/hidetouchbar"
cp Info.plist "$APP/Contents/Info.plist"
cp Resources/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
codesign --force --sign - "$APP"
ln -s /Applications "$ROOT/Applications"

hdiutil create -quiet -ov -volname hidetouchbar -srcfolder "$ROOT" -format UDZO "$DMG"
echo "$DMG"
