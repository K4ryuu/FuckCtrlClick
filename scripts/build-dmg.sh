#!/usr/bin/env bash
# Builds dist/FuckCtrlClick-<version>.dmg, a drag-to-install disk image. A Finder window opens for a moment.
#
# Release every version with the same certificate, that is what keeps the permission
# after an update. An Apple Development one shows your Apple ID e-mail address in the
# signature, SIGN_ID=- signs ad hoc without it.
set -euo pipefail
cd "$(dirname "$0")/.."

name=FuckCtrlClick
dmg=dist/$name-$(plutil -extract CFBundleShortVersionString raw Resources/Info.plist).dmg
work=$(mktemp -d)
app=$work/stage/$name.app
trap 'rm -rf "$work"' EXIT

./scripts/build-app.sh
mkdir -p "$work/stage/.background"
ditto dist/$name.app "$app"
ln -s /Applications "$work/stage/Applications"
cp Resources/dmg-background.png "$work/stage/.background/background.png"

# an older copy that is still mounted would take the volume name
if [ -d "/Volumes/$name" ]; then hdiutil detach "/Volumes/$name" -force > /dev/null; fi
hdiutil create -srcfolder "$work/stage" -volname $name -fs HFS+ -format UDRW -size 30m "$work/rw.dmg" > /dev/null
mount=$(hdiutil attach "$work/rw.dmg" -readwrite -noverify -noautoopen | grep -o '/Volumes/.*$' | tail -1)
cp Resources/AppIcon.icns "$mount/.VolumeIcon.icns"
SetFile -a C "$mount"

layout_window() {
    osascript <<SCRIPT
tell application "Finder" to tell disk "$(basename "$mount")"
    open
    set current view of container window to icon view
    set toolbar visible of container window to false
    set statusbar visible of container window to false
    set the bounds of container window to {200, 150, 840, 550}
    set viewOptions to the icon view options of container window
    set arrangement of viewOptions to not arranged
    set icon size of viewOptions to 128
    set background picture of viewOptions to file ".background:background.png"
    set position of item "$name.app" of container window to {165, 195}
    set position of item "Applications" of container window to {475, 195}
    close
end tell
SCRIPT
}
# Finder needs a moment to notice a new disk
for _ in 1 2 3; do sleep 2; layout_window && break; done
sync
hdiutil detach "$mount" > /dev/null

rm -f "$dmg"
hdiutil convert "$work/rw.dmg" -format UDZO -imagekey zlib-level=9 -o "$dmg" > /dev/null
echo "Built $dmg"
