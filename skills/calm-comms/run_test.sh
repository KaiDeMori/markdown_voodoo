#!/usr/bin/env bash
ng_location='c:/Users/devboese/markdown_voodoo/skills/calm-comms'
test_location='c:/Users/devboese/markdown_voodoo/scratchpad/calm_comms_NG_test'
install_location="$test_location/install"
refusal_location="$test_location/refusal_install"
haven="$test_location/test_haven"
hall_mail="$haven/Hall/agora/hall_mail"
group_chat="$haven/Hall/agora/group_chat"
rm -rf "$haven" "$install_location" "$refusal_location" "$test_location"/*.txt
for seat in huginn muninn corvus; do mkdir -p "$hall_mail/$seat"; echo "# $seat" > "$hall_mail/$seat/README.md"; done
mkdir -p "$group_chat/ravens/members"
: > "$group_chat/ravens/members/huginn"
: > "$group_chat/ravens/members/muninn"
write_settings() {
  cat <<EOF
{
  "hall_mail_location": "$1/Hall/agora/hall_mail",
  "group_chat_location": "$1/Hall/agora/group_chat",
  "archive_location": "$1/archive",
  "read_mail_kept_days": 7,
  "poll_interval_seconds": 10,
  "long_watcher_minutes": 55,
  "short_watcher_minutes": 4,
  "awake_grace_minutes": 5,
  "inbox_mail_limit": 3,
  "inbox_size_limit_kilobytes": 10,
  "write_throttle_seconds": 2
}
EOF
}
install_calm_comms() {
  mkdir -p "$1"
  cp "$ng_location/calm_comms.exe" "$ng_location/calm_comms.sh" "$1/"
}
install_calm_comms "$install_location"
write_settings "$haven" > "$install_location/calm_comms_settings.json"
exe="$install_location/calm_comms.exe"
calm_comms() { bash "$install_location/calm_comms.sh" "$@"; }

run() {
  echo "\$ calm_comms $*"
  calm_comms "$@" 2>&1 | sed 's/^/  /'
  echo "  exit ${PIPESTATUS[0]}"
}
seconds_between() { awk -v start="$1" -v end="$2" 'BEGIN { printf "%.3f", end - start }'; }

echo '--- 1 send'
run send muninn huginn 'Hello, huginn!'
sed 's/^/    | /' "$hall_mail/huginn"/*_from_muninn.md

echo '--- 2 inbox'
run inbox huginn
ls "$hall_mail/huginn/already_read" | sed 's/^/    already_read: /'

echo '--- 3 join'
run join corvus ravens

echo '--- 4 group'
run group huginn ravens 'Hello, ravens!'
find "$haven" -name '*_from_huginn.md' | sed "s|^$haven/|    |"

echo '--- 5 leave'
run leave corvus ravens

echo '--- 6 overview'
run overview
echo "  the bytes of the first line: $(calm_comms overview | head -n 1 | od -An -tx1 | tr -s ' \n' ' ')"

echo '--- 7 wake'
calm_comms send corvus huginn 'An older mail, unread.' > /dev/null
( sleep 3; echo "$EPOCHREALTIME" > "$test_location/send_time.txt"; calm_comms send muninn huginn 'Wake up, huginn!' > "$test_location/send_7.txt" 2>&1 ) &
sender_pid=$!
line_time=''
while IFS= read -r line; do
  if [[ $line == *' mail: '* ]]; then line_time=$EPOCHREALTIME; fi
  echo "  watcher: $line"
done < <(calm_comms on huginn short; echo "exit $?")
exit_time=$EPOCHREALTIME
wait "$sender_pid"
send_time=$(< "$test_location/send_time.txt")
echo "  the send to the watched seat said: $(< "$test_location/send_7.txt")"
echo "  from the send to the mail line: $(seconds_between "$send_time" "$line_time") s"
echo "  from the mail line to the exit: $(seconds_between "$line_time" "$exit_time") s"
run overview

echo '--- 8 off'
calm_comms inbox corvus > /dev/null
( calm_comms on corvus short > "$test_location/watch_8.txt" 2>&1; echo "$? $EPOCHREALTIME" > "$test_location/exit_8.txt" ) &
watcher_pid=$!
sleep 2
run overview
off_start=$EPOCHREALTIME
run off corvus
wait "$watcher_pid"
read -r watcher_exit watcher_exit_time < "$test_location/exit_8.txt"
echo "  watcher: exit $watcher_exit, $(seconds_between "$off_start" "$watcher_exit_time") s after off began, said: $(< "$test_location/watch_8.txt")"
run overview

echo '--- 9 takeover'
( calm_comms on muninn short > "$test_location/watch_9a.txt" 2>&1; echo "$? $EPOCHREALTIME" > "$test_location/exit_9a.txt" ) &
first_pid=$!
sleep 2
takeover_start=$EPOCHREALTIME
calm_comms on muninn short > "$test_location/watch_9b.txt" 2>&1 &
second_pid=$!
wait "$first_pid"
read -r first_exit first_exit_time < "$test_location/exit_9a.txt"
echo "  first watcher: exit $first_exit, $(seconds_between "$takeover_start" "$first_exit_time") s after the second on began, said: $(< "$test_location/watch_9a.txt")"
sleep 1
run overview
run off muninn
wait "$second_pid"
echo "  second watcher: exit $?, said: $(tr '\n' ' ' < "$test_location/watch_9b.txt")"

echo '--- 10 no seat'
run send nobody huginn 'Hello?'

echo '--- 11 refusals'
run fly
run inbox huginn many
run group huginn nogroup 'Hello?'
run send huginn ravens 'Hello?'
run group corvus ravens 'May I?'
run on huginn sometimes

echo '--- 12 text beyond ASCII'
calm_comms inbox corvus > /dev/null
text=$'Grüße von Ⓦ, mit 📬 und ß.\n/ok: a second line, with a slash first.'
calm_comms send muninn corvus "$text" > /dev/null
received=$(tail -n +2 "$hall_mail/corvus"/*_from_muninn.md)
if [[ $received == "$text" ]]; then echo '  through calm_comms.sh, the text arrived exactly as sent'; else echo "  through calm_comms.sh, the text changed: $received"; fi
calm_comms inbox corvus | sed 's/^/  /'
sleep 1
"$exe" send muninn corvus '/ok' > /dev/null
echo "  straight into the exe, /ok arrived as: $(tail -n +2 "$hall_mail/corvus"/*_from_muninn.md)"

echo '--- 13 inbox beyond its limits'
calm_comms inbox corvus > /dev/null
calm_comms send huginn corvus 'Small one.' > /dev/null
calm_comms send muninn corvus 'Small two.' > /dev/null
calm_comms send huginn corvus 'Small three.' > /dev/null
calm_comms send muninn corvus 'Small four.' > /dev/null
{ printf '%s\n' '2026-10-27T02:00+01:00' 'From: huginn' 'To: corvus'; head -c 12000 /dev/zero | tr '\0' 'x'; echo; } > "$hall_mail/corvus/from_huginn_big.md"
for call in 1 2 3; do
  echo "  inbox, call $call:"
  calm_comms inbox corvus | grep -E '^--- |waiting|^no mail' | sed 's/^/    /'
done

echo '--- 14 overview groups'
run overview groups
run overview groups ravens
run overview groups nogroup
run overview ravens

echo '--- 15 archive'
calm_comms inbox huginn 100 > /dev/null
mkdir -p "$hall_mail/huginn/already_read"
echo 'Old and unread: stays at the top of huginn.' > "$hall_mail/huginn/2026-01-05_100000_from_muninn.md"
echo 'Old and read: moves into the archive.' > "$hall_mail/huginn/already_read/2026-01-04_100000_from_corvus.md"
echo 'Old and read, without a stamp: moves into the archive by its file time.' > "$hall_mail/huginn/already_read/a_note_without_a_stamp.md"
touch -d '2026-03-01 12:00' "$hall_mail/huginn/already_read/a_note_without_a_stamp.md"
echo 'Old and read by every member: moves into already_read, then into the archive.' > "$group_chat/ravens/2026-02-01_090000_from_huginn.md"
echo 'Old and unread at muninn: stays at the top of ravens until muninn reads it.' > "$group_chat/ravens/2026-02-02_090000_from_huginn.md"
cp "$group_chat/ravens/2026-02-02_090000_from_huginn.md" "$hall_mail/muninn/"
echo 'Read by every member, 2 days old: moves into already_read and stays there.' > "$group_chat/ravens/$(date -d '2 days ago' '+%Y-%m-%d_%H%M%S')_from_huginn.md"
show_files() {
  find "$haven/archive" "$hall_mail/huginn" "$group_chat/ravens" -type f -not -name README.md -not -name watching.md -not -path '*/members/*' 2>/dev/null | sort | while IFS= read -r file; do
    echo "    ${file#"$haven"/}: $(tail -n 1 "$file")"
  done
}
run inbox corvus 0
echo '  after one call, each file with its last line:'
show_files
echo '  after muninn has read its copies, and one more call:'
calm_comms inbox muninn 100 > /dev/null
calm_comms inbox corvus 0 > /dev/null
show_files

echo '--- 16 settings'
install_calm_comms "$refusal_location"
settings_file="$refusal_location/calm_comms_settings.json"
try_settings() {
  echo "  $1:"
  bash "$refusal_location/calm_comms.sh" overview 2>&1 | sed "s|$refusal_location/||I; s/^/    /"
  echo "    exit ${PIPESTATUS[0]}"
}
try_settings 'no settings file'
write_settings "$haven" | sed 's/"read_mail_kept_days": 7,/"read_mail_kept_days": 7/' > "$settings_file"
try_settings 'a missing comma'
echo '[]' > "$settings_file"
try_settings 'an array'
{ write_settings "$haven"; echo '{}'; } > "$settings_file"
try_settings 'a second JSON value'
write_settings "$haven" | sed '/long_watcher_minutes/d; s/"poll_interval_seconds": 10/"poll_interval_seconds": 0/; s/"inbox_mail_limit": 3/"inbox_mail_limit": 2.5/; s/"write_throttle_seconds": 2/"write_throttle_seconds": 2,\n  "colour": "blue",\n  "write_throttle_seconds": 3/' > "$settings_file"
try_settings 'five issues in one file'
write_settings "$haven" | sed 's|"hall_mail_location": "[^"]*"|"hall_mail_location": null|' > "$settings_file"
try_settings 'hall_mail_location null'
write_settings 'test_haven' > "$settings_file"
try_settings 'relative locations'
write_settings "$test_location" > "$settings_file"
try_settings 'locations that are no folders'
{ printf '\xef\xbb\xbf'; write_settings "$haven"; } > "$settings_file"
try_settings 'a byte order mark before a valid file'

echo '--- 17 seat.ron'
calm_comms inbox corvus 100 > /dev/null
calm_comms on corvus short > "$test_location/watch_17.txt" 2>&1 &
watcher_pid=$!
sleep 2
echo '(seat: "corvus")' > "$hall_mail/corvus/seat.ron"
sleep 3
calm_comms send muninn corvus 'A real mail, after seat.ron.' > /dev/null
wait "$watcher_pid"
echo "  the watcher woke for: $(sed 's/^[^ ]* //' "$test_location/watch_17.txt")"
run inbox corvus
echo "  corvus in overview, nothing waiting besides seat.ron: $(calm_comms overview | grep '^corvus ')"
ls "$hall_mail/corvus" | sed 's/^/    corvus: /'
