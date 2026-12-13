#!/usr/bin/env bash
# Tells the wake hook which seat a window watches: "on <seat_name>" records the window, "off" deletes the record and stops its watcher.
# The frame names the window in CLAUDE_CODE_SESSION_ID for commands, and in session_id for hooks, so both find the same record.
# Usage: calm_comms_schnack.sh on <seat_name>
#        calm_comms_schnack.sh off

test_location=$(dirname "${BASH_SOURCE[0]}")
sessions_location="$test_location/wake_sessions"
calm_comms="$test_location/install/calm_comms.sh"
session_id=${CLAUDE_CODE_SESSION_ID:-}
if [[ -z $session_id ]]; then echo 'The frame named no session, so nothing changed.'; exit 1; fi
record="$sessions_location/$session_id"

case ${1:-} in
  on)
    seat_name=${2:-}
    if [[ -z $seat_name ]] || ! bash "$calm_comms" inbox "$seat_name" 0 > /dev/null; then
      echo "Quoth the raven: README in $seat_name? Nevermore."
      exit 1
    fi
    mkdir -p "$sessions_location"
    printf '%s\n' "$seat_name" > "$record"
    echo "schnackon: this window watches $seat_name after every turn."
    ;;
  off)
    if [[ ! -f $record ]]; then echo 'This window watches no seat.'; exit 0; fi
    seat_name=$(tr -d '[:space:]' < "$record")
    rm "$record"
    bash "$calm_comms" off "$seat_name" > /dev/null 2>&1
    echo "schnackout: this window stops watching $seat_name."
    ;;
  *)
    echo 'calm_comms_schnack.sh on <seat_name>, or calm_comms_schnack.sh off?'
    exit 1
    ;;
esac
