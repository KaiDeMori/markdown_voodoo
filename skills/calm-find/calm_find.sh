#!/usr/bin/env bash
# calm_find: what kinds of files a folder holds, where they are, and what one of them would cost a window.
# overview: a map one level down: the folder's own files and each subfolder, counted by kind, nothing inside named.
# <kind>: the paths of one kind, up to a limit, then how many more; a text file's token count stands in front while its T line holds.
# what: one fact about one file, the one its kind is about.
# kinds: the kinds with their extensions, and the noisy folders, as hallmark_fs_nodes_classification.txt names them.
# Usage: calm_find.sh [folder]
#        calm_find.sh <kind> [folder]
#        calm_find.sh what <file>
#        calm_find.sh kinds

list_limit=20
# Below this many bytes a text file is small, and nothing needs counting.
small_bytes=4096
token_counter_location="$HOME/.claude/skills/token-counter/token_counter.sh"
classification_location="$(dirname "${BASH_SOURCE[0]}")/../hallmark/hallmark_fs_nodes_classification.txt"
pdf_jokes=(
  'a photograph of a thought. Ask for the thought.'
  'wonderful, on paper.'
  'Turing-complete. Markdown is not.'
  "Don't panic. Ask for the text instead."
  'a picture of text, wearing a tie.'
  'paper, pretending to be digital, pretending to be paper.'
)

set -e

kind_names=()
noisy_folders=()
classification_lines=()
extension_kinds=''

