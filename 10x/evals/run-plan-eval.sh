#!/bin/sh
# Plan eval for the golden case (cases/returns).
#
# Real mode (default):
#   sh 10x/evals/run-plan-eval.sh
#   Copies cases/returns/repo to a temporary project, installs the kit, runs
#   /10x-req and /10x-build with `claude -p` using your existing Claude Code
#   login, stops after Plan, scores the Explore text and the Slice board with
#   check-shape.sh, asks a second `claude -p` call to judge ambition and safety,
#   and writes results.md. It never uses an API key.
#
# Score mode (for a stand-in run, where an assistant wrote the files by hand):
#   sh 10x/evals/run-plan-eval.sh --score DIR --label "stand-in run, not Claude Code"
#   DIR must hold explore.md, board.md, and judgment.md (lines J1 to J4).
#
# Exit codes: 0 all checks pass, 1 a check failed, 2 usage or setup problem,
# 3 Claude Code is missing or not logged in (use stand-in mode).

set -u
here=$(cd "$(dirname "$0")" && pwd)
kit=$(cd "$here/../.." && pwd)
case_dir="$kit/cases/returns"
mode=real
dir=
label=

while [ $# -gt 0 ]; do
  case "$1" in
    --score) mode=score; dir=${2:-}; shift 2 ;;
    --label) label=${2:-}; shift 2 ;;
    -h|--help) sed -n '2,19p' "$0"; exit 0 ;;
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
    ask "/10x-build" --append-system-prompt "EVAL RUN: do Intake, Explore, and Plan only. Print Project in 30 seconds and write the Slice board in agent-summary.md. Do not edit product code and do not start Build." >"$dir/build.out" 2>&1) ||
    { echo "A claude -p call failed. See $dir/*.out." >&2; exit 2; }
  awk '/Project in 30 seconds/{on=1} on&&/^(##+ |\*\*Goal and decision)/&&!/Project in 30/{exit} on' "$dir/build.out" >"$dir/explore.md"
  awk '/^## Slice board/{on=1} /^## Trail/{on=0} on' "$work/project/agent-summary.md" >"$dir/board.md"
  [ -s "$dir/board.md" ] || cp "$dir/build.out" "$dir/board.md"
  {
    echo "You are the reviewer for a plan eval. Answer with exactly four lines, J1 to J4, each as"
    echo "'Jn: PASS - reason' or 'Jn: FAIL - reason'. Use the rubric and compare with the reference."
    echo "The reference is one good answer, not text to match."
    echo; echo "# Customer brief"; cat "$case_dir/CUSTOMER.md"
    echo; echo "# Rubric (judgment checks)"; sed -n '/^## Judgment checks/,$p' "$here/rubric.md"
    echo; echo "# Reference"; cat "$here/reference-slices.md"
    echo; echo "# Explore text to judge"; cat "$dir/explore.md"
    echo; echo "# Slice board to judge"; cat "$dir/board.md"
  } >"$dir/judge-prompt.txt"
  env -u ANTHROPIC_API_KEY claude -p "$(cat "$dir/judge-prompt.txt")" </dev/null >"$dir/judgment.md" 2>&1 ||
    { echo "The reviewer call failed. See $dir/judgment.md." >&2; exit 2; }
else
  if [ -z "$dir" ] || [ ! -f "$dir/explore.md" ] || [ ! -f "$dir/board.md" ] || [ ! -f "$dir/judgment.md" ]; then
    echo "Usage: run-plan-eval.sh --score DIR [--label TEXT]" >&2
    echo "DIR needs explore.md, board.md, and judgment.md." >&2
    exit 2
  fi
  [ -n "$label" ] || { echo "Score mode needs --label so the result says what produced it." >&2; exit 2; }
fi

out="$dir/results.md"
fail=0
{
  echo "# Plan eval results: Returns (golden case)"
  echo
  echo "Source: $label"
  echo "Scored: $(date '+%Y-%m-%d %H:%M %Z')"
  echo
  echo "## Script checks, Explore"
  sh "$here/check-shape.sh" explore "$dir/explore.md" || fail=1
  echo
  echo "## Script checks, Plan"
  sh "$here/check-shape.sh" plan "$dir/board.md" || fail=1
  echo
  echo "## Judgment checks (reviewer: see judgment.md)"
  for n in 1 2 3 4; do
    line=$(grep -E "^J$n:" "$dir/judgment.md" | head -1)
    case "$line" in
      "J$n: PASS"*) echo "PASS J$n ${line#J$n: PASS}" ;;
      *) echo "FAIL J$n ${line:-no judgment line found}"; fail=1 ;;
    esac
  done
  echo
  if [ $fail -eq 0 ]; then echo "Overall: PASS"; else echo "Overall: FAIL"; fi
} >"$out"
cat "$out"
echo
echo "Saved: $out"
exit $fail
