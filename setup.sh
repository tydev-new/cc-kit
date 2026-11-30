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

Time budget: 3 minutes of working time. At the start, run `date +%s` and keep that epoch. Before each later step, run `date +%s` again. Elapsed minutes are (now - start) / 60. This pass reads only the brief, the README, the main code path, and samples of the record files (a few rows or records from each file, not the full file).

Steps, in order. Check the clock before each step after the first:
1. Read the brief.
2. Read the README.
3. Read the main code path.
4. Sample the record files. Do not read a record file through to the end.
5. Write the card and the detail.

When 3 minutes are used and a step is still left, stop. Ask once, in one line, and do not ask again: 'Overview budget used (3 min). Still left: <the unfinished step>. Continue 3 more minutes, or wrap up now?' If the user says no, or when those 3 extra minutes are gone, write what you have. Mark the notes file, and any section you did not finish, with the words not finished. Do not invent the missing parts.

The customer request: $ARGUMENTS

The chat reply and notes/project-overview.md are the same text. Both start with the summary card. Next, a line whose only characters are three hyphens. Then the detail. Do not put anything before the card, and do not add a second summary after it. The detail below the divider is the backup. Leave it complete.

Summary card. A reader should understand it in about 60 seconds. Use complete, plain sentences. No fragments. No "label: value" shorthand. No arrows. No tables. No diagrams. Wrap near 100 columns. The card is about 15 to 25 lines, counting headings and the blank lines between sections. The divider is not part of that count.

Each section is a fixed bold heading alone on its line, then one short paragraph. Put a blank line between sections. Do not drop a heading. Keep each paragraph to one or two sentences and at most two lines. If the card would pass 25 lines, shorten the sentences.

Every section ends with its source in parentheses, as the last words of the paragraph. Use one of these and no other ending:
- File paths the sentences came from, for example (`CUSTOMER.md`, `records/past_decisions.csv`, `priorauth/engine.py`).
- (Our recommendation, based on the sections above)
- (Inference, not stated in any file)
- (Not answered in any file)
Cite paths when a file states it. Use the recommendation ending only when the section is our pick. Use the inference ending when we concluded it and no file states it. Use the last ending when nothing answers it. Do not stack two endings. If the only source is this conversation and no file contains it, use the inference ending. Do not invent a file path.

Numbers come before the explanation. Write "9 of 10 labeled cases agree, so the pass bar holds." Do not write "Agreement: 9/10 -> pass."

Only the 3 data problems that change the build go in the card. A problem changes the build when it would change the slice, the files, or the checks. If more than three would, keep the three with the biggest effect. Every other bad or surprising case stays in the detail. Lead with the count, then say why it changes the build.

The score check is the slice's one eval, for every slice. It runs the slice on the real records, or the labeled subset, and prints agreement with ground truth. The pass bar is tied to the costly error, the wrong answer that costs more. Never invent a score. The ladder, the pick checks, the score check model, and ASCII-only diagrams stay in the detail, in the wording below. Do not rewrite them.

The lines under the headings below are instructions. Do not copy them into the card.

**Customer**
Who they are and what they asked for.

**What's the issue**
The problem in their operation, as stated.

**Our goal**
The outcome this build is for.

**What the code does today**
What the program does on the main path. Name the entry point in the sentence.

**Data problems that change the build**
At most three problems that change the build, numbers first. If none change the build, say that and cite what you inspected. If you could not inspect the records, say so.

**Ground truth**
Historical decisions, labels, or expected outputs, with the file and field. If no file states one, say so, and say the draft is 5 hand-labeled cases.

**What we'll build first**
The one slice you recommend, the costly error, and the score check with its pass bar. Phrase it as a recommendation. End with (Our recommendation, based on the sections above).

**Additional questions for the customer**
Questions whose answers would change the slice, as complete sentences. If none, say so.

Detail, below the divider. Write the overview this skill asks for, in full. Do not drop it, shorten it, or move it into the card. The ladder and any ASCII diagram stay here.

