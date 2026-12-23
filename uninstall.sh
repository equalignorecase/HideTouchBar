#!/bin/bash
# Stops hidetouchbar, lights the Touch Bar again, and removes the app and its login item.
set -euo pipefail

LABEL=com.local.hidetouchbar
APP="/Applications/hidetouchbar.app"
BINARY="$APP/Contents/MacOS/hidetouchbar"
OLD_APP="$HOME/Applications/hidetouchbar.app"
OLD_AGENT="$HOME/Library/LaunchAgents/$LABEL.plist"
DOMAIN="gui/$(id -u)"

# Older versions ran through a LaunchAgent.
if launchctl print "$DOMAIN/$LABEL" >/dev/null 2>&1; then
    launchctl bootout "$DOMAIN/$LABEL"
fi

pkill -x -U "$(id -u)" hidetouchbar || true

if [ -x "$BINARY" ]; then
    "$BINARY" login off || true
    "$BINARY" on || true
    echo "The Touch Bar is on again."
fi

rm -f "$OLD_AGENT"
rm -rf "$APP" "$OLD_APP"

echo "hidetouchbar is removed."
