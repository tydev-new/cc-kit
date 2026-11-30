#!/usr/bin/env bash
# setup.sh: install cc-kit on a Linux VM.
#
#   wget -qO- https://raw.githubusercontent.com/tydev-new/cc-kit/main/setup.sh | bash
#
# No internet: paste this whole file into the shell instead.
# Safe to re-run. A file that would change is backed up as <file>.bak.<timestamp>.
#
#   bash setup.sh --check
# runs the read-only preflight only (tools, versions, repo, terminal).
#
# Checks nano and tmux with command -v and installs only the ones that are missing.
# If both are already on PATH, the package manager and sudo are not used for them.
#
# Does not write or edit any CLAUDE.md or ~/.claude/cc-kit.md.
# Does not copy the runbook. Does not install or start a timer. Does not start Claude.
# Does not install agents or commands.
# Does not clone the repo or download any other kit file.
# Does not write ~/cc-kit.
#
# Skill text below is copied from skills/*/SKILL.md. That directory is the source of truth.
set -euo pipefail

preflight() (
  set +e
  exec </dev/null
  echo "== tools"
  for t in claude git python3 rg fd fdfind mlr duckdb jq sqlite3 tmux vim vi nano less; do
    if command -v "$t" >/dev/null 2>&1; then printf '  %-8s ok\n' "$t"; else printf '  %-8s MISSING\n' "$t"; fi
  done
  echo "== versions"
  claude --version 2>&1 | head -1
  python3 --version 2>&1
  git --version 2>&1
  if sudo -n true 2>/dev/null; then echo "  sudo: yes"; else echo "  sudo: no (plan on fallbacks)"; fi
  if python3 -c "import pytest" 2>/dev/null; then echo "  pytest: installed"; else echo "  pytest: not installed"; fi
  echo "== repo"
  git status -sb 2>&1 | head -5
  echo "  starting commit: $(git rev-parse --short HEAD 2>&1)"
  git log --oneline -3 2>&1
  ls -1 | head -20
  ls pyproject.toml setup.cfg pytest.ini tox.ini Makefile package.json requirements*.txt 2>/dev/null
  ls -d tests test records 2>/dev/null
  echo "== terminal"
  echo "  cols: $(tput cols 2>/dev/null)  TERM: ${TERM:-unset}  TMUX: ${TMUX:+inside tmux}"
)

if [ "${1:-}" = "--check" ] && [[ $- != *i* ]]; then
  preflight
  exit 0
fi

main() {
  local dest bak cmd name leftover
  local -a need=()

  echo "== nano and tmux"
  for cmd in nano tmux; do
    if command -v "$cmd" >/dev/null 2>&1; then
      echo "found      $cmd ($(command -v "$cmd"))"
    else
      need+=("$cmd")
    fi
  done
  if [ "${#need[@]}" -gt 0 ]; then
    echo "missing    ${need[*]}; installing"
    install_packages "${need[@]}"
    for cmd in "${need[@]}"; do
      if command -v "$cmd" >/dev/null 2>&1; then
        echo "installed  $cmd ($(command -v "$cmd"))"
      else
        echo "FAILED    $cmd is still not on PATH" >&2
        exit 1
      fi
    done
  fi

  echo "== tmux clipboard"
  configure_tmux_clipboard

  echo "== Claude config"
  dest="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
  mkdir -p "$dest/skills"

  # commands/explain.md would register another /explain and clash with skills/explain.
  if [ -e "$dest/commands/explain.md" ]; then
    bak="$dest/commands/explain.md.bak.$(date +%s)"
    mv "$dest/commands/explain.md" "$bak"
    echo "moved aside $dest/commands/explain.md -> $bak"
    echo "           (old command conflicts with ~/.claude/skills/explain/SKILL.md)"
  fi

  install_skills

  # Previous kits installed these. A re-run removes them so / does not list retired commands.
  for name in design-alts design-decide inspect-records; do
    if [ -e "$dest/skills/$name" ]; then
      rm -rf "$dest/skills/$name"
      echo "removed    $dest/skills/$name"
    fi
  done

  # Old paste installs dropped this next to the Claude config. The runbook uses chmod directly.
  if [ -e "$dest/lock-records.sh" ]; then
    rm -f "$dest/lock-records.sh"
    echo "removed    $dest/lock-records.sh"
  fi

  # A kit must not leave its own CLAUDE.md or cc-kit.md in the Claude config.
  # Leave a user or project CLAUDE.md alone.
  if [ -e "$dest/cc-kit.md" ]; then
    rm -f "$dest/cc-kit.md"
    echo "removed    $dest/cc-kit.md"
  fi

  # These agents and commands are not part of the kit. Drop them if an older copy left them.
  for leftover in \
    "$dest/agents/codebase-mapper.md" \
    "$dest/agents/qa-tester.md" \
    "$dest/commands/question.md"
  do
    if [ -e "$leftover" ]; then
      rm -f "$leftover"
      echo "removed    $leftover"
    fi
  done

  echo
  echo "Installed skills under $dest/skills/. Did not install agents or commands."
  echo "Did not modify CLAUDE.md, did not copy the runbook, and did not start a timer or Claude."
  echo "Suggested tmux session (run it yourself; it does not open the runbook):"
  echo "  tmux new-session -s interview \\; split-window -h"

  echo
  preflight

  echo
  echo "cc-kit is ready."
  echo "Start Claude yourself from the project directory."
}

