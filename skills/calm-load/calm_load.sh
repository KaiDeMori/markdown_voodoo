#!/usr/bin/env bash
# calm_load: prints the SKILL.md of hallmark tools by name, without its front matter, for ravens without a Skill tool.
# It is deployed as a skill itself, so the folder around its own folder holds the skills, and no path is written here or shown.
# Usage: calm_load.sh <name> [name ...]

set -u

if (( $# == 0 )); then echo 'calm-load <name> [name ...]?'; exit 1; fi
skills_location=$(dirname "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")")

is_hallmark_tool() {
  awk '
    { sub(/\r$/, "") }
    NR == 1 { if ($0 != "---") { result = 1; exit } next }
    $0 == "---" { result = marked ? 0 : 1; closed = 1; exit }
    /hallmark_tool/ { marked = 1 }
    END { if (!closed && result == "") result = 1; exit result }
  ' "$1"
}

print_without_front_matter() {
  awk '
    { sub(/\r$/, "") }
    NR == 1 && $0 == "---" { in_front_matter = 1; next }
    in_front_matter && $0 == "---" { in_front_matter = 0; next }
    !in_front_matter { print }
  ' "$1"
}

failed=0
for name in "$@"; do
  skill_file="$skills_location/$name/SKILL.md"
  if [[ -z $name || $name == */* || $name == *\\* || $name == . || $name == .. || ! -f $skill_file ]] || ! is_hallmark_tool "$skill_file"; then
    echo "$name: no hallmark tool of that name"
    failed=1
    continue
  fi
  echo "--- $name"
  print_without_front_matter "$skill_file"
done
exit "$failed"
