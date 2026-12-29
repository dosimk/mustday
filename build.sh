#!/bin/sh
# Builds .build/MustDay.app
set -e
cd "$(dirname "$0")"

APP=.build/MustDay.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
xcrun swiftc -O -swift-version 6 -warnings-as-errors -target "$(uname -m)-apple-macos14.0" \
  Sources/Core/*.swift $(find Sources/App -name "*.swift") -o "$APP/Contents/MacOS/MustDay"
cp Resources/Info.plist "$APP/Contents/"
cp -R Resources/ru.lproj "$APP/Contents/Resources/"
codesign --force --sign - "$APP"
