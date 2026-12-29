#!/bin/bash
# Builds build/Mimolid.app (Apple silicon + Intel) and the release zips. Requires the Xcode Command Line Tools.
set -euo pipefail
cd "$(dirname "$0")"
rm -rf build
APP="build/Mimolid.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" build/AppIcon.iconset

for arch in arm64 x86_64; do
  xcrun swiftc -O -swift-version 5 -target "$arch-apple-macos13.0" Sources/main.swift -o "build/Mimolid-$arch"
done
lipo -create build/Mimolid-arm64 build/Mimolid-x86_64 -output "$APP/Contents/MacOS/Mimolid"

for size in 16 32 128 256 512; do
  sips -z $size $size Resources/icon.png --out "build/AppIcon.iconset/icon_${size}x${size}.png" >/dev/null
  double=$((size * 2))
  sips -z $double $double Resources/icon.png --out "build/AppIcon.iconset/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns build/AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns"

cp -R Resources/*.lproj "$APP/Contents/Resources/"
plutil -lint -s "$APP"/Contents/Resources/*.lproj/Localizable.strings Resources/Info.plist
cp Resources/Info.plist "$APP/Contents/Info.plist"
codesign --force --sign - "$APP"
codesign --verify --strict "$APP"
ditto -c -k --keepParent "$APP" build/Mimolid.zip

# Smaller download with only the Apple silicon code
ARM_APP="build/arm64/Mimolid.app"
mkdir -p build/arm64
ditto "$APP" "$ARM_APP"
cp build/Mimolid-arm64 "$ARM_APP/Contents/MacOS/Mimolid"
codesign --force --sign - "$ARM_APP"
codesign --verify --strict "$ARM_APP"
ditto -c -k --keepParent "$ARM_APP" build/Mimolid-arm64.zip
echo "Ready: $APP"
