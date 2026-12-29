#!/usr/bin/env bash
# Builds and signs dist/FuckCtrlClick.app.
# SIGN_ID picks the signing identity, "-" means ad hoc. Default: the first one in the keychain.
set -euo pipefail
cd "$(dirname "$0")/.."

app=dist/FuckCtrlClick.app
arch=(--arch arm64 --arch x86_64)
sign_id=${SIGN_ID:-$(security find-identity -v -p codesigning | awk '/"/ {print $2; exit}')}
sign_id=${sign_id:--}

swift build -c release "${arch[@]}"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp Resources/Info.plist "$app/Contents/"
cp Resources/AppIcon.icns "$app/Contents/Resources/"
cp "$(swift build -c release "${arch[@]}" --show-bin-path)/FuckCtrlClick" "$app/Contents/MacOS/"

sign() { codesign --force --options runtime --sign "$sign_id" "$@" "$app"; }
sign
team=$(codesign -dv "$app" 2>&1 | sed -n 's/^TeamIdentifier=//p')
if [ "$sign_id" = "-" ]; then
    echo "Signed ad hoc: macOS asks for the permission again after every build."
elif [ "$team" != "not set" ]; then
    id=$(plutil -extract CFBundleIdentifier raw Resources/Info.plist)
    # the permission is tied to this rule: same id + same team, so rebuilds and renewed certificates keep it
    sign --timestamp -r="designated => identifier \"$id\" and anchor apple generic and certificate leaf[subject.OU] = \"$team\""
fi
codesign --verify --strict "$app"
echo "Built $app"
