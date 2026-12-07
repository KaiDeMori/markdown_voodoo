#!/usr/bin/env bash
# calm_load: prints the SKILL.md of hallmark tools by name, without its front matter, for ravens without a Skill tool.
# It is deployed as a skill itself, so the folder around its own folder holds the skills, and no path is written here or shown.
# --common stands for the common hallmark tools, read from the hallmark's own list, so no copy of that list lives here.
# Usage: calm_load.sh <name> [name ...]
#        calm_load.sh --common [name ...]

set -u

if (( $# == 0 )); then echo 'calm-load <name> [name ...], or calm-load --common?'; exit 1; fi
skills_location=$(dirname "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")")

common_tool_names() {
  awk '
    { sub(/\r$/, "") }
    /^#/ { in_common_tools = ($0 ~ /^#+ Always load/); next }
    in_common_tools && /^- / { print substr($0, 3) }
  ' "$skills_location/hallmark/SKILL.md" 2>/dev/null
}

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
names=()
declare -A named
for argument in "$@"; do
  if [[ $argument == --common ]]; then
    mapfile -t argument_names < <(common_tool_names)
    if (( ${#argument_names[@]} == 0 )); then echo '--common: the hallmark lists no common tools'; failed=1; fi
  elif [[ $argument == -* ]]; then
    echo "$argument: no such option; --common loads the common hallmark tools"
    failed=1
    argument_names=()
  else
    argument_names=("$argument")
  fi
  for name in "${argument_names[@]}"; do
    if [[ -z ${named[$name]:-} ]]; then named[$name]=1; names+=("$name"); fi
  done
done

for name in "${names[@]}"; do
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
