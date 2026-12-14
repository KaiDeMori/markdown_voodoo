#!/usr/bin/env bash
# run_test.sh rebuilds calm-grep's test ground and runs this folder's calm_grep.sh on each case.
# run_test.sh answers in one line, or shows each failed case.
skill_location=$(cd "$(dirname "$0")" && pwd) || exit 1
script="$skill_location/calm_grep.sh"
ground="$(cd "$skill_location/../.." && pwd)/testing_ground/calm-grep" || exit 1

rm -rf "$ground"
mkdir -p "$ground"/{.venv,sub/__pycache__}
cd "$ground" || exit 1
echo needle > found.md
echo needle > .venv/hidden.md
echo needle > sub/__pycache__/hidden.md

passed=0
failed=0

# The expected output arrives on stdin, so calm_grep.sh gets /dev/null instead.
check() {
  local name=$1 expected actual
  shift
  expected=$(cat)
  actual=$(bash "$script" "$@" < /dev/null 2>&1)
  if [[ $actual == "$expected" ]]; then
    passed=$((passed + 1))
  else
    failed=$((failed + 1))
    printf '%s: calm-grep %s\n--- expected\n%s\n--- actual\n%s\n' "$name" "$*" "$expected" "$actual"
  fi
}

check 'count past noisy folders' count needle <<'EOF'
1 line in 1 file
EOF

check 'where past noisy folders' where needle <<'EOF'
found.md:1
EOF

if (( failed )); then echo "$passed passed, $failed failed"; exit 1; fi
echo "$passed passed"