as_root() {
  if [ "$(id -u)" -eq 0 ]; then
    "$@"
  else
    sudo "$@"
  fi
}

can_install_packages() {
  if [ "$(id -u)" -eq 0 ]; then
    return 0
  fi
  if command -v sudo >/dev/null 2>&1 && sudo -n true </dev/null 2>/dev/null; then
    return 0
  fi
  return 1
}

install_packages() {
  local pkgs=("$@")
  [ "${#pkgs[@]}" -eq 0 ] && return 0
  if ! can_install_packages; then
    echo "Not root and no passwordless sudo. Install by hand: ${pkgs[*]}" >&2
    return 1
  fi
  if command -v apt-get >/dev/null 2>&1; then
    as_root env DEBIAN_FRONTEND=noninteractive apt-get update -qq </dev/null
    as_root env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "${pkgs[@]}" </dev/null
  elif command -v dnf >/dev/null 2>&1; then
    as_root dnf install -y -q "${pkgs[@]}" </dev/null
  elif command -v yum >/dev/null 2>&1; then
    as_root yum install -y -q "${pkgs[@]}" </dev/null
  elif command -v apk >/dev/null 2>&1; then
    as_root apk add --no-cache "${pkgs[@]}" </dev/null
  else
    echo "No apt-get, dnf, yum, or apk found. Install by hand: ${pkgs[*]}" >&2
    return 1
  fi
}

configure_tmux_clipboard() {
  local f="$HOME/.tmux.conf"
  local begin="# BEGIN cc-kit tmux"
  local end="# END cc-kit tmux"
  local need_mouse=1 need_clip=1 block

  if [ -f "$f" ] && grep -qF "$begin" "$f"; then
    echo "unchanged  $f (cc-kit block already present)"
    return 0
  fi
  if [ -f "$f" ]; then
    if grep -Eq '^[[:space:]]*set[[:space:]]+-g[[:space:]]+mouse[[:space:]]+on[[:space:]]*(#.*)?$' "$f"; then
      need_mouse=0
    fi
    if grep -Eq '^[[:space:]]*set[[:space:]]+-s[[:space:]]+set-clipboard[[:space:]]+on[[:space:]]*(#.*)?$' "$f"; then
      need_clip=0
    fi
    if [ "$need_mouse" -eq 0 ] && [ "$need_clip" -eq 0 ]; then
      echo "unchanged  $f (mouse and set-clipboard already set)"
      return 0
    fi
  fi

  if [ ! -e "$f" ]; then
    cat > "$f" <<'EOF'
# cc-kit: mouse select and OSC 52 clipboard for a remote SSH session with no display.
# If the terminal blocks OSC 52, hold Shift and drag to use the local terminal's selection.
set -g mouse on
set -s set-clipboard on
set -g history-limit 50000
EOF
    echo "wrote      $f"
    return 0
  fi

  block="$begin"$'\n'
  if [ "$need_mouse" -eq 1 ]; then
    block+="set -g mouse on"$'\n'
  fi
  if [ "$need_clip" -eq 1 ]; then
    block+="set -s set-clipboard on"$'\n'
  fi
  block+="$end"$'\n'
  if [ -s "$f" ] && [ "$(tail -c 1 "$f" | wc -l)" -eq 0 ]; then
    printf '\n' >> "$f"
  fi
  printf '\n%s' "$block" >> "$f"
  echo "updated    $f"
}

