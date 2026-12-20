#!/bin/bash
# Build "Mac 电源模式.app" (AppleScript applet) with the shell script embedded.
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
APP="${1:-$HOME/Applications/Mac 电源模式.app}"
PL="$APP/Contents/Info.plist"
PB=/usr/libexec/PlistBuddy

rm -rf "$APP"
mkdir -p "$(dirname "$APP")"

osacompile -o "$APP" "$DIR/Mac 电源模式.applescript"

mkdir -p "$APP/Contents/Resources"
cp "$DIR/mac-power-mode.sh" "$APP/Contents/Resources/mac-power-mode.sh"
chmod 755 "$APP/Contents/Resources/mac-power-mode.sh"
if [ -f "$DIR/icon.icns" ]; then
  cp "$DIR/icon.icns" "$APP/Contents/Resources/applet.icns"
fi

# Give the applet a stable identity/name
"$PB" -c "Delete :CFBundleIdentifier" "$PL" >/dev/null 2>&1 || true
"$PB" -c "Add :CFBundleIdentifier string local.deepseek.mac-power-mode" "$PL"
"$PB" -c "Delete :CFBundleDisplayName" "$PL" >/dev/null 2>&1 || true
"$PB" -c "Add :CFBundleDisplayName string Mac 电源模式" "$PL"
"$PB" -c "Delete :CFBundleShortVersionString" "$PL" >/dev/null 2>&1 || true
"$PB" -c "Add :CFBundleShortVersionString string 1.0.0" "$PL"
"$PB" -c "Delete :CFBundleVersion" "$PL" >/dev/null 2>&1 || true
"$PB" -c "Add :CFBundleVersion string 1" "$PL"

# Re-sign ad-hoc after modifying Info.plist (osacompile signs it already)
codesign --force --deep --sign - "$APP" >/dev/null 2>&1 || true

echo "Built: $APP"
