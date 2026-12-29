# 2. One schedule file

## Context

In the first version the schedule was a JSON file written by hand, the topics came from a Markdown table and the reminders were in a third place. It was hard to set up without help.

## Decision

Everything the user sets up is in one readable file, `schedule.json`. The editor in the app changes this file. The app checks once a second whether the file has changed and applies the new version.

Marks of today and the list of complete days are in two other files, because the app writes them all the time and the user never edits them.

## Consequences

- The schedule can be changed in the app, in a text editor or by an AI agent. The format is described in [SCHEDULE.md](../SCHEDULE.md).
- A mistake in the file does not break the day: the app shows the error and keeps the last correct schedule.
- Blocks are matched by `id`, so a new title or length keeps today's marks and time.
- The place of the window and the pin stay in the macOS settings of the app. They belong to one screen, not to the schedule.
