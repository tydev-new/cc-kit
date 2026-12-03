#!/bin/sh
# Semantic comparison of a Plan run against the approved golden baseline.
# Usage:
#   sh 10x/evals/compare-to-baseline.sh RUN_DIR
#   sh 10x/evals/compare-to-baseline.sh --stand-in RUN_DIR COMPARISON_FILE
#
# RUN_DIR holds explore.md and board.md extracts (and agent-summary.md).
# Writes RUN_DIR/comparison.md and prints it.
# Heading renames in the current kit (Needs you to Need your decision, and
# Ask the client to Clarification questions) are treated as equivalent. This
# script never edits golden/approved/; it only normalizes a temporary copy of
# approved text when it is shown to the reviewer.
# Exit 0 if every listed difference is equivalent or better, 1 if any is worse,
# 2 on usage error, 3 if Claude Code is missing or not logged in (use --stand-in),
# 4 if there is no approved baseline yet.
set -u
here=$(cd "$(dirname "$0")" && pwd)
approved="$here/golden/approved"
# Rewrite retired section headings to the current names on stdout.
# Never writes back to approved/.
normalize_headings() {
  sed -e "s/Ask the client/Clarification questions/g" \
      -e "s/Needs you/Need your decision/g" \
      "$1"
}
mode=real
dir=
comp=

while [ $# -gt 0 ]; do
  case "$1" in
    --stand-in) mode=standin; dir=${2:-}; comp=${3:-}; shift; shift; [ $# -gt 0 ] && shift ;;
    -h|--help) sed -n '2,16p' "$0"; exit 0 ;;
    *) dir=$1; shift ;;
  esac
done

if [ -z "$dir" ] || [ ! -f "$dir/explore.md" ] || [ ! -f "$dir/board.md" ]; then
  echo "Usage: compare-to-baseline.sh RUN_DIR" >&2
  echo "   or: compare-to-baseline.sh --stand-in RUN_DIR COMPARISON_FILE" >&2
  exit 2
fi
if [ ! -f "$approved/explore.md" ] || [ ! -f "$approved/board.md" ]; then
  echo "No approved baseline yet. Review 10x/evals/golden/candidate/ and run" >&2
  echo "sh 10x/evals/approve-baseline.sh when you accept it." >&2
  exit 4
fi

if [ "$mode" = standin ]; then
  if [ ! -f "$comp" ]; then
    echo "Stand-in mode needs a comparison file with one difference per line," >&2
    echo "each labeled worse, equivalent, or better, plus an Overall line." >&2
    exit 2
  fi
  {
    echo "Reviewer: stand-in run, not Claude Code"
    echo
    cat "$comp"
  } > "$dir/comparison.md"
else
  if ! command -v claude >/dev/null 2>&1; then
    echo "Claude Code (claude) is not installed. Use --stand-in, or see 10x/evals/README.md." >&2
    exit 3
  fi
  probe=$(env -u ANTHROPIC_API_KEY claude -p "Reply with the single word ok." </dev/null 2>&1)
  if [ $? -ne 0 ] || printf '%s' "$probe" | grep -qi "not logged in\|/login"; then
    echo "Claude Code is installed but not logged in. Run claude and /login yourself," >&2
    echo "or use --stand-in. This script never uses an API key." >&2
    exit 3
  fi
  prompt=$(mktemp)
  {
    echo "You are the reviewer for a Plan eval. Compare the new run with the approved baseline."
    echo "The baseline is the accepted example, not text to match word for word."
    echo "Check whether the run states the same facts (numbers and record ids that can be checked),"
    echo "points to the same files, and proposes the same kind of design for each slice, at the"
    echo "same ambition and the same safety boundary."
    echo "List every material difference. Label each difference worse, equivalent, or better."
    echo "A missing fact, a weaker safety rule, or a more cautious slice design is worse."
    echo "A clearer wording of the same design, or extra checked evidence, can be equivalent or better."
    echo "The section heading Needs you was renamed to Need your decision, and Ask the client was"
    echo "renamed to Clarification questions. Treat those heading-only changes as equivalent."
    echo "End with one line: Overall: PASS - equivalent|better, or Overall: FAIL - worse, and a reason."
    echo "Do not invent facts. If a number in the new run is not in the baseline, say so."
    echo
    echo "# Approved Explore"; normalize_headings "$approved/explore.md"
    echo; echo "# Approved board"; normalize_headings "$approved/board.md"
    echo; echo "# New Explore"; cat "$dir/explore.md"
    echo; echo "# New board"; cat "$dir/board.md"
    if [ -f "$approved/agent-summary.md" ] && [ -f "$dir/agent-summary.md" ]; then
      echo; echo "# Approved agent-summary (headings normalized to current names; approved/ was not edited)"
      normalize_headings "$approved/agent-summary.md"
      echo; echo "# New agent-summary"; cat "$dir/agent-summary.md"
    fi
  } > "$prompt"
  env -u ANTHROPIC_API_KEY claude -p "$(cat "$prompt")" </dev/null > "$dir/comparison.md" 2>&1 ||
    { rm -f "$prompt"; echo "The reviewer call failed. See $dir/comparison.md." >&2; exit 2; }
  rm -f "$prompt"
  { echo "Reviewer: real Claude Code run (claude -p)"; echo; cat "$dir/comparison.md"; } > "$dir/comparison.md.tmp"
  mv "$dir/comparison.md.tmp" "$dir/comparison.md"
fi

cat "$dir/comparison.md"
echo
if grep -Eqi '^Overall: PASS' "$dir/comparison.md"; then
  if grep -Eqi 'worse' "$dir/comparison.md" && ! grep -Eqi '^Overall: PASS' "$dir/comparison.md"; then
    :
  fi
  echo "Comparison: PASS"
  exit 0
fi
if grep -Eqi 'worse' "$dir/comparison.md"; then
  echo "Comparison: FAIL (a difference is labeled worse, or Overall is not PASS)"
  exit 1
fi
echo "Comparison: FAIL (no Overall: PASS line)"
exit 1