read_classification() {
  local line line_number=0 name entries extension extensions
  [[ -f $classification_location ]] || { echo 'hallmark_fs_nodes_classification.txt is missing; a word to Wally fixes it.'; exit 1; }
  while IFS= read -r line || [[ -n $line ]]; do
    line_number=$((line_number + 1))
    line=${line%$'\r'}
    if [[ $line =~ ^[[:space:]]*(#|$) ]]; then continue; fi
    read -r name <<< "${line%%:*}"
    read -r entries <<< "${line#*:}"
    if [[ $line != *:* || -z $name || -z $entries || ( $name == *[[:space:]]* && $name != 'noisy folders' ) ]]; then
      echo "hallmark_fs_nodes_classification.txt, line $line_number: \"$line\" needs a kind of one word, or noisy folders, then a colon and its entries."
      exit 1
    fi
    classification_lines+=("$line")
    if [[ $name == 'noisy folders' ]]; then
      read -r -a noisy_folders <<< "$entries"
    else
      kind_names+=("$name")
      read -r -a extensions <<< "${entries,,}"
      for extension in "${extensions[@]}"; do extension_kinds+="$extension=$name "; done
    fi
  done < "$classification_location"
}

read_classification
# awk reads both through the environment.
export extension_kinds kind_order="${kind_names[*]}"

# A file's kind comes from its extension alone, so nothing is opened to sort it.
classify='
  BEGIN {
    pair_count = split(ENVIRON["extension_kinds"], pairs, " ")
    for (pair_number = 1; pair_number <= pair_count; pair_number++) {
      equals = index(pairs[pair_number], "=")
      kind_of[substr(pairs[pair_number], 1, equals - 1)] = substr(pairs[pair_number], equals + 1)
    }
  }
  function kind(path,    name, extension) {
    name = path
    sub(/.*\//, "", name)
    extension = (name ~ /\./) ? tolower(name) : ""
    sub(/.*\./, "", extension)
    return (extension in kind_of) ? kind_of[extension] : "other"
  }'

noisy_test=()
for folder_name in "${noisy_folders[@]}"; do noisy_test+=(-o -name "$folder_name"); done
if (( ${#noisy_test[@]} )); then noisy_test=('(' "${noisy_test[@]:1}" ')'); else noisy_test=(-false); fi

list_files() {
  # -mindepth 1 keeps the tests off the given folder, so find enters the given folder, noisy or not.
  find "$1" -mindepth 1 "${noisy_test[@]}" -prune -o -type f -print
}

list_entries() {
  # One line per file, empty folder and noisy folder: its type, a tab, and its path below the folder.
  # find prints nothing for a file with a noisy folder's name.
  find "$1" -mindepth 1 "${noisy_test[@]}" \( -type d -printf 'noisy\t%P\n' -o -true \) -prune -o -type d -empty -printf 'empty\t%P\n' -o -type f -printf 'file\t%P\n'
}

show_overview() {
  # A map one level down: the folder's own files, then each subfolder counted as a whole, with nothing inside it named.
  list_entries "$1" | awk "$classify"'
    {
      tab = index($0, "\t")
      type = substr($0, 1, tab - 1)
      relative = substr($0, tab + 1)
      slash = index(relative, "/")
      if (type == "file") {
        bucket = slash ? substr(relative, 1, slash) : "here"
        counts[bucket, kind(relative)]++
      } else {
        bucket = slash ? substr(relative, 1, slash) : relative "/"
        if (type == "noisy") { if (slash) noisy_inside[bucket] = 1; else noisy[bucket] = 1 }
        if (type == "empty" && !slash) empty[bucket] = 1
      }
      buckets[bucket] = 1
    }
    END {
      order_count = split(ENVIRON["kind_order"] " other", order, " ")
      for (bucket in buckets) {
        line = ""
        for (i = 1; i <= order_count; i++) {
          count = counts[bucket, order[i]]
          if (!count) continue
          label = (count == 1 && order[i] ~ /s$/) ? substr(order[i], 1, length(order[i]) - 1) : order[i]
          line = line (line ? " · " : "") count " " label
        }
        if (noisy[bucket]) line = "noisy"
        else if (!line) line = noisy_inside[bucket] ? "only noisy" : (empty[bucket] ? "empty" : "only folders")
        # The sort key puts the folder itself first, then its subfolders by name.
        print ((bucket == "here") ? "0" : "1" bucket) "\t" bucket ": " line
      }
    }' | sort | cut -f2 | awk -v limit="$list_limit" '
    NR <= limit { print }
    END {
      if (NR > limit) print "and " (NR - limit) " more folders"
      if (!NR) print "nothing here"
    }'
}

# The T, U+FE054, and the old T, U+E054, as their UTF-8 bytes: a T line is read the way token-counter reads it.
t_character=$'\xf3\xbe\x81\x94'
old_t_character=$'\xee\x81\x94'
t_line_pattern="^($t_character|$old_t_character)([0-9]+)( ([0-9]+))?("$'\r\n|\r|\n'")"

t_line_token_count() {
  # The size on a T line counts the bytes below it, so the count holds while the file is that line plus that many bytes.
  # Only token-counter writes a T line, so a T line without a fitting size is deleted.
  # The C locale reads and counts bytes; under UTF-8, this bash counts in UTF-16 units, and the T would count as two.
  local LC_ALL=C first_bytes temporary_location
  IFS= read -r -N 64 first_bytes < "$1" || true
  [[ $first_bytes =~ $t_line_pattern ]] || return 0
  if [[ -n ${BASH_REMATCH[4]} ]] && (( ${#BASH_REMATCH[0]} + 10#${BASH_REMATCH[4]} == $(wc -c < "$1") )); then
    echo $(( 10#${BASH_REMATCH[2]} ))
    return 0
  fi
  temporary_location=$(mktemp "$(dirname "$1")/.$(basename "$1").XXXXXX") || return 0
  tail -c +$(( ${#BASH_REMATCH[0]} + 1 )) "$1" > "$temporary_location" && mv -f "$temporary_location" "$1" || rm -f "$temporary_location"
}

put_token_counts_in_front() {
  # Only the listed paths are files; the closing line, such as "and 3 more", passes as it is.
  local line token_count
  while IFS= read -r line; do
    token_count=''
    if [[ -f $line ]]; then token_count=$(t_line_token_count "$line"); fi
    if [[ -n $token_count ]]; then line="$t_character$token_count $line"; fi
    printf '%s\n' "$line"
  done
}

show_kind() {
  local token_step=cat
  # T lines live in the text kinds, the ones what counts too.
  if [[ $1 == markdown || $1 == source || $1 == text ]]; then token_step=put_token_counts_in_front; fi
  list_files "$2" | awk -v wanted="$1" -v limit="$list_limit" "$classify"'
    kind($0) == wanted { if (++count <= limit) print }
    END {
      if (count > limit) print "and " (count - limit) " more"
      if (!count) print "no " wanted
    }' | "$token_step"
}

show_what() {
  local file_location=$1 kind extension file_size resolution token_line
  [[ -f $file_location ]] || { echo "what takes one file, and $file_location is none."; exit 1; }
  kind=$(printf '%s\n' "$file_location" | awk "$classify"' { print kind($0) }')
  extension=${file_location##*.}
  extension=${extension,,}
  case $kind in
    images)
      # file names the resolution of png, jpg, gif and webp; the last width x height in its line is the image's own.
      resolution=$(file -b "$file_location" | grep -oE '[0-9]+ ?x ?[0-9]+' | tail -n 1 | tr -d ' ' || true)
      if [[ -n $resolution ]]; then echo "$extension, ${resolution/x/×}"
      elif [[ $extension == svg ]]; then echo 'svg, vector'
      else echo "$extension, resolution unknown"
      fi
      ;;
    markdown|source|text)
      file_size=$(wc -c < "$file_location")
      if (( file_size < small_bytes )); then echo "$kind, small"; return; fi
      # The token counter sends the file to Anthropic and answers with an exact count, or with a doc's cached one from its T line.
      token_line=$(bash "$token_counter_location" "$file_location" 2> /dev/null || true)
      if [[ $token_line == *' tokens' || $token_line == *' tokens (cached)' ]]; then echo "$kind, ${token_line##*: }"; else echo "$kind, tokens unknown"; fi
      ;;
    pdf)
      # Bash is Turing-complete, so the picker is too.
      echo "pdf: ${pdf_jokes[RANDOM % ${#pdf_jokes[@]}]}"
      ;;
    *)
      echo "other, $(file -b "$file_location" | cut -d, -f1)"
      ;;
  esac
}

# Windows paths like C:\Users come with backslashes; every path turns them into forward slashes before anything else sees it.
verb=${1:-}
path_argument=${2:-}
path_argument=${path_argument//\\//}
case $verb in
  what)
    [[ -n $path_argument ]] || { echo 'what <file>?'; exit 1; }
    show_what "$path_argument"
    ;;
  kinds)
    printf '%s\n' "${classification_lines[@]}"
    ;;
  *)
    if [[ " ${kind_names[*]} other " == *" $verb "* ]]; then
      [[ -d ${path_argument:-.} ]] || { echo "No folder ${path_argument:-.}."; exit 1; }
      show_kind "$verb" "${path_argument:-.}"
    else
      folder=${verb//\\//}
      [[ -d ${folder:-.} ]] || { echo "No folder $folder; calm-find kinds shows the kinds."; exit 1; }
      show_overview "${folder:-.}"
    fi
    ;;
# exit shares the line with esac, so bash parses it before running and never reads a script that changed meanwhile.
esac; exit