Give a short project overview:
- What the project does
- A plain ASCII block diagram of the main pieces, readable in a terminal on a dark background. No Mermaid, no color.
- Where any customer brief, sample data, or extracted records live
- A short profile of those records: shape, and any bad or surprising cases (missing fields, wrong types, duplicates, empty or truncated files), with one concrete example each. If you cannot inspect them, say so.
- Ground truth: any historical decisions, labels, or expected outputs in the records, such as a past decisions file. Name the file and field. If there are none, say so, and plan to hand-label 5 cases as draft truth.
- Input and output data and formats on the main path only
- How to run the existing tests: the exact command, where the tests live, and where you found that (the project's CLAUDE.md, README, package.json, Makefile, CI, or similar). If you cannot find a command, say so. Do not run the full suite in this pass.
- A short constraints list: tools, data, and stated must-nots already visible in the brief or repo. Cite where you found each one. Do not invent constraints.

Then give 2 or 3 candidate slices for the customer request. Each must be buildable in the 11 minute build and demoable on the real records. Present them as a table:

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

When you have the findings, write the card, the divider, and the detail (the overview and the candidate slices) to notes/project-overview.md, use that same text as the chat reply, and stop. Don't edit anything else.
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

Time budget: 2 minutes of working time. At the start, run `date +%s` and keep that epoch. Before each later step, run `date +%s` again. Elapsed minutes are (now - start) / 60.

Steps, in order. Check the clock before each step after the first:
1. Read notes/project-overview.md.
2. Read only the code and tests this slice needs.
3. If a task needs a model, confirm model access.
4. Write the card and the detail.

When 2 minutes are used and a step is still left, stop. Ask once, in one line, and do not ask again: 'Slice budget used (2 min). Still left: <the unfinished step>. Continue 3 more minutes, or wrap up now?' If the user says no, or when those 3 extra minutes are gone, write what you have. Mark the notes file, and any section you did not finish, with the words not finished. Do not invent the missing parts.

The chat reply and notes/feature-map.md are the same text. Both start with the summary card. Next, a line whose only characters are three hyphens. Then the detail. Do not put anything before the card, and do not add a second summary after it. The detail below the divider is the backup. Leave it complete.

Summary card. A reader should understand it in about 60 seconds. Use complete, plain sentences. No fragments. No "label: value" shorthand. No arrows. No tables. No diagrams. Wrap near 100 columns. The card is about 15 to 25 lines, counting headings and the blank lines between sections. The divider is not part of that count.

Each section is a fixed bold heading alone on its line, then one short paragraph. Put a blank line between sections. Do not drop a heading. Keep each paragraph to one or two sentences and at most two lines. If the card would pass 25 lines, shorten the sentences.

Every section ends with its source in parentheses, as the last words of the paragraph. Use one of these and no other ending:
- File paths the sentences came from, for example (`CUSTOMER.md`, `records/past_decisions.csv`, `priorauth/engine.py`).
- (Our recommendation, based on the sections above)
- (Inference, not stated in any file)
- (Not answered in any file)
Cite paths when a file states it. Use the recommendation ending only when the section is our pick. Use the inference ending when we concluded it and no file states it. Use the last ending when nothing answers it. Do not stack two endings. If the only source is this conversation and no file contains it, use the inference ending. Do not invent a file path.

Numbers come before the explanation. Write "9 of 10 labeled cases agree, so the pass bar holds." Do not write "Agreement: 9/10 -> pass."

Only the 3 data problems that change the build go in the card. A problem changes the build when it would change the slice, the files, or the checks. If more than three would, keep the three with the biggest effect. Every other bad or surprising case stays in the detail. Lead with the count, then say why it changes the build.

The score check is the slice's one eval, for every slice. It runs the slice on the real records, or the labeled subset, and prints agreement with ground truth. The pass bar is tied to the costly error, the wrong answer that costs more. Never invent a score. The ladder, the pick checks, the score check model, and ASCII-only diagrams stay in the detail, in the wording below. Do not rewrite them.

The lines under the headings below are instructions. Do not copy them into the card.

**The slice**
What we are mapping in this pass, in sentences.

**What's the issue for this slice**
The part of the customer's problem this slice takes on.

**Our goal**
What done looks like for this slice.

**What the code does today here**
The path through the files that matter, in sentences. No diagram in the card.

**Data problems that matter**
At most three problems that change this slice, numbers first. The rest stay in the detail.

**How we'll check it**
The score check and the pass bar, numbers first. If you are proposing them, end with the recommendation ending. If a file already states them, cite it.

**Open questions**
The feature-detail questions as complete sentences, best first, at most four. If none, say so.

Detail, below the divider. Write the map this skill asks for, in full. Do not drop it, shorten it, or move it into the card. Any ASCII diagram stays here.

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

When you have the findings, write the card, the divider, and the detail (the map and the questions) to notes/feature-map.md, use that same text as the chat reply, and stop. Don't edit anything else.
CCKIT_SKILL_explore-slice

  install_text "$dest/skills/design-plan/SKILL.md" <<'CCKIT_SKILL_design-plan'
---
name: design-plan
description: Compare two ways to build the slice, pick with the checks in order, and write a one-screen plan. After approval, save it to notes/plan.md.
argument-hint: [chosen slice]
disable-model-invocation: true
---

You are in plan mode while you draft. Do not edit source, and do not write notes/plan.md yet. Plan mode cannot write files. Use notes/project-overview.md and notes/feature-map.md if they exist, including the constraints list and any interviewer answers in this conversation. Treat those as given and do not re-ask them.

Time budget: 2 minutes of working time. At the start, run `date +%s` and keep that epoch. Before each later step, run `date +%s` again. Elapsed minutes are (now - start) / 60. Time spent waiting for the user does not count. When you stop to wait, record the epoch, and when you resume, subtract that wait from the elapsed time.

Steps, in order. Check the clock before each step after the first:
1. Read the explore notes.
2. Compare two approaches and pick.
3. Write the card and the detail, and show them.
4. Wait for approval. This wait does not count.
5. Write notes/plan.md.

When 2 minutes of working time are used and a step is still left, stop. Ask once, in one line, and do not ask again: 'Plan budget used (2 min). Still left: <the unfinished step>. Continue 3 more minutes, or wrap up now?' If the user says no, or when those 3 extra minutes are gone, write what you have. If they have approved, notes/plan.md still gets written, and it is marked not finished where the plan is thin. Do not invent the missing parts. Do not start implementation.

The slice: $ARGUMENTS

The chat reply starts with the summary card. Next, a line whose only characters are three hyphens. Then the detail. Do not put anything before the card, and do not add a second summary after it. The detail below the divider is the backup. Leave it complete. notes/plan.md is written only after approval, and it is that same approved text.

Summary card. A reader should understand it in about 60 seconds. Use complete, plain sentences. No fragments. No "label: value" shorthand. No arrows. No tables. No diagrams. Wrap near 100 columns. The card is about 15 to 25 lines, counting headings and the blank lines between sections. The divider is not part of that count. The one-screen limit applies to the detail under the divider. The card is not part of that screen.

Each section is a fixed bold heading alone on its line, then one short paragraph. Put a blank line between sections. Do not drop a heading. Keep each paragraph to one or two sentences and at most two lines. If the card would pass 25 lines, shorten the sentences.

Every section ends with its source in parentheses, as the last words of the paragraph. Use one of these and no other ending:
- File paths the sentences came from, for example (`CUSTOMER.md`, `records/past_decisions.csv`, `priorauth/engine.py`).
- (Our recommendation, based on the sections above)
- (Inference, not stated in any file)
- (Not answered in any file)
Cite paths when a file states it. Use the recommendation ending only when the section is our pick. Use the inference ending when we concluded it and no file states it. Use the last ending when nothing answers it. Do not stack two endings. If the only source is this conversation and no file contains it, use the inference ending. Do not invent a file path.

Numbers come before the explanation. Write "9 of 10 labeled cases agree, so the pass bar holds." Do not write "Agreement: 9/10 -> pass."

Only the 3 data problems that change the build go in the card. A problem changes the build when it would change the slice, the files, or the checks. If more than three would, keep the three with the biggest effect. Every other bad or surprising case stays in the detail. Lead with the count, then say why it changes the build.

The score check is the slice's one eval, for every slice. It runs the slice on the real records, or the labeled subset, and prints agreement with ground truth. The pass bar is tied to the costly error, the wrong answer that costs more. Never invent a score. The ladder, the pick checks, the score check model, and ASCII-only diagrams stay in the detail, in the wording below. Do not rewrite them.

The lines under the headings below are instructions. Do not copy them into the card.

**Customer and goal**
Who the customer is and the outcome this plan serves.

**The plan in one paragraph**
What we will build and what we will not, in one paragraph. End with the recommendation ending.

**Approach and why not one step lower**
The pick, and the one reason the next step down the ladder falls short. End with the recommendation ending.

**Steps**
The tasks in order, each a sentence, and whether it is plain code, one model call, or an agent loop. Put counts and caps before the reason.

**How we'll check it**
The score check and the pass bar, numbers first. Tie the bar to the costly error.

**Risks**
The risks that could make the score check fail.

**Open questions**
The open question and its default, as complete sentences, or say there is none.

Detail, below the divider. Write the plan this skill asks for, in full. Do not drop it, shorten it, or move it into the card. The ladder, the pick checks, the score check model, and any ASCII diagram stay here.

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

Keep it to one screen. Show the plan and wait for approval. Do not start implementation.

When the user approves the plan, or exits plan mode with the plan accepted, write the approved plan to notes/plan.md and then stop. The file starts with the summary card, then a line whose only characters are three hyphens, then the detail. If the approval changes a line, the file has that change. The last chat reply is that same text. Do not start implementation.
CCKIT_SKILL_design-plan

  install_text "$dest/skills/build-slice/SKILL.md" <<'CCKIT_SKILL_build-slice'
---
name: build-slice
description: Implement the approved plan in notes/plan.md and verify it with the agreed checks, committing after the first passing check and at the end.
argument-hint: [optional plan path]
disable-model-invocation: true
---

Implement only the approved plan. Read notes/plan.md by default. If $ARGUMENTS is a path to a file, read that file instead. If $ARGUMENTS is not a path, keep notes/plan.md and treat the argument as a note on the plan. Follow the verification section in the plan, and any verification section in this conversation. Do not add features, expand scope, or make unrelated cleanups or refactors. Do not edit extracted records or sample data unless the plan says to. If the plan must change, stop and ask first. If notes/plan.md is missing and no path was given, say so and stop.

The agreed verification section is the definition of done.

Time budget: 11 minutes of working time. At the start, run `date +%s` and keep that epoch. Before each later step, run `date +%s` again. Elapsed minutes are (now - start) / 60. Time spent waiting for the user does not count. When you stop to wait, record the epoch, and when you resume, subtract that wait from the elapsed time.

At 9 minutes, stop adding features and go straight to the tests and the score check, even if the slice is incomplete.

Steps, in order. Check the clock before each step after the first:
1. Read the plan.
2. Write the test map.
3. Run the baseline tests.
4. Write the new checks.
5. Implement the slice, until the 9 minute mark.
6. Run the tests and the score check, record the numbers, and commit.

When 11 minutes are used and a step is still left, stop. Ask once, in one line, and do not ask again: 'Build budget used (11 min). Still left: <the unfinished step>. Continue 3 more minutes, or wrap up now?' If the user says no, or when those 3 extra minutes are gone, write what you have. Mark notes/verify-results.md, and any section you did not finish, with the words not finished. Do not invent a score. Do not say the build is done.

The chat reply and notes/verify-results.md are the same text. Both start with the summary card. Next, a line whose only characters are three hyphens. Then the detail. Do not put anything before the card. The file has one card above one divider. When you update the file, replace the card. Do not add a second card or a second divider. The detail below the divider is the test map and the evidence. Leave that detail complete.

Summary card. A reader should understand it in about 60 seconds. Use complete, plain sentences. No fragments. No "label: value" shorthand. No arrows. No tables. No diagrams. Wrap near 100 columns. The card is about 15 to 25 lines, counting headings and the blank lines between sections. The divider is not part of that count.

Each section is a fixed bold heading alone on its line, then one short paragraph. Put a blank line between sections. Do not drop a heading. Keep each paragraph to one or two sentences and at most two lines. If the card would pass 25 lines, shorten the sentences.

Every section ends with its source in parentheses, as the last words of the paragraph. Use one of these and no other ending:
- File paths the sentences came from, for example (`CUSTOMER.md`, `records/past_decisions.csv`, `priorauth/engine.py`).
- (Our recommendation, based on the sections above)
- (Inference, not stated in any file)
- (Not answered in any file)
Cite paths when a file states it. Use the recommendation ending only when the section is our pick. Use the inference ending when we concluded it and no file states it. Use the last ending when nothing answers it. Do not stack two endings. If the only source is this conversation and no file contains it, use the inference ending. Do not invent a file path.

Numbers come before the explanation. Write "9 of 10 labeled cases agree, so the pass bar holds." Do not write "Agreement: 9/10 -> pass." Put only numbers a command in this session printed into the card. Never invent a score.

Only the 3 data problems that change the build go in the card. Every other bad or surprising case stays in the detail.

The ladder, the pick checks, the score check model, and ASCII-only diagrams stay in the detail, in the wording below. Do not rewrite them.

The lines under the headings below are instructions. Do not copy them into the card.

**What we built**
The slice that landed, in sentences. On the first write, before implementation, say what the plan will build and that it has not landed yet.

**What changed**
The files, named in sentences. On the first write, say that no files have changed yet.

**Tests and score check result**
The score first, then the pass bar, and only numbers a command printed. If none have run, say the checks have not been run and end with (Not answered in any file).

**What's not done**
What the plan left out, or any check still failing.

**Next step**
The single next action. When the build is done, say the user should follow the interview runbook.

Detail, below the divider. Write the test map and the evidence this skill asks for, in full. Do not drop them or move them into the card.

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
3. Implement the slice. If the clock hits 9 minutes during this step, stop adding features and go straight to the tests and the score check.
4. As soon as the first agreed check passes, commit only the files you changed, with a message that names this slice. If this commit also includes tests for later checks, and those tests still fail, say so in the commit message.
5. Finish the slice until all agreed checks pass, then re-run the baseline tests and all checks.
6. Update notes/verify-results.md with evidence for each check: the test or command, the result, and whether it really covers the check. Note any check still not covered. If something fails, say what failed and stop after one short retry. Do not weaken tests or skip checks.
   If the score check misses, list the failing cases in notes/verify-results.md, name the step that caused each, and say whether it changes the final decision. Use the one short retry only on those that do, and only within scope.
   When you update the file, replace the card so the test section matches that evidence.
7. Commit again with a message that names this slice. Then add a short Next note at the end of notes/verify-results.md: the build is done, and the user should follow the interview runbook. Do not run /diff or /code-review yourself.

If the user says the mapping is wrong, stop, fix the mapping, and redo only the affected tests and code.
Cite file paths for the changes. Do not invent files, types, or fields.
The final chat reply is the card, the divider, and the detail in notes/verify-results.md. When you are blocked, use the same shape and say what blocked you under What's not done.
Stop when the verification section is met and the Next note is written, or when you are blocked.
CCKIT_SKILL_build-slice

  install_text "$dest/skills/explain/SKILL.md" <<'CCKIT_SKILL_explain'
---
name: explain
description: Draft a one-screen speaking outline of what was built and why, for the 11-minute explanation.
argument-hint: [optional focus]
disable-model-invocation: true
---

Do not edit any code except writing the outline file at the end. Do not present to the interviewer. Do not send, copy, or upload anything off this machine.

Time budget: 2 minutes of working time. At the start, run `date +%s` and keep that epoch. Before each later step, run `date +%s` again. Elapsed minutes are (now - start) / 60.

Steps, in order. Check the clock before each step after the first:
1. Read the notes and the diff.
2. Write the card and the outline.

When 2 minutes are used and a step is still left, stop. Ask once, in one line, and do not ask again: 'Explain budget used (2 min). Still left: <the unfinished step>. Continue 3 more minutes, or wrap up now?' If the user says no, or when those 3 extra minutes are gone, write what you have. Mark notes/explain.md, and any section you did not finish, with the words not finished. Do not invent the missing parts.

Write a one-screen speaking outline I can talk from, not a script to read verbatim. The one-screen limit applies to the detail under the divider. The card is the part a reader can take in about 60 seconds, and it is not part of that screen.

Use these sources, and say when one is missing:
- This conversation: interviewer Q&A, decisions, and alternatives already discussed
- The Explore notes: notes/project-overview.md (including the candidate slices) and notes/feature-map.md
- The approved plan in notes/plan.md, including the approaches compared and the verification section. Also look in this conversation and under ~/.claude/plans/. Say when notes/plan.md is missing.
- notes/verify-results.md
- The actual change: run git status, git log --oneline -5, and git diff against the starting commit recorded in Setup (the git rev-parse --short HEAD value from the start of the session). If that commit was not recorded, use the commit before this slice's first commit. List untracked files that are part of the change. Do not git add or commit.

If the user passed a focus, use it only to tighten the outline: $ARGUMENTS

The chat reply and notes/explain.md are the same text. Both start with the summary card. Next, a line whose only characters are three hyphens. Then the detail. Do not put anything before the card, and do not add a second summary after it. The detail below the divider is the backup. Leave it complete. The card follows the same rule as the detail: do not invent files, types, fields, answers, or results.

Summary card. A reader should understand it in about 60 seconds. Use complete, plain sentences. No fragments. No "label: value" shorthand. No arrows. No tables. No diagrams. Wrap near 100 columns. The card is about 15 to 25 lines, counting headings and the blank lines between sections. The divider is not part of that count.

Each section is a fixed bold heading alone on its line, then one short paragraph. Put a blank line between sections. Do not drop a heading. Keep each paragraph to one or two sentences and at most two lines. If the card would pass 25 lines, shorten the sentences.

Every section ends with its source in parentheses, as the last words of the paragraph. Use one of these and no other ending:
- File paths the sentences came from, for example (`CUSTOMER.md`, `records/past_decisions.csv`, `priorauth/engine.py`).
- (Our recommendation, based on the sections above)
- (Inference, not stated in any file)
- (Not answered in any file)
Cite paths when a file states it. Use the recommendation ending only when the section is our pick. Use the inference ending when we concluded it and no file states it. Use the last ending when nothing answers it. Do not stack two endings. If the only source is this conversation and no file contains it, use the inference ending. Do not invent a file path.

Numbers come before the explanation. Write "9 of 10 labeled cases agree, so the pass bar holds." Do not write "Agreement: 9/10 -> pass." The score in the card is a number recorded in notes/verify-results.md or printed by a command in this session. Never invent a score.

Only the 3 data problems that change the build go in the card. Every other bad or surprising case stays in the detail.

The ladder, the pick checks, the score check model, and ASCII-only diagrams stay in the detail, in the wording below. Do not rewrite them.

The lines under the headings below are instructions. Do not copy them into the card.

**Customer**
Who they are and what they asked for.

**What was the issue**
The problem, and the slice that was chosen.

**What we built**
What the diff actually contains.

**The demo**
The command to run, and what the audience should see. If you have no command, say so.

**The score and what it means**
The recorded score, numbers first, then what it means for the costly error. If no score was recorded, say so.

**How would you know if this broke**
The check that would go red, and what a person would notice.

**Next steps**
The first next step, then the production loop: what to log, which outputs a person samples, how corrections become new cases for the score check, and a cheaper model only if the score check still passes.

**Questions for the customer**
Questions still worth asking the customer, as complete sentences. The why-not questions stay in the detail. If none are open, say so.

Detail, below the divider. Write the outline this skill asks for, in full. Do not drop it, shorten it, or move it into the card.

The outline, in this order:
1. The need, and the slice I chose (judgement)
2. Why that was the best thing to build in this 45-minute build: the candidate slices I rejected and why, and any interviewer answers that changed the choice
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

Write the card, the divider, and the outline to notes/explain.md, use that same text as the chat reply, and stop. Don't edit anything else.
CCKIT_SKILL_explain
}

main
