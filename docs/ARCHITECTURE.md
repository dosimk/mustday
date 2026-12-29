# Architecture

```
Sources/Core/            pure code, covered by tests
  Schedule.swift         everything the user sets up: day types, blocks, plan, reminders
  DayPlan.swift          schedule + date = blocks and topics of that day
  DayTimer.swift         goes through the blocks: start, pause, done, breaks
  Countdown.swift        time that can be paused and extended
  ReminderClock.swift    when to remind about a block that is not started
  TopicTable.swift       topics from a copied Markdown table or spreadsheet
  CalendarDay.swift      a date without a time, days in a row
  Format.swift           time as text
Sources/App/             everything that touches macOS
  main.swift             start, command line options
  AppDelegate.swift      connects the parts, calls the model every second
  DayModel.swift         the only place with state
  Storage.swift          the only file that reads and writes files
  Alerts.swift           sounds and notifications
  MenuBarItem.swift      the menu bar item
  Panel/                 the window on top of other apps
  Editor/                the window for setting up the schedule
  Palette.swift          colors
  SampleSchedule.swift   the first schedule of a new user
  Snapshot.swift         draws the README pictures with sample data
Tests/                   tests of the core
```

`App` depends on `Core`, never the other way round. `check.sh` compiles the core without the app, so a wrong dependency does not build.

## How data moves

```mermaid
flowchart LR
    Files[schedule.json] <--> Storage
    Storage <--> Model[DayModel]
    Editor -- new schedule --> Model
    Panel -- start, pause, done --> Model
    Clock[AppDelegate, every second] -- tick --> Model
    Model -- uses --> Core[Core: DayPlan, DayTimer, ReminderClock]
    Model -- redraw --> Panel
    Model -- signals --> Alerts
```

- Views only read `DayModel` and call its actions.
- `DayTimer` never looks at the clock. The time is always passed in, so a whole day can be tested in a millisecond.
- `DayModel` turns events of the timer into signals: a break has started, a block is ready, the day is over. `Alerts` plays and shows them.

## One second

1. `AppDelegate` calls `DayModel.tick`.
2. If `schedule.json` has changed on the disk, it is read again.
3. After midnight a new day starts, but a running block is finished first.
4. `DayTimer.tick` closes the block when its time is over.
5. The panel is redrawn only if its text has changed.

## Files

All of them are in `~/Library/Application Support/MustDay`.

| File | What is in it |
| --- | --- |
| `schedule.json` | the whole setup, see [SCHEDULE.md](SCHEDULE.md) |
| `today.json` | marks and time of today's blocks |
| `complete-days.json` | days with all must-do blocks done |

## Decisions

- [1. Build with swiftc](adr/0001-build-with-swiftc.md)
- [2. One schedule file](adr/0002-one-schedule-file.md)
- [3. A panel that never takes the focus](adr/0003-panel-that-never-takes-the-focus.md)
- [4. Install from source](adr/0004-install-from-source.md)
