# MustDay

A day plan that stays in front of you. MustDay shows one thing on top of all windows on your Mac: what to do now and how much time is left.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/mini-dark.png">
  <img src="docs/mini-light.png" width="300" alt="Small panel: the current block, 53 minutes left and four buttons">
</picture>

Point at it to see the buttons. The arrow opens the whole day.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/day-dark.png">
  <img src="docs/day-light.png" width="312" alt="Big panel: the timer of the current block and the list of the day">
</picture>

- **Blocks, not a calendar.** You start each block yourself. Got up late? The day just moves.
- **Must-do blocks.** The ones with a star remind you every 5 minutes until you start. You can postpone them to the end of the day but not skip them.
- **Breaks start by themselves.** Work waits for your click.
- **A plan for a period.** For example, 21 days before an exam with a new topic for every block and every day.
- **Out of the way.** The panel never takes the focus from other apps. You choose its place, transparency and height.

## Install

You need macOS 14 or later and the Command Line Tools (`xcode-select --install`). Xcode is not needed.

```sh
git clone https://github.com/dosimk/mustday.git
cd mustday
./install.sh
```

The script builds the app, puts it into `~/Applications` and starts it now and at every login. After that you can delete the cloned folder.

To update, run `git pull` and `./install.sh` again. `./uninstall.sh` removes the app and keeps your schedule.

The interface is in English and Russian and follows the system language.

## Set up your day

MustDay starts with a sample day. Click the sliders button in the big panel to change it. Changes work at once.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/editor-day-dark.png">
  <img src="docs/editor-day-light.png" width="700" alt="Editor: the blocks of the day, one is open with its settings">
</picture>

On the "Plan" tab you give topics to the days. You can type them or paste a table from Numbers, Excel or Markdown.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/editor-plan-dark.png">
  <img src="docs/editor-plan-light.png" width="700" alt="Editor: the days of the plan, one is open with its topics">
</picture>

The whole setup is one file, `~/Library/Application Support/MustDay/schedule.json`. You or your AI agent can edit it, and the app picks up the change in a second. The format is in [docs/SCHEDULE.md](docs/SCHEDULE.md).

## How it works

```mermaid
flowchart LR
    File[schedule.json] <--> Model[DayModel: state]
    Editor --> Model
    Model --> Core[Core: day plan, timer, reminders]
    Model --> Panel
    Model --> Menu[Menu bar]
    Model --> Alerts[Notifications]
```

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Limits

- There is no ready-made download: the app is not signed with an Apple certificate, so macOS would block it.
- There is no history: only the number of complete days in a row.
- There is no sync between computers and no link to a calendar.

## License

[MIT](LICENSE)
