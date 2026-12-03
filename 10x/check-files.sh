#!/bin/sh
# Check that present owner-requirements.md and agent-summary.md files
# contain the required headings listed in 10x-schema.md.
# When agent-summary.md has ## Need your decision, also check that **Blocker**,
# **Clarification questions**, and **Assumptions to confirm** appear in that order,
# that each item under Blocker and Clarification questions is one direct question
# ending with a question mark, and flag an item that appears in both Ask
# and Assumptions.
# The overlap check is a simple heuristic: it compares normalized lines,
# and it flags two items that share three or more distinctive words
# (length 5 or more, ignoring a short stop list). It can miss a paraphrase
# that shares no long words, and it can flag two different items that
# happen to share those words. A short shared word such as "returns"
# alone does not flag unrelated items.
# Reads only those project files and the schema. Reads nothing secret.
# Usage: 10x-check.sh [project-dir]
# Exits 0 and prints OK when the checks pass.
# Exits 1 and lists problems otherwise.

set -eu

if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
  echo "Usage: 10x-check.sh [project-dir]"
  exit 0
fi

dir="."
if [ -n "${1:-}" ]; then
  dir="$1"
fi

if [ ! -d "$dir" ]; then
  echo "project directory not found: $dir" >&2
  exit 1
fi

dir=$(cd "$dir" && pwd)
script_dir=$(cd "$(dirname "$0")" && pwd)

schema=""
if [ -f "$script_dir/10x-schema.md" ]; then
  schema="$script_dir/10x-schema.md"
elif [ -f "$dir/.claude/10x-schema.md" ]; then
  schema="$dir/.claude/10x-schema.md"
elif [ -f "$dir/10x/schema.md" ]; then
  schema="$dir/10x/schema.md"
else
  echo "Cannot find 10x-schema.md next to this script or under $dir." >&2
  exit 1
fi

