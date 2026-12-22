#!/bin/bash
# Builds hidetouchbar, installs it to ~/Applications, and starts it now and at login.
set -euo pipefail

cd "$(dirname "$0")"

LABEL=com.local.hidetouchbar
APP="$HOME/Applications/hidetouchbar.app"
BINARY="$APP/Contents/MacOS/hidetouchbar"
AGENT="$HOME/Library/LaunchAgents/$LABEL.plist"
DOMAIN="gui/$(id -u)"

if ! command -v swiftc >/dev/null; then
    echo "swiftc not found: install Xcode's command-line tools with 'xcode-select --install'" >&2
    exit 1
fi

# Stop a running copy before replacing its binary.
if launchctl print "$DOMAIN/$LABEL" >/dev/null 2>&1; then
    launchctl bootout "$DOMAIN/$LABEL"
    for _ in $(seq 50); do
        launchctl print "$DOMAIN/$LABEL" >/dev/null 2>&1 || break
        sleep 0.2
    done
fi

mkdir -p "$APP/Contents/MacOS" "$HOME/Library/LaunchAgents"
cp Info.plist "$APP/Contents/Info.plist"
swiftc -O Sources/*.swift -o "$BINARY"
codesign --force --sign - "$APP"

cat > "$AGENT" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>$LABEL</string>
    <key>ProgramArguments</key>
    <array>
        <string>$BINARY</string>
        <string>--background</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>LimitLoadToSessionType</key>
    <string>Aqua</string>
    <key>ProcessType</key>
    <string>Interactive</string>
</dict>
</plist>
EOF

launchctl bootstrap "$DOMAIN" "$AGENT"

sleep 2
if ! launchctl print "$DOMAIN/$LABEL" | grep -q 'state = running'; then
    echo "hidetouchbar did not stay running. Run '$BINARY off' to see the error." >&2
    exit 1
fi

echo "hidetouchbar is running! Open settings from the menu bar icon or run: open -a \"$APP\""
