#!/usr/bin/env bash
# Practice timer kept in the repo. vm-setup.sh and install.sh do not install or start it.
# The interview clock stays on your own computer.
#   bash timer.sh          50 minute run
#   bash timer.sh 20       shorter run (warnings that are past the end are skipped)
# Testing the timer itself: SECS_PER_MIN=1 bash timer.sh 3   (one second per "minute")
set -u
total="${1:-50}"
spm="${SECS_PER_MIN:-60}"
start="$(date +%s)"
last=-1

msg() {
  case "$1" in
    10) echo "MIN 10: Explore is done. Leave even if the map is still thin." ;;
    20) echo "MIN 20: Design is done. Leave with a thin approved plan." ;;
    36) echo "MIN 36: stop coding. Check the commit and the evidence." ;;
    40) echo "MIN 40: explanation starts. You talk. The runbook is on your own computer." ;;
    50) echo "MIN 50: time. Stop. Nothing leaves the VM." ;;
    *) return 1 ;;
  esac
}

echo "Timer started for $total minutes at $(date +%H:%M:%S)."
while :; do
  now="$(date +%s)"
  min=$(( (now - start) / spm ))
  if [ "$min" -ne "$last" ]; then
    last="$min"
    if line="$(msg "$min")" && [ "$min" -le "$total" ]; then
      printf '\a\n==== %s ====\n\n' "$line"
    else
      printf 'minute %d of %d\n' "$min" "$total"
    fi
  fi
  [ "$min" -ge "$total" ] && break
  sleep 1
done
