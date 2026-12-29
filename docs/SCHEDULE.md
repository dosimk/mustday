# The schedule file

`~/Library/Application Support/MustDay/schedule.json` holds everything you set up. The editor in the app writes it, but you can also change it by hand. The app applies the new version in a second.

If there is a mistake in the file, the big panel shows it and the app keeps the last correct schedule.

```json
{
  "wakeUp": 420,
  "dayTypes": [
    {
      "id": "usual",
      "name": "Usual day",
      "blocks": [
        {
          "id": "walk",
          "title": "Walk",
          "kind": "life",
          "minutes": 30,
          "breakAfter": 0,
          "isMust": true,
          "note": "",
          "hasTopic": false
        },
        {
          "id": "project",
          "title": "Main task",
          "kind": "work",
          "minutes": 90,
          "breakAfter": 15,
          "isMust": true,
          "note": "No mail and no chats",
          "hasTopic": true
        }
      ]
    }
  ],
  "plan": {
    "start": "2026-03-02",
    "length": 21,
    "days": [
      { "topics": { "project": "Outline" } },
      { "topics": { "project": "First draft" } }
    ]
  },
  "reminders": { "fromHour": 8, "toHour": 22, "bedtime": 1380, "awayMinutes": 30 },
  "window": { "transparencyPercent": 20, "visibleBlocks": 7 }
}
```

All fields are required unless the list below says otherwise. Times of day are minutes from midnight: 420 is 7:00.

| Field | Meaning |
| --- | --- |
| `wakeUp` | the start of the first block; the other start times are counted from it |
| `dayTypes` | the first one is the usual day |
| `kind` | `work`, `life` (a walk, sport) or `rest` (lunch, starts by itself) |
| `breakAfter` | minutes of a break that starts by itself after the block |
| `isMust` | has to be done today: reminders repeat, "skip" only moves it to the end of the day |
| `note` | the text under the title |
| `hasTopic` | the note comes from the plan |
| `plan` | optional |
| `plan.days` | the first item is the first day of the plan; missing days have no topics |
| `plan.days[].topics` | block `id` → topic |
| `plan.days[].dayTypeID` | optional, the `id` of another day type for this day |
| `reminders.fromHour`, `toHour` | reminders about must-do blocks come between these hours |
| `reminders.bedtime` | optional |
| `reminders.awayMinutes` | how long the cup button gives you |
| `window.transparencyPercent` | from 0 to 80 |
| `window.visibleBlocks` | from 3 to 20, the height of the big panel |

Keep the `id` when you change a block: today's marks and the topics are tied to it. The same block in two day types has the same `id`.
