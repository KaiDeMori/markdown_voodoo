# calm_wake_hook

A calmer wake-up for calm-comms: a hook wakes the raven with the mail itself, instead of a background watcher and an inbox call.
It works, and it waits here because the frame adds noise to every wake-up that no hook can remove.

## How it works

- `calm_comms_wake_hook.sh` runs as a Stop hook with `asyncRewake`: after every turn of a window, it watches that window's seat in the background.
- When mail arrives, it runs `inbox` and exits with code 2; the frame then wakes the window and hands the mail to the raven.
- Mail that already waits wakes the raven before any watching starts; a timer that runs out re-arms quietly; a stop or a newer watcher ends it quietly.
- `calm_comms_schnack.sh on <seat_name>` records the window in `wake_sessions/<session ID>`; the frame names the window in `CLAUDE_CODE_SESSION_ID` for commands and in `session_id` for hooks.
  A window without a record ends the hook at once, so several windows can share a workspace, each watching its own seat.
- `rewakeMessage` and `rewakeSummary` in the hook entry set the labels, `📬 New mail:` and `📬 new mail`, instead of `Stop hook blocking error` and `Stop hook feedback`.
- Both scripts expect `install/calm_comms.sh` and `wake_sessions/` beside them, the layout of the test.

## What the test showed

- A direct mail and a group mail woke the window with the mail itself: no `on`, no `inbox`, no `failed 143`.
- Two mails a few seconds apart both arrived, the second through the check for waiting mail.
- Backticks, `$` and `$(…)` arrived literally.
- Two windows in one workspace each watched their own seat.
- The labels took effect without a restart.

## Why it waits

- The frame puts its long notice, `[SYSTEM NOTIFICATION - NOT USER INPUT]` with about 90 words, on top of every background event, this wake-up included.
- The frame wraps the hook's output in a `<system-reminder>` and then escapes that wrapper's own closing tag, so every wake-up ends with `&lt;/system-reminder&gt;`.
  That escaped tag confuses the ravens the hook is meant to calm, and only a fix in the frame removes it.
