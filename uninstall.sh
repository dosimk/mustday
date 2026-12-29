#!/bin/sh
# Stops the app and removes everything that install.sh added.
# The schedule stays in ~/Library/Application Support/MustDay.
set -e

ID=io.github.dosimk.mustday
APP="$HOME/Applications/MustDay.app"

launchctl bootout "gui/$(id -u)/$ID" 2>/dev/null || true
# A copy opened by hand is not managed by launchd.
pkill -f "$APP/Contents/MacOS/MustDay" || true
# Starting again too early fails while the old copy is still closing.
while pgrep -f "$APP/Contents/MacOS/MustDay" >/dev/null; do sleep 0.2; done

rm -f "$HOME/Library/LaunchAgents/$ID.plist"
rm -rf "$APP"
echo "MustDay is removed."
