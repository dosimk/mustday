# Instructions for AI agents

MustDay is a macOS app in Swift that shows the current block of the day above other windows. Read [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) before changing the structure.

To change the user's schedule, edit `~/Library/Application Support/MustDay/schedule.json`. The format is in [docs/SCHEDULE.md](docs/SCHEDULE.md). Do not touch the code for that.

## Commands

- `./check.sh`: formatting and unit tests. Run it after every change.
- `./build.sh`: builds `.build/MustDay.app`.
- `.build/MustDay.app/Contents/MacOS/MustDay --data <folder>`: runs the app with other data. Never test with the real schedule.
- `.build/MustDay.app/Contents/MacOS/MustDay --snapshot docs -AppleLanguages '(en)'`: redraws the README pictures. Run it after changes in the panel or the editor and look at the result.
- `xcrun swift-format format -i -r Sources Tests`: fixes the formatting.

## Rules

- `Sources/Core` imports only Foundation and never uses `Sources/App`.
- `Sources/Core` never asks for the current time, it is always passed in.
- Only `Sources/App/Storage.swift` reads and writes files. State lives only in `DayModel`.
- `DayModel.tick` runs every second: nothing slow in it, no redraw without a visible change.
- A new field in `schedule.json` needs a line in `docs/SCHEDULE.md`.
- Every new interface text needs a line in `Resources/ru.lproj/Localizable.strings`.
- Prefer the simplest code that works. Add an abstraction when there is a second use for it, not before.
- Comments explain why, not what.
- When a decision from `docs/adr` changes, add a new record.
