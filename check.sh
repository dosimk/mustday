#!/bin/sh
# Checks the formatting and runs the unit tests.
set -e
cd "$(dirname "$0")"

export DEVELOPER_DIR=/Library/Developer/CommandLineTools
FRAMEWORKS="$DEVELOPER_DIR/Library/Developer/Frameworks"
LIBRARIES="$DEVELOPER_DIR/Library/Developer/usr/lib"
PLUGINS="$DEVELOPER_DIR/usr/lib/swift/host/plugins/testing"

xcrun swift-format lint --strict --recursive Sources Tests

mkdir -p .build
# Only the core is compiled here, so it cannot start to depend on the app.
xcrun swiftc -swift-version 6 -warnings-as-errors -target "$(uname -m)-apple-macos14.0" \
  -F "$FRAMEWORKS" -plugin-path "$PLUGINS" \
  -Xlinker -rpath -Xlinker "$FRAMEWORKS" -Xlinker -rpath -Xlinker "$LIBRARIES" \
  Sources/Core/*.swift Tests/*.swift -o .build/tests
.build/tests
