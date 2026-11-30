#!/usr/bin/env bash
# Practice timer kept in the repo. vm-setup.sh and install.sh do not install or start it.
# The clock stays on your own computer. These marks are our practice timing.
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
     3) echo "MIN 3: if the overview is not back, pick from what you have." ;;
     7) echo "MIN 7: the slice should be picked. Say what you are building and ask about a hard constraint." ;;
    11) echo "MIN 11: leave Explore, even if the map is thin." ;;
    17) echo "MIN 17: approve the plan, thin or not." ;;
    26) echo "MIN 26: 9 minutes into the build. Stop adding features and go to the tests and the score check." ;;
    28) echo "MIN 28: stop coding." ;;
    32) echo "MIN 32: end of review. /diff and /code-review low only, and only before /explain. Never ultra." ;;
    34) echo "MIN 34: /explain should be done. Buffer until the talk." ;;
    39) echo "MIN 39: you present, including the demo and the score. Claude stays quiet unless you ask." ;;
    50) echo "MIN 50: time. Stop." ;;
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
