#!/bin/sh
# Copy the candidate golden run to the approved baseline.
# Review 10x/evals/golden/candidate/ first. This script does not commit.
# Usage: sh 10x/evals/approve-baseline.sh
set -e
here=$(cd "$(dirname "$0")" && pwd)
src="$here/golden/candidate"
dst="$here/golden/approved"
for f in explore.md board.md agent-summary.md run-info.md; do
  if [ ! -f "$src/$f" ]; then
    echo "Candidate is incomplete: missing $src/$f" >&2
    exit 2
  fi
done
mkdir -p "$dst"
for f in explore.md board.md agent-summary.md run-info.md; do
  cp "$src/$f" "$dst/$f"
done
# Stamp the approved copy only. Do not change the candidate.
{
  echo
  echo "Approved: $(date '+%Y-%m-%d %H:%M %Z')"
  echo "Copied from 10x/evals/golden/candidate/ by approve-baseline.sh."
} >> "$dst/run-info.md"
# If a previous Status line exists, mark this copy approved.
# Portable in-place edit: rewrite the file.
tmp=$(mktemp)
awk 'BEGIN{done=0} /^Status:/{print "Status: approved baseline."; done=1; next} {print}' "$dst/run-info.md" > "$tmp"
mv "$tmp" "$dst/run-info.md"
echo "Copied candidate to $dst"
echo "The candidate folder is unchanged. Commit the approved files if you want them saved in git."
