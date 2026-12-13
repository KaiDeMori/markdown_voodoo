#!/usr/bin/env bash
# A Stop hook for a raven's window, run in the background: it watches the window's seat, and when mail arrives, it wakes the raven with the mail itself.
# Every window of a workspace runs the hook; it watches only for a window that ran schnackon, whose record in wake_sessions/ names its seat.
# Mail that already waits wakes the raven before any watching starts, since a watcher wakes only for mail that arrives after its start.
# When the timer runs out, it checks and watches again, so only mail wakes the raven; a stop or a takeover by a newer watcher ends it quietly.
# The frame wakes the window when an asyncRewake hook exits with code 2, and hands its output to the raven.
# Usage, as the hook's command: calm_comms_wake_hook.sh <calm_comms.sh> [anything after it is left aside]

calm_comms=$1
sessions_location="$(dirname "${BASH_SOURCE[0]}")/wake_sessions"
session_id=$(python -c "import json, sys; print(json.load(sys.stdin).get('session_id', ''))" 2>/dev/null)
record="$sessions_location/$session_id"
if [[ -z $session_id || ! -f $record ]]; then
  exit 0
fi
seat_name=$(tr -d '[:space:]' < "$record")
while true; do
  if [[ $(bash "$calm_comms" inbox "$seat_name" 0 2>&1) != "no mail" ]]; then
    bash "$calm_comms" inbox "$seat_name" >&2
    exit 2
  fi
  wake_line=$(bash "$calm_comms" on "$seat_name" 2>&1)
  case $wake_line in
    *" mail: "*)
      bash "$calm_comms" inbox "$seat_name" >&2
      exit 2
      ;;
    *" timer")
      continue
      ;;
    *)
      exit 0
      ;;
  esac
done
