#!/bin/sh
# Plan eval for the golden case (cases/returns).
#
# Record a run with Claude Code (existing login, never an API key):
#   sh 10x/evals/run-plan-eval.sh
#   Copies cases/returns/repo to a temporary project, installs the kit, runs
#   /10x-req and /10x-build with `claude -p`, stops after Plan, and scores
#   the Explore text and the Slice board from agent-summary.md.
#
# Score a saved run (including a stand-in):
#   sh 10x/evals/run-plan-eval.sh --score DIR --label "stand-in run, not Claude Code"
#   DIR must hold agent-summary.md. If explore.md or board.md is missing, they
#   are extracted from that summary for comparison with the approved baseline.
#
# Scoring has two steps. First, check-shape.sh is a deterministic gate.
# Second, if 10x/evals/golden/approved/ holds an approved baseline, a reviewer
# compares the run with that baseline (claude -p, or --stand-in-comparison FILE).
# If nothing is approved yet, only the shape gate runs.
#
# Approve a reviewed candidate:
#   sh 10x/evals/approve-baseline.sh
#
# Exit codes: 0 all run checks pass, 1 a check failed, 2 usage or setup problem,
# 3 Claude Code is missing or not logged in (use stand-in mode).
# Exit 0 with a note when the shape gate passes and no baseline is approved yet.

set -u
here=$(cd "$(dirname "$0")" && pwd)
kit=$(cd "$here/../.." && pwd)
case_dir="$kit/cases/returns"
mode=real
dir=
label=
standin_comp=

while [ $# -gt 0 ]; do
  case "$1" in
    --score) mode=score; dir=${2:-}; shift 2 ;;
    --label) label=${2:-}; shift 2 ;;
    --stand-in-comparison) standin_comp=${2:-}; shift 2 ;;
    -h|--help) sed -n '2,28p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done

if [ "$mode" = real ]; then
  if ! command -v claude >/dev/null 2>&1; then
    echo "Claude Code (claude) is not installed on this machine." >&2
    echo "Use stand-in mode instead. See 10x/evals/README.md." >&2
    exit 3
  fi
  probe=$(env -u ANTHROPIC_API_KEY claude -p "Reply with the single word ok." </dev/null 2>&1)
  if [ $? -ne 0 ] || printf '%s' "$probe" | grep -qi "not logged in\|/login"; then
    echo "Claude Code is installed but not logged in. Run claude and /login yourself, or" >&2
    echo "use stand-in mode. See 10x/evals/README.md. This script never uses an API key." >&2
    exit 3
  fi
  [ -n "$label" ] || label="real Claude Code run (claude -p)"
  stamp=$(date +%Y%m%d-%H%M%S)
  dir="$here/results/claude-$stamp"
  mkdir -p "$dir"
  work=$(mktemp -d)
  trap 'rm -rf "$work"' EXIT
  cp -R "$case_dir/repo" "$work/project"
  (cd "$work/project" && git init -q && git add -A &&
    git -c user.name=Eval -c user.email=eval@example.invalid commit -qm baseline &&
    bash "$kit/setup.sh" . >/dev/null) || { echo "Could not install the kit." >&2; exit 2; }
  prompt=$(grep '^"' "$case_dir/CUSTOMER.md" | head -1)
  tools="Read Write Edit Bash(ls:*) Bash(cat:*) Bash(git:*) Bash(node:*) Bash(npm:*) Bash(sh:*) Bash(python3:*)"
  ask() { p=$1; shift; env -u ANTHROPIC_API_KEY claude -p "$p" --permission-mode acceptEdits --allowedTools "$tools" "$@" </dev/null; }
  (cd "$work/project" &&
    ask "/10x-req $prompt" >"$dir/req.out" 2>&1 &&
    ask "/10x-build" --append-system-prompt "EVAL RUN: do Intake, Explore, and Plan only. Write Project in 30 seconds, Need your decision, the Slice board, and the Decision only in agent-summary.md. When Explore finishes, print exactly Explore done and nothing else. Do not edit product code and do not start Build." >"$dir/build.out" 2>&1) ||
    { echo "A claude -p call failed. See $dir/*.out." >&2; exit 2; }
  if [ ! -f "$work/project/agent-summary.md" ]; then
    echo "The run did not write agent-summary.md. See $dir/*.out." >&2
    exit 2
  fi
  cp "$work/project/agent-summary.md" "$dir/agent-summary.md"
  awk '
    function stripped() {
      line = $0
      gsub(/[*_`]/, "", line)
      sub(/^[ \t>-]+/, "", line)
      return line
    }
    { s = stripped() }
    !on && (index(s, "Project in 30 seconds") == 1 || index(s, "Product:") == 1) { on=1 }
    on { print }
    on && index(s, "Code pointers:") == 1 { exit }
  ' "$dir/agent-summary.md" >"$dir/explore.md"
  awk '/^## Slice board/{on=1} on && /^## / && !/^## Slice board/{exit} on' "$dir/agent-summary.md" >"$dir/board.md"
  printf 'Label: %s\nDate: %s\nKit commit: %s\nCase: cases/returns\n' \
    "$label" "$(date '+%Y-%m-%d %H:%M %Z')" "$(git -C "$kit" rev-parse HEAD)" >"$dir/run-info.md"
else
  if [ -z "$dir" ] || [ ! -f "$dir/agent-summary.md" ]; then
    echo "Usage: run-plan-eval.sh --score DIR [--label TEXT] [--stand-in-comparison FILE]" >&2
    echo "DIR needs agent-summary.md." >&2
    exit 2
  fi
  [ -n "$label" ] || { echo "Score mode needs --label so the result says what produced it." >&2; exit 2; }
  if [ ! -f "$dir/explore.md" ]; then
    awk '
      function stripped() {
        line = $0
        gsub(/[*_`]/, "", line)
        sub(/^[ \t>-]+/, "", line)
        return line
      }
      { s = stripped() }
      !on && (index(s, "Project in 30 seconds") == 1 || index(s, "Product:") == 1) { on=1 }
      on { print }
      on && index(s, "Code pointers:") == 1 { exit }
    ' "$dir/agent-summary.md" >"$dir/explore.md"
  fi
  if [ ! -f "$dir/board.md" ]; then
    awk '/^## Slice board/{on=1} on && /^## / && !/^## Slice board/{exit} on' "$dir/agent-summary.md" >"$dir/board.md"
  fi
