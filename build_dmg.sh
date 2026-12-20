#!/bin/bash
# Build a distributable DMG containing the app, an Applications shortcut,
# README and LICENSE. Output: dist/MacPowerMode-<version>.dmg
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="Mac 电源模式.app"
VOLNAME="Mac 电源模式"

# Build the app into a temporary staging folder so the DMG always matches
# the current sources.
WORK="$(mktemp -d "${TMPDIR:-/tmp}/macpowermode-dmg.XXXXXX")"
cleanup() {
  if [ -d "$WORK/rw-mnt" ]; then hdiutil detach "$WORK/rw-mnt" >/dev/null 2>&1 || true; fi
  if [ -d "$WORK/verify-mnt" ]; then hdiutil detach "$WORK/verify-mnt" >/dev/null 2>&1 || true; fi
  rm -rf "$WORK"
}
trap cleanup EXIT

STAGE="$WORK/stage"
mkdir -p "$STAGE"
"$DIR/build.sh" "$STAGE/$APP_NAME" >/dev/null

VERSION="$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$STAGE/$APP_NAME/Contents/Info.plist")"
DMG="$DIR/dist/MacPowerMode-${VERSION}.dmg"

cat >"$STAGE/README.md" <<'EOF'
# Mac 电源模式 / Mac Power Mode

Drag **Mac 电源模式.app** to **Applications**, then open it.
将「Mac 电源模式.app」拖到「应用程序」文件夹，然后打开它。

The full multilingual manual is in the project repository's README.md.
完整多语言说明见项目仓库的 README.md。
EOF
cp "$DIR/LICENSE" "$STAGE/LICENSE"
chmod 644 "$STAGE/README.md" "$STAGE/LICENSE"
ln -s /Applications "$STAGE/Applications"

# --- create a writable image so we can set a custom volume icon ---
RW="$WORK/MacPowerMode-rw.dmg"
hdiutil create -quiet -srcfolder "$STAGE" -volname "$VOLNAME" -fs HFS+ -format UDRW -ov "$RW"
mkdir -p "$WORK/rw-mnt"
hdiutil attach -quiet -nobrowse -readwrite -mountpoint "$WORK/rw-mnt" "$RW"
if [ -f "$DIR/icon.icns" ]; then
  cp "$DIR/icon.icns" "$WORK/rw-mnt/.VolumeIcon.icns"
  SetFile -a C "$WORK/rw-mnt" 2>/dev/null || true
fi
hdiutil detach -quiet "$WORK/rw-mnt"

# --- compress to final read-only UDZO image ---
mkdir -p "$DIR/dist"
rm -f "$DMG"
hdiutil convert -quiet "$RW" -format UDZO -o "$DMG"

# --- verify contents (mounted read-only) ---
mkdir -p "$WORK/verify-mnt"
hdiutil attach -quiet -nobrowse -readonly -mountpoint "$WORK/verify-mnt" "$DMG"
for p in "$APP_NAME" "Applications" "README.md" "LICENSE"; do
  if [ ! -e "$WORK/verify-mnt/$p" ]; then
    echo "Verification failed: missing $p in DMG" >&2
    exit 1
  fi
done
hdiutil detach -quiet "$WORK/verify-mnt"

# --- checksum ---
( cd "$DIR/dist" && shasum -a 256 "$(basename "$DMG")" > "$(basename "$DMG").sha256" )

echo "Built: $DMG"
echo "SHA-256: $(cut -d' ' -f1 "$DMG.sha256")"