required=$(awk '
  BEGIN { in_req = 0; file = "" }
  $0 == "## Required headings" { in_req = 1; next }
  in_req && /^## / { in_req = 0 }
  in_req && /^### / {
    file = $0
    sub(/^### /, "", file)
    next
  }
  in_req && file != "" && /^- `## / {
    heading = $0
    sub(/^- `/, "", heading)
    sub(/`$/, "", heading)
    print file "\t" heading
  }
' "$schema")

if [ -z "$required" ]; then
  echo "The schema has no required headings to check: $schema" >&2
  exit 1
fi

# shellcheck disable=SC2016
report=$(printf '%s\n' "$required" | awk -F '\t' -v dir="$dir" '
  {
    file = $1
    heading = $2
    path = dir "/" file
    if (!(file in present)) {
      present[file] = (system("test -f \"" path "\"") == 0) ? 1 : 0
      if (present[file] && !(file in seen_file)) {
        seen_file[file] = 1
        order[++nfiles] = file
      }
    }
    if (!present[file]) {
      next
    }
    if (!(path in loaded)) {
      loaded[path] = 1
      while ((getline line < path) > 0) {
        found[path, line] = 1
      }
      close(path)
    }
    if (!found[path, heading]) {
      if (miss[file] == "") {
        miss[file] = heading
      } else {
        miss[file] = miss[file] ", " heading
      }
    }
  }
  END {
    bad = 0
    for (i = 1; i <= nfiles; i++) {
      file = order[i]
      if (miss[file] != "") {
        print "Missing in " file ": " miss[file]
        bad = 1
      }
    }
    if (!bad) {
      print "OK"
    }
    exit 0
  }
')
# Need your decision sub-headings and Clarification questions / Assumptions overlap, when the section exists.
needs_report=""
summary="$dir/agent-summary.md"
if [ -f "$summary" ] && grep -Eq '^## Need your decision$' "$summary"; then
  needs_tmp=$(mktemp)
  awk '/^## Need your decision$/{on=1; next} on && /^## /{exit} on' "$summary" > "$needs_tmp"
  needs_report=$(awk '
    function rest(line) {
      sub(/^\*\*[^*]+\*\*:?[[:space:]]*/, "", line)
      return line
    }
    function empty_label(s) {
      return s ~ /^(None|Nothing)\.?$/
    }
    function norm(s) {
      s = tolower(s)
      gsub(/[^a-z0-9 ]/, " ", s)
      gsub(/[[:space:]]+/, " ", s)
      sub(/^ /, "", s)
      sub(/ $/, "", s)
      return s
    }
    function wordcount(s,    n) {
      if (s == "") return 0
      n = split(s, _wc, " ")
      return n
    }
    function is_stop(w) {
      return w in stop
    }
    function fill_words(s, dest,    n, i, w) {
      delete dest
      n = split(s, tmp, " ")
      for (i = 1; i <= n; i++) {
        w = tmp[i]
        if (length(w) >= 5 && !is_stop(w)) dest[w] = 1
      }
    }
    function add_item(kind, text,    ntext) {
      ntext = text
      sub(/^[[:space:]]*[-*][[:space:]]+/, "", ntext)
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", ntext)
      if (ntext == "" || empty_label(ntext)) return
      nitems++
      items[nitems] = ntext
      kinds[nitems] = kind
    }
    BEGIN {
      # Short common words that should not, by themselves, make two items overlap.
      n = split("about after again being could would should shall their there these those which while where other under listed rather still every first using going because without something client confirm assumed already before", sw, " ")
      for (i = 1; i <= n; i++) stop[sw[i]] = 1
    }
    /^\*\*Blocker(:\*\*|\*\*)/ {
      if (!pos_b) pos_b = NR
      sec = "blocker"
      add_item("blocker", rest($0))
      next
    }
    /^\*\*Clarification questions(:\*\*|\*\*)/ {
      if (!pos_a) pos_a = NR
      sec = "ask"
      add_item("ask", rest($0))
      next
    }
    /^\*\*Assumptions to confirm(:\*\*|\*\*)/ {
      if (!pos_s) pos_s = NR
      sec = "assum"
      add_item("assum", rest($0))
      next
    }
    /^\*\*/ { sec = ""; next }
    sec == "ask" || sec == "assum" || sec == "blocker" { add_item(sec, $0) }
    END {
      if (!pos_b || !pos_a || !pos_s) {
        print "Need your decision is missing required sub-headings, in this order: **Blocker**, **Clarification questions**, **Assumptions to confirm**."
      } else if (!(pos_b < pos_a && pos_a < pos_s)) {
        print "Need your decision sub-headings are out of order. They must appear as **Blocker**, then **Clarification questions**, then **Assumptions to confirm**."
      }
      for (i = 1; i <= nitems; i++) {
        if (kinds[i] != "ask" && kinds[i] != "blocker") continue
        text = items[i]
        okq = (text ~ /\?$/)
        head = text
        sub(/\?$/, "", head)
        if (!okq || index(head, "?")) {
          excerpt = text
          if (length(excerpt) > 80) excerpt = substr(excerpt, 1, 77) "..."
          print "Each item under Blocker and Clarification questions must be one direct question, ending with a question mark: " excerpt
        }
      }
      for (i = 1; i <= nitems; i++) {
        if (kinds[i] != "ask") continue
        ni = norm(items[i])
        fill_words(ni, wa)
        for (j = 1; j <= nitems; j++) {
          if (kinds[j] != "assum") continue
          nj = norm(items[j])
          overlap = 0
          if (ni == nj) overlap = 1
          else if (length(ni) >= 24 && length(nj) >= 24 && (index(ni, nj) || index(nj, ni)) && wordcount(ni) >= 4 && wordcount(nj) >= 4) overlap = 1
          else {
            fill_words(nj, wb)
            shared = 0
            for (w in wa) if (w in wb) shared++
            if (shared >= 3) overlap = 1
          }
          if (overlap) {
            excerpt = items[i]
            if (length(excerpt) > 80) excerpt = substr(excerpt, 1, 77) "..."
            print "Need your decision lists the same item under Clarification questions and Assumptions to confirm: " excerpt
          }
        }
      }
    }
  ' "$needs_tmp")
  rm -f "$needs_tmp"
fi

if [ "$report" = "OK" ] && [ -z "$needs_report" ]; then
  printf '%s\n' "$report"
  exit 0
fi
if [ "$report" != "OK" ]; then
  printf '%s\n' "$report"
fi
if [ -n "$needs_report" ]; then
  printf '%s\n' "$needs_report"
fi
exit 1
