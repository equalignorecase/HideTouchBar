#!/bin/bash
# Builds hidetouchbar, installs it to /Applications, and starts it now and at login.
set -euo pipefail

cd "$(dirname "$0")"

LABEL=com.local.hidetouchbar
APP="/Applications/hidetouchbar.app"
BINARY="$APP/Contents/MacOS/hidetouchbar"
OLD_APP="$HOME/Applications/hidetouchbar.app"
OLD_AGENT="$HOME/Library/LaunchAgents/$LABEL.plist"
DOMAIN="gui/$(id -u)"

if ! command -v swiftc >/dev/null; then
    echo "swiftc not found: install Xcode's command-line tools with 'xcode-select --install'" >&2
    exit 1
fi

if [ ! -w /Applications ]; then
    echo "Cannot write to /Applications: run this from an administrator account." >&2
    exit 1
fi

# Build in a temporary folder so a failed build leaves the installed app alone.
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
NEW="$STAGE/hidetouchbar.app"
mkdir -p "$NEW/Contents/MacOS" "$NEW/Contents/Resources"
cp Info.plist "$NEW/Contents/Info.plist"
cp Resources/AppIcon.icns "$NEW/Contents/Resources/AppIcon.icns"
swiftc -O Sources/*.swift -o "$NEW/Contents/MacOS/hidetouchbar"
codesign --force --sign - "$NEW"

# Older versions ran from ~/Applications through a LaunchAgent.
if launchctl print "$DOMAIN/$LABEL" >/dev/null 2>&1; then
    launchctl bootout "$DOMAIN/$LABEL"
fi
rm -f "$OLD_AGENT"

# Stop a running copy before replacing it.
pkill -x -U "$(id -u)" hidetouchbar || true
for _ in $(seq 50); do
    pgrep -x -U "$(id -u)" hidetouchbar >/dev/null || break
    sleep 0.2
done

rm -rf "$APP" "$OLD_APP"
ditto "$NEW" "$APP"

if ! "$BINARY" login on; then
    echo "Could not turn on opening at login. Turn it on in the app's settings window." >&2
fi

open "$APP" --args --background

sleep 2
if ! pgrep -x -U "$(id -u)" hidetouchbar >/dev/null; then
    echo "hidetouchbar did not stay running. Run '$BINARY off' to see the error." >&2
    exit 1
fi

echo "hidetouchbar is running! Open settings from the menu bar icon or run: open \"$APP\""
