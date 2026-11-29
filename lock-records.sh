#!/usr/bin/env bash
# Makes one records path read-only so a stray shell redirect cannot change the data.
# Pass the path named in the Explore notes. This script does not guess a folder.
#
#   bash ~/cc-kit/lock-records.sh path/to/records
#   bash ~/cc-kit/lock-records.sh --unlock path/to/records
#
# Database files are not chmod'd. Changing their mode breaks ordinary SQLite reads,
# because SQLite writes a journal beside the file. Copy the database to /tmp and use that.
# chmod only works on files you own, and it does not stop root.
set -uo pipefail

mode=lock
targets=()
for a in "$@"; do
  case "$a" in
    --unlock|-u) mode=unlock ;;
    -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
    *) targets+=("$a") ;;
  esac
done

if [ "${#targets[@]}" -eq 0 ]; then
  echo "Pass the records path from the Explore notes." >&2
  echo "Example: bash $0 path/to/records" >&2
  echo "This script does not guess records/, data/, or extracted/." >&2
  exit 1
fi

is_database() {
  local f="$1" base sig
  [ -f "$f" ] || return 1
  base="$(basename "$f")"
  case "$base" in
    *.db|*.sqlite|*.sqlite3|*.sdb) return 0 ;;
  esac
  sig="$(dd if="$f" bs=15 count=1 2>/dev/null || true)"
  [ "$sig" = "SQLite format 3" ]
}

refuse_db() {
  local f="$1"
  echo "refused  $f (database file; chmod skipped)." >&2
  echo "         Copy it to /tmp if you need a scratch copy: cp $(printf '%q' "$f") /tmp/" >&2
}

apply_mode() {
  local path="$1"
  if [ "$mode" = lock ]; then
    chmod a-w "$path"
  else
    chmod u+w "$path"
  fi
}

me="$(id -u)"
rc=0
locked_any=0
refused_any=0

note_result() {
  local path="$1" status="$2"
  case "$status" in
    locked)
      locked_any=1
      if [ "$mode" = lock ]; then echo "locked   $path"; else echo "unlocked $path"; fi
      ;;
    refused)
      refused_any=1
      ;;
    failed)
      rc=1
      echo "FAILED   $path" >&2
      ;;
  esac
}

process_path() {
  local path="$1" foreign f
  if [ ! -e "$path" ]; then
    echo "skip    $path (does not exist)" >&2
    note_result "$path" failed
    return
  fi
  if is_database "$path"; then
    refuse_db "$path"
    note_result "$path" refused
    return
  fi
  if [ -f "$path" ]; then
    if apply_mode "$path"; then note_result "$path" locked; else note_result "$path" failed; fi
    return
  fi
  if [ ! -d "$path" ]; then
    echo "skip    $path (not a file or directory)" >&2
    note_result "$path" failed
    return
  fi
  foreign="$(find "$path" ! -user "$me" 2>/dev/null | head -3 || true)"
  if [ -n "$foreign" ] && [ "$me" -ne 0 ]; then
    echo "WARNING $path has files you do not own (first few below). chmod will fail on them."
    echo "$foreign" | sed 's/^/          /'
  fi
  if apply_mode "$path"; then note_result "$path" locked; else note_result "$path" failed; fi
  while IFS= read -r -d '' f; do
    if [ -f "$f" ] && is_database "$f"; then
      refuse_db "$f"
      note_result "$f" refused
      continue
    fi
    if apply_mode "$f"; then
      locked_any=1
    else
      note_result "$f" failed
    fi
  done < <(find "$path" -mindepth 1 \( -type f -o -type d \) -print0)
}

for d in "${targets[@]}"; do
  process_path "$d"
done

if [ "$mode" = lock ]; then
  [ "$me" -eq 0 ] && echo "NOTE: you are root, and root ignores file permissions."
  if [ "$refused_any" -eq 1 ]; then
    echo "NOTE: database files were left unchanged. Copy one to /tmp to query or experiment."
  fi
  echo "NOTE: undo with: bash $0 --unlock <path>"
fi
# A database-only path locks nothing. Mixed trees still lock the other files.
if [ "$locked_any" -eq 0 ]; then
  rc=1
fi
exit "$rc"
