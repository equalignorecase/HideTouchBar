#!/bin/bash
# Stops hidetouchbar, lights the Touch Bar again, and removes app + launch agent.
set -euo pipefail

LABEL=com.local.hidetouchbar
APP="$HOME/Applications/hidetouchbar.app"
BINARY="$APP/Contents/MacOS/hidetouchbar"
AGENT="$HOME/Library/LaunchAgents/$LABEL.plist"
DOMAIN="gui/$(id -u)"

if launchctl print "$DOMAIN/$LABEL" >/dev/null 2>&1; then
    launchctl bootout "$DOMAIN/$LABEL"
fi

if [ -x "$BINARY" ]; then
    "$BINARY" on || true
    echo "The Touch Bar is on again."
fi

rm -f "$AGENT"
rm -rf "$APP"

echo "hidetouchbar is removed."
