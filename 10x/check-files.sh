#!/bin/sh
# Check that present owner-requirements.md and agent-summary.md files
# contain the required headings listed in 10x-schema.md.
# Reads only those project files and the schema. Reads nothing secret.
# Usage: 10x-check.sh [project-dir]
# Exits 0 and prints OK when every present file has its headings.
# Exits 1 and lists missing headings otherwise.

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
if [ "$report" = "OK" ]; then
  printf '%s\n' "$report"
  exit 0
fi
printf '%s\n' "$report"
exit 1
