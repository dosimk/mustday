#!/bin/sh
# Builds the app, puts it into ~/Applications and starts it now and at every login.
set -e
cd "$(dirname "$0")"

ID=io.github.dosimk.mustday
APP="$HOME/Applications/MustDay.app"
AGENT="$HOME/Library/LaunchAgents/$ID.plist"

./build.sh
./uninstall.sh >/dev/null

mkdir -p "$HOME/Applications" "$HOME/Library/LaunchAgents"
cp -R .build/MustDay.app "$APP"
cat > "$AGENT" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>Label</key>
	<string>$ID</string>
	<key>ProgramArguments</key>
	<array>
		<string>$APP/Contents/MacOS/MustDay</string>
	</array>
	<key>RunAtLoad</key>
	<true/>
	<key>LimitLoadToSessionType</key>
	<string>Aqua</string>
	<key>ProcessType</key>
	<string>Interactive</string>
</dict>
</plist>
PLIST
launchctl bootstrap "gui/$(id -u)" "$AGENT"
echo "MustDay is running and will start at login."
