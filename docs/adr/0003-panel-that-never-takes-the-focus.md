# 3. A panel that never takes the focus

## Context

The current block should always be visible, but a window on top of everything covers other apps and can steal the keyboard.

## Decision

The window is a borderless `NSPanel` that never becomes active. It is small by default. The arrow opens the whole day, and a click in another app makes it small again unless it is pinned.

## Consequences

- Buttons work while you type in another app.
- macOS shows tooltips and hover effects late or not at all in such a window. `Tip.swift` has its own small replacement.
- The small panel shows minutes, so it is redrawn once a minute. Seconds are drawn only in the big panel and at the end of a block.