fi

out="$dir/results.md"
fail=0
{
  echo "# Plan eval results: Returns (golden case)"
  echo
  echo "Source: $label"
  echo "Scored: $(date '+%Y-%m-%d %H:%M %Z')"
  echo
  echo "## Shape gate, Explore"
  sh "$here/check-shape.sh" explore "$dir/agent-summary.md" || fail=1
  echo
  echo "## Shape gate, Plan"
  sh "$here/check-shape.sh" plan "$dir/agent-summary.md" || fail=1
  echo
  echo "## Shape gate, Trail"
  if [ -f "$dir/agent-summary.md" ]; then
    sh "$here/check-shape.sh" trail "$dir/agent-summary.md" || fail=1
  else
    echo "FAIL T1 The Need your decision section uses Blocker, Clarification questions, and Assumptions to confirm, in that order (agent-summary.md missing)"
    fail=1
  fi
  echo
  echo "## Comparison with the approved baseline"
  if [ ! -f "$here/golden/approved/explore.md" ] || [ ! -f "$here/golden/approved/board.md" ]; then
    echo "No approved baseline yet. Only the shape gate was run."
    echo "Review 10x/evals/golden/candidate/ and run sh 10x/evals/approve-baseline.sh when you accept it."
  else
    if [ -n "$standin_comp" ]; then
      sh "$here/compare-to-baseline.sh" --stand-in "$dir" "$standin_comp"
    else
      sh "$here/compare-to-baseline.sh" "$dir"
    fi
    cmp_exit=$?
    if [ $cmp_exit -eq 1 ]; then
      fail=1
    elif [ $cmp_exit -ne 0 ]; then
      echo "Comparison could not run (exit $cmp_exit)."
      fail=1
    fi
  fi
  echo
  if [ $fail -eq 0 ]; then echo "Overall: PASS"; else echo "Overall: FAIL"; fi
} >"$out"
cat "$out"
echo
echo "Saved: $out"
exit $fail