install_text() { # $1 = destination; body on stdin
  local to="$1" tmp
  mkdir -p "$(dirname "$to")"
  tmp="$(mktemp)"
  cat > "$tmp"
  if [ -e "$to" ]; then
    if cmp -s "$tmp" "$to"; then
      echo "unchanged  $to"
      rm -f "$tmp"
      return 0
    fi
    cp "$to" "$to.bak.$(date +%s)"
    echo "backed up  $to"
  fi
  mv "$tmp" "$to"
  echo "installed  $to"
}

install_skills() {
  install_text "$dest/skills/explore-overview/SKILL.md" <<'CCKIT_SKILL_explore-overview'
---
name: explore-overview
description: Thin project overview for a live build, ending with 2 or 3 candidate slices and a recommendation.
argument-hint: [customer request]
disable-model-invocation: true
---

Do not edit any code except writing the overview file at the end.

Use the Explore subagent if helpful, with thoroughness quick. Keep this pass thin. Do not inventory every data structure or map unused packages.

The customer request: $ARGUMENTS

Give a short project overview:
- What the project does
- A plain ASCII block diagram of the main pieces, readable in a terminal on a dark background. No Mermaid, no color.
- Where any customer brief, sample data, or extracted records live
- A short profile of those records: shape, and any bad or surprising cases (missing fields, wrong types, duplicates, empty or truncated files), with one concrete example each. If you cannot inspect them, say so.
- Ground truth: any historical decisions, labels, or expected outputs in the records, such as a past decisions file. Name the file and field. If there are none, say so, and plan to hand-label 5 cases as draft truth.
- Input and output data and formats on the main path only
- How to run the existing tests: the exact command, where the tests live, and where you found that (the project's CLAUDE.md, README, package.json, Makefile, CI, or similar). If you cannot find a command, say so. Do not run the full suite in this pass.
- A short constraints list: tools, data, and stated must-nots already visible in the brief or repo. Cite where you found each one. Do not invent constraints.

Then give 2 or 3 candidate slices for the customer request. Each must be buildable in about 20 minutes and demoable on the real records. Present them as a table:

Slice | Value | Effort | Risk | Approach | Files

Approach is the step per task: plain code, one model call, an agent loop, or more than one agent.

For each candidate slice, state the decision it makes and which wrong answer costs more, for example a wrong approval or a wrong denial. Take it from the brief, or say it is unknown.

For each candidate slice, list its tasks.
For each task, use the lowest step that does the job on the real records.
Plain code first.
A single model call if plain code cannot.
An agent loop only if one call is still not enough.
More than one agent only if a single agent cannot do it: the subtasks are truly independent and can run in parallel, or one context cannot hold the work. Name the reason.
Give one reason why the lower step falls short.

Recommend one, say why, and say what would change your pick. Do not choose for me.

Cite a file path for every claim. If you cannot find something, say so. Do not invent files, types, or fields.

When you have the findings, write the overview and the candidate slices to notes/project-overview.md and stop. Don't edit anything else.
CCKIT_SKILL_explore-overview

  install_text "$dest/skills/explore-slice/SKILL.md" <<'CCKIT_SKILL_explore-slice'
---
name: explore-slice
description: Map only the code and I/O for the chosen slice, then write the map and up to 4 interviewer questions to a file.
argument-hint: [chosen slice]
disable-model-invocation: true
---

Do not edit any code except writing the map file at the end.

Use the Explore subagent if helpful, with thoroughness medium. Scope: only the code needed for: $ARGUMENTS
Skip unrelated packages. If notes/project-overview.md exists, use it as context and do not repeat the overview.

Give a short map of that slice:
- What this slice does and which files matter
- Input and output data and formats for this slice
- Existing tests that already touch this slice, with file paths. If there are none, say so.
- One plain ASCII flow diagram of the path, readable in a terminal on a dark background. No Mermaid, no color.

If a task needs a model, confirm model access.
The SDK is installed.
The API key is present in the environment. Never print it.
One tiny call works. Note the result.

Cite a file path for every claim. If you cannot find something, say so. Do not invent files, types, or fields.

Then add up to 4 questions for the interviewer, best first, only ones whose answer would change the slice, the files, the I/O, or the checks. These are feature-detail questions. Do not ask whether a hard constraint is missing; that was already asked when the slice was picked. Do not treat unanswered questions as facts.

When you have the findings, write the map and the questions to notes/feature-map.md and stop. Don't edit anything else.
CCKIT_SKILL_explore-slice

  install_text "$dest/skills/design-plan/SKILL.md" <<'CCKIT_SKILL_design-plan'
---
name: design-plan
description: Compare two ways to build the slice, pick with the checks in order, and write a one-screen plan.
argument-hint: [chosen slice]
disable-model-invocation: true
---

You are in plan mode. Do not edit source. Use notes/project-overview.md and notes/feature-map.md if they exist, including the constraints list and any interviewer answers in this conversation. Treat those as given and do not re-ask them.

The slice: $ARGUMENTS

1. Approaches. Give 2 ways to build this slice, 2 or 3 lines each.
Say the approach, its main tradeoff, and when it would be wrong.
Keep the per-task split from Explore.
Each task is plain code, one model call, or an agent loop.
More than one agent only if a single agent cannot do it: the subtasks are truly independent and can run in parallel, or one context cannot hold the work. Name the reason.
Give one reason the lower step falls short.

2. Pick, using these checks in order:
- Solves the problem: does it fix the customer's actual problem in the request, on the real records? Drop any that don't.
- Respects the constraints: each confirmed constraint, or the conflict.
- Simplest: among what's left, the lowest step per task, fewer new pieces, reuses what exists.
Say the pick and why in one line.

3. The plan:
- What we build, and what we deliberately do not
- Files to touch
- Input and output data and formats
- The decision the slice makes and its costly error, from the overview
- For each task that uses a model, name where the call is
- Name its output schema and how it is checked
- Name its fallback on bad output, failure, or timeout
- Cap its cost, time, and steps. Read-only tools for an agent.
- New checks: 1 to 3. Exact command and expected result. The score check is one of them.
- The score check is the slice's one eval, for every slice, model or not. It is a small script or test in the repo that runs the slice over the real records, or the labeled subset, and prints agreement with ground truth, for example 9 of 10 agree.
- Keep the score check small: under about 20 lines and at most 10 labeled cases. If no ground truth exists, use 5 hand-labeled cases and call them draft truth.
- Tie the pass bar to the costly error, for example zero wrong approvals and at most 1 wrong denial.
- Include some bad or surprising records in the cases, not only easy ones.
- Check end to end. Add a per-step check only when the slice really chains steps, such as parse, decide, act. Keep the total within the 1 to 3. Judge a decision step on the input it was given.
- If a task uses a model, keep unit tests with the model and tools faked. The score check runs against the live model.
- For an agent, the score check also checks the path: tools called, within caps, stopped cleanly.
- For more than one agent, the score check also checks the handoffs between agents and caps across the whole run.
- Existing tests and baseline failures
- Risks and unknowns
If a model task cannot name its guardrails, use the lower step if it still solves the problem; otherwise shrink the slice.

If one question is still open and the answer would change the plan, list it with a default: "Open: X. Assuming Y." Do not ask the interviewer yourself. Wait; the user will decide whether to ask.

Use plain ASCII diagrams only if they help, readable in a terminal on a dark background. No Mermaid, no color.
Cite a file path for every claim. If you cannot find something, say so. Do not invent files, types, or fields.

Keep it to one screen. Stop when the plan is written and wait for approval. Do not start implementation.
CCKIT_SKILL_design-plan

  install_text "$dest/skills/build-slice/SKILL.md" <<'CCKIT_SKILL_build-slice'
---
name: build-slice
description: Implement only the approved plan and verify it with the agreed checks, committing after the first passing check and at the end.
argument-hint: [optional plan note]
disable-model-invocation: true
---

Implement only the approved plan. If a plan file or verification section is in this conversation or at $ARGUMENTS, follow that. Do not add features, expand scope, or make unrelated cleanups or refactors. Do not edit extracted records or sample data unless the plan says to. If the plan must change, stop and ask first.

The agreed verification section is the definition of done.

First, write a short test map (which test proves each check) to notes/verify-results.md, before any tests or feature code:
- Each agreed check: the exact test or command, the input, and the expected result
- The existing tests you will run as a baseline
The score check from the plan is the slice's one eval. Every slice gets it, model or not.
Write it as a small script or test in the repo, following the project's conventions, and commit it with the slice so it can be rerun live in the demo. notes/ is not committed.
Keep the score check small: under about 20 lines and at most 10 labeled cases. If no ground truth exists, use 5 hand-labeled cases and call them draft truth.
Record its exact command and the score in notes/verify-results.md.
Use the pass bar in the plan. It is tied to the costly error, for example zero wrong approvals and at most 1 wrong denial.
Use some bad or surprising records as cases, not only easy ones.
New checks stay at 1 to 3, and the score check is one of them.
Check end to end. Add a per-step check only when the slice really chains steps, such as parse, decide, act. Keep the total within the 1 to 3. Judge a decision step on the input it was given, even if that input was wrong.
If the slice calls a model, unit tests still fake the model and the tools so they stay fast and repeatable. The score check runs against the live model.
For an agent, the score check also checks the path: which tools it called, that it stayed within the step and cost caps, and that it stopped cleanly.
For more than one agent, the score check also checks the handoffs between agents and caps across the whole run.
One short retry still applies.
If a check has no covering test or command, say so and stop. Do not add tests beyond the agreed checks.

Do not wait for approval of the mapping. Continue immediately:
1. Run the baseline tests named in the plan and record the results. Record tests that already fail; do not fix them unless they block this slice.
2. Write the new checks from the mapping before the feature works. Where there is a test framework, add tests that fail now. Otherwise use the agreed command and expected output. Do not change a check just to make it pass.
3. Implement the slice.
4. As soon as the first agreed check passes, commit only the files you changed, with a message that names this slice. If this commit also includes tests for later checks, and those tests still fail, say so in the commit message.
5. Finish the slice until all agreed checks pass, then re-run the baseline tests and all checks.
6. Update notes/verify-results.md with evidence for each check: the test or command, the result, and whether it really covers the check. Note any check still not covered. If something fails, say what failed and stop after one short retry. Do not weaken tests or skip checks.
   If the score check misses, list the failing cases in notes/verify-results.md, name the step that caused each, and say whether it changes the final decision. Use the one short retry only on those that do, and only within scope.
7. Commit again with a message that names this slice. Then add a short Next note at the end of notes/verify-results.md: the build is done, and the user should follow the interview runbook. Do not run /diff or /code-review yourself.

If the user says the mapping is wrong, stop, fix the mapping, and redo only the affected tests and code.
Cite file paths for the changes. Do not invent files, types, or fields.
Stop when the verification section is met and the Next note is written, or when you are blocked.
CCKIT_SKILL_build-slice

  install_text "$dest/skills/explain/SKILL.md" <<'CCKIT_SKILL_explain'
---
name: explain
description: Draft a one-screen speaking outline of what was built and why, for the 10-minute explanation.
argument-hint: [optional focus]
disable-model-invocation: true
---

Do not edit any code except writing the outline file at the end. Do not present to the interviewer. Do not send, copy, or upload anything off this machine.

Write a one-screen speaking outline I can talk from, not a script to read verbatim.

Use these sources, and say when one is missing:
- This conversation: interviewer Q&A, decisions, and alternatives already discussed
- The Explore notes: notes/project-overview.md (including the candidate slices) and notes/feature-map.md
- The approved plan, including the approaches compared and the verification section. Look in this conversation and under ~/.claude/plans/.
- notes/verify-results.md
- The actual change: run git status, git log --oneline -5, and git diff against the starting commit recorded in Setup (the git rev-parse --short HEAD value from the start of the session). If that commit was not recorded, use the commit before this slice's first commit. List untracked files that are part of the change. Do not git add or commit.

If the user passed a focus, use it only to tighten the outline: $ARGUMENTS

The outline, in this order:
1. The need, and the slice I chose (judgement)
2. Why that was the best thing to build in 40 minutes: the candidate slices I rejected and why, and any interviewer answers that changed the choice
3. What I built, with evidence from the diff and notes/verify-results.md, plus a short demo command I can run. State the score from the score check and the result on the costly error.
4. Risks and tradeoffs of this implementation (design sense), including anything unverified
5. What I would do next, in priority order
If more than one agent was considered and not built, say why, and list it as a next step.
Next steps include the production loop: what to log, which outputs to sample for human review, how corrections become new cases for the score check, and moving to a cheaper model only if the score check still passes.

If the slice uses a model, the risks cover wrong or made-up answers, cost and latency per call, prompt injection from the records, and how a person catches a bad answer.
For an agent, also wrong tool choices and runaway loops.

Then list 3 to 5 hard "why not X?" questions an interviewer is likely to ask, each with a short, honest answer grounded in the code, the plan, or the conversation.
Always include "How would you know if this broke?"
If the slice uses a model or an agent, include "why not one step lower?"

Flag any claim that the diff, a test, a command output, a notes file, or a clear exchange in this conversation does not support. Do not invent files, types, fields, answers, or results.

Use plain language, and plain ASCII if a diagram helps, readable in a terminal on a dark background. No Mermaid, no color.

Write the outline to notes/explain.md and stop. Don't edit anything else.
CCKIT_SKILL_explain
}

main
