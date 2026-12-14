#!/usr/bin/env bash
# run_test.sh rebuilds calm-find's test ground and runs this folder's calm_find.sh on each case.
# run_test.sh answers in one line, or shows each failed case.
skill_location=$(cd "$(dirname "$0")" && pwd) || exit 1
script="$skill_location/calm_find.sh"
classification="$skill_location/../hallmark/hallmark_fs_nodes_classification.txt"
ground="$(cd "$skill_location/../.." && pwd)/testing_ground/calm-find" || exit 1

rm -rf "$ground"
mkdir -p "$ground"/{.hidden,.venv,drafts,layout/inner/deeper,src/__pycache__,sub/.venv,sub/old}
cd "$ground" || exit 1
touch readme.md tool.sh .gitignore .hidden/notes.md .venv/site.py src/main.py src/util.py src/__pycache__/main.pyc sub/.venv/lib.py

passed=0
failed=0

# The expected output arrives on stdin, so calm_find.sh gets /dev/null instead.
check() {
  local name=$1 expected actual
  shift
  expected=$(cat)
  actual=$(bash "$script" "$@" < /dev/null 2>&1)
  if [[ $actual == "$expected" ]]; then
    passed=$((passed + 1))
  else
    failed=$((failed + 1))
    printf '%s: calm-find %s\n--- expected\n%s\n--- actual\n%s\n' "$name" "$*" "$expected" "$actual"
  fi
}

check 'map' . <<'EOF'
here: 1 markdown · 1 source · 1 other
.hidden/: 1 markdown
.venv/: noisy
drafts/: empty
layout/: only folders
src/: 2 source
sub/: only noisy
EOF

check 'map of a noisy folder' .venv <<'EOF'
here: 1 source
EOF

check 'map of an empty folder' drafts <<'EOF'
nothing here
EOF

check 'map of a folder with only folders' layout <<'EOF'
inner/: only folders
EOF

check 'kind in a noisy folder' source .venv <<'EOF'
.venv/site.py
EOF

check 'kind past a noisy folder' source sub <<'EOF'
no source
EOF

check 'kinds' kinds < <(grep -v -E '^[[:space:]]*(#|$)' "$classification" | tr -d '\r')

if (( failed )); then echo "$passed passed, $failed failed"; exit 1; fi
echo "$passed passed"
