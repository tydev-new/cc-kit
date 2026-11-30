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
     5) echo "MIN 5: if the overview is not back, pick from what you have." ;;
     7) echo "MIN 7: the slice should be picked. Say what you are building and ask about a hard constraint." ;;
    10) echo "MIN 10: leave Explore, even if the map is thin." ;;
    18) echo "MIN 18: approve the plan, thin or not." ;;
    28) echo "MIN 28: if the first check is not passing, cut to that one check." ;;
    31) echo "MIN 31: optional /diff and /code-review low only if a check has passed and you are ahead. Never ultra." ;;
    35) echo "MIN 35: stop coding. Run /explain." ;;
    40) echo "MIN 40: you talk. Claude stays quiet unless you ask." ;;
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
