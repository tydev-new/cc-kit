#!/usr/bin/env bash
# Practice timer. Prints the elapsed time every minute and a banner at 10, 30, 36, 40 and 50 minutes.
#   bash timer.sh          50 minute run
#   bash timer.sh 20       shorter run (warnings that are past the end are skipped)
# Testing the timer itself: SECS_PER_MIN=1 bash timer.sh 3   (one second per "minute")
# Put it in its own tmux window or pane so it keeps running.
set -u
total="${1:-50}"
spm="${SECS_PER_MIN:-60}"
start="$(date +%s)"
last=-1

msg() {
  case "$1" in
    10) echo "MIN 10: orient is done. Plan with 2-3 slices should be on screen. Pick one by minute 13 and say why out loud." ;;
    30) echo "MIN 30: stop adding features. Verify what you have: tests, git diff, qa-tester. Write what is unverified in NOTES.md." ;;
    36) echo "MIN 36: stop coding. Commit. Run /explain and fix any claim you cannot defend." ;;
    40) echo "MIN 40: explanation starts. Talk out loud, as if the customer is listening. Need, findings, why this slice, what you rejected, demo, risks, next steps." ;;
    50) echo "MIN 50: time. Stop. Do the self-debrief (cases/README.md) while it is fresh." ;;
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
