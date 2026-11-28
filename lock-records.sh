#!/usr/bin/env bash
# Makes the records folder read-only so a stray Bash command cannot change the data.
# This is the backup layer. The main layer is the Edit/Write deny rules in settings.json.
#
#   bash ~/cc-kit/lock-records.sh              lock records/, data/ and extracted/ (whichever exist here)
#   bash ~/cc-kit/lock-records.sh path/to/dir  lock that folder instead
#   bash ~/cc-kit/lock-records.sh --unlock     make them writable again (add a path to unlock just one)
#
# Run it from the project root, after the mapper has run. Safe to re-run.
# It does NOT stop root, and chmod only works on files you own. A read-only folder also blocks
# creating new files inside it, so write scratch output somewhere else (for example /tmp).
set -uo pipefail

mode=lock
targets=()
for a in "$@"; do
  case "$a" in
    --unlock|-u) mode=unlock ;;
    -h|--help) sed -n '2,12p' "$0"; exit 0 ;;
    *) targets+=("$a") ;;
  esac
done

if [ "${#targets[@]}" -eq 0 ]; then
  for d in records data extracted; do
    [ -d "$d" ] && targets+=("$d")
  done
fi
if [ "${#targets[@]}" -eq 0 ]; then
  echo "No records/, data/ or extracted/ folder here. cd to the project root or pass a path." >&2
  exit 1
fi

me="$(id -u)"
rc=0
for d in "${targets[@]}"; do
  if [ ! -d "$d" ]; then echo "skip    $d (not a directory)"; continue; fi
  foreign="$(find "$d" ! -user "$me" 2>/dev/null | head -3)"
  if [ -n "$foreign" ] && [ "$me" -ne 0 ]; then
    echo "WARNING $d has files you do not own (first few below). chmod will fail on them."
    echo "$foreign" | sed 's/^/          /'
  fi
  if [ "$mode" = lock ]; then
    if chmod -R a-w "$d"; then echo "locked   $d (read-only)"; else echo "FAILED   $d" >&2; rc=1; fi
  else
    if chmod -R u+w "$d"; then echo "unlocked $d (owner can write)"; else echo "FAILED   $d" >&2; rc=1; fi
  fi
done

if [ "$mode" = lock ]; then
  [ "$me" -eq 0 ] && echo "NOTE: you are root, and root ignores file permissions. Only the Edit/Write deny rules protect you here."
  echo "NOTE: this stops Bash writes by your user, not root. Undo with: bash $0 --unlock"
fi
exit "$rc"
