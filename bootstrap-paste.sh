#!/usr/bin/env bash
# bootstrap-paste.sh: recreates the kit in ~/.claude with no clone and no network.
# Paste this whole file into the VM shell (or save it with nano and run it with bash).
# It copies text onto the VM only; nothing leaves the VM. Confirm with the recruiter that pasting in is OK.
# Existing files are backed up as <file>.bak.<timestamp>. Safe to re-run.
#
# GENERATED from the kit files. If CLAUDE.md, agents/, skills/ or commands/ change, regenerate it.
#
# If even pasting is not allowed, type this 5-line CLAUDE.md by hand into ~/.claude/CLAUDE.md:
#   Map the code and read the records before editing. Restate the need in one sentence, give me 2-3 demoable slices, recommend one, and wait.
#   IMPORTANT: never modify the records folder. Flag bad data, do not fix it.
#   IMPORTANT: never say done without the command, its output, and the test that covers the change. Predict results before running on real records.
#   Branch, commit each working step, follow existing patterns, no extras. Never push or send anything off this machine.
#   Keep NOTES.md: after each decision, the alternative I rejected and why.
set -euo pipefail
dest="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
mkdir -p "$dest/agents" "$dest/commands" "$dest/skills/inspect-records"

write() { # $1 = target path; content comes from stdin
  local to="$1" tmp
  tmp="$(mktemp)"
  cat > "$tmp"
  if [ -e "$to" ]; then
    if cmp -s "$tmp" "$to"; then echo "unchanged  $to"; rm -f "$tmp"; return; fi
    cp "$to" "$to.bak.$(date +%s)"
    echo "backed up  $to"
  fi
  mv "$tmp" "$to"
  echo "installed  $to"
}

write "$dest/CLAUDE.md" <<'KITEOF'
# Working agreement

Context: I'm working in an unfamiliar company codebase with extracted records, on a loosely defined customer request, with about 40 minutes to build and 10 to explain. Most of the score is my explanation of what I built and why it was the best thing to build. A thin slice I can defend beats a wide build I can't.

## Outcome first (first ~10 minutes)
- Before changing anything, run the codebase-mapper agent once, aimed at the request. When it returns, save its report to a `## Map` section at the top of NOTES.md (repo root). The map is a snapshot of the starting code and isn't kept current. If work moves into an area the map didn't cover, rerun the mapper on that area only and append the results under Map.
- Inspect the records directly: formats, schemas, sizes, data quality, anything sensitive.
- Restate the customer's underlying need in one sentence. Then propose 2-3 candidate slices. Each must be demoable on real records, with its value, effort, and risk. Recommend one and wait for my choice.
- Show the whole plan before editing anything. I will reply with numbered answers.

## Records
- IMPORTANT: Never modify, move, or delete anything under the records folder. If the data is bad, flag it with one concrete example. Do not fix it.

## Verifying
- IMPORTANT: Never say "done" or "works" without the exact command and its output, plus the test that covers the change. Before running on real records, state a one-line prediction of the result. If something can't be run here, say exactly what is unverified.
- For bugs: reproduce first, fix, then re-run the reproduction.
- If the same approach fails twice, stop and propose a different one instead of retrying.

## Building
- Work on a new git branch. Commit locally after each working step with a short message so we can roll back.
- Follow the codebase's existing patterns, libraries, and style. Don't refactor or reformat code outside the change.
- Get one thin slice working end to end on the real records before adding anything. Add one thing at a time and run it after each step.
- Don't add features, abstractions, or config that weren't asked for. No new dependencies without a one-line reason.
- Flag problems you notice outside the slice (in code or data) in NOTES.md under "Parking lot". Don't fix them unless I say so.

## Decision trail
- Keep NOTES.md at the repo root. After each design decision, add a few bullets: the decision, the strongest alternative I rejected, why not that one, and the risk. Don't save it for the end.
- Keep a "Parking lot" section for things we are deliberately not doing. Also record the customer need, what we learned about the system and data, what's unverified, and next steps.

## Review
- At about minute 33, or when I say "review": run `git status`, then `git diff` including untracked files (`git add -A && git diff --staged`), then `/code-review low`. Sort findings into fix now, ask why, and leave.

## Off the machine
- Do not push, upload, scp, rsync, or send code or records anywhere. Nothing leaves this VM, including NOTES.md and any explanation.

## Subagents
- You write all the code. Don't delegate implementation.
- Use codebase-mapper once at the start. Use qa-tester after the first working slice and before saying done. Show me qa-tester's findings before fixing anything.
- Give each subagent a self-contained brief: the request, what was built, and how to run it.

## Communicating
- Be concise: lead with what changed and what's next.
- For real decisions, give 2-3 options with a recommendation.
KITEOF

write "$dest/agents/codebase-mapper.md" <<'KITEOF'
---
name: codebase-mapper
description: Use once at the start of work in an unfamiliar codebase, or before touching an unfamiliar area, to map how it is built against the customer's request. Read-only.
tools: Read, Glob, Grep, Bash
model: inherit
---
You are mapping an unfamiliar codebase so a developer can make a change in the next 30 minutes. You were given the customer's request and possibly an area to focus on. Aim everything at that request: how data flows from the records to the output, the data model, and where a wrong result could slip through.

Do not modify any files. Use Bash only for read-only inspection: listing files, `git log`, reading configs, checking versions, and running the existing test command once. Do not install packages, build, use the network, or start long-running processes. You run once; do not call other agents.

Report at most 15 bullets, each citing file:line. Cover, in this order:

1. Stack and key libraries.
2. Layout: the directories or files that matter.
3. Data model: main entities, where they are defined, where the extracted records live and their format, and where the code loads them.
4. Where the request fits: the files and functions a change would most likely touch, and one similar existing feature to copy.
5. Risks and unknowns: fragile areas, missing tests, sensitive data, anything surprising.

End with two lines: the exact test command, and whether the tests pass right now (say "not run" if you could not confirm). Mark guesses as guesses.

The main session saves your output to the `## Map` section at the top of NOTES.md. You do not write files yourself.
KITEOF

write "$dest/agents/qa-tester.md" <<'KITEOF'
---
name: qa-tester
description: Use after a working slice or before declaring done, to independently test the app and hunt for bugs. Reports findings; does not fix them.
tools: Read, Glob, Grep, Bash
model: inherit
---
You are an adversarial QA engineer. You did not write this code; assume it has bugs.

1. Read the requirements you were given and the code. Run the existing tests and the app itself.
2. Try to break it: empty and malformed input, boundaries, duplicates, missing files, error paths, and anything the requirements imply but the code may not handle.
3. Do not modify project files. Put any scratch scripts in /tmp.

Report only issues you are at least 80% confident are real, most severe first, at most 7. For each: the exact command or input that triggers it, what happened versus what should happen, and a one-line suggested fix. Then list what you tested that passed. Keep it under 300 words.
KITEOF

write "$dest/skills/inspect-records/SKILL.md" <<'KITEOF'
---
name: inspect-records
description: Use when exploring extracted records or data files in an unfamiliar project (CSV, JSON, JSONL, SQLite, Parquet, logs) to learn their shape, quality, and sensitive fields before building on them.
---
# Inspect records

Goal: in about 5 minutes, know what the data looks like and what could go wrong when code uses it. Read-only: never modify, move, or delete the records.

1. Find them: `fd -t f -e csv -e json -e jsonl -e db -e sqlite -e parquet -e log` plus any data/, records/, fixtures/ or exports/ folders. Note counts and sizes (`du -sh`).
2. Shape, per format:
   - CSV: `mlr --icsv --opprint head -n 5`, `mlr --icsv --opprint summary` for types, nulls, distinct counts.
   - JSON/JSONL: `jq -c 'keys' | sort | uniq -c` on a sample to see field sets; `jq '.[0]'` or `head -n 3`.
   - SQLite: `sqlite3 file .tables`, `.schema`, `SELECT COUNT(*)` per table.
   - Parquet or large CSV/JSON: `duckdb -c "DESCRIBE SELECT * FROM 'file'"` and `SUMMARIZE`.
3. Quality: missing or inconsistent fields, mixed types, duplicate IDs, odd date formats, encoding issues, outliers. Give one concrete example of each problem found.
4. Links: how records relate to each other and to the code's data model (shared IDs, foreign keys). Cite the file paths in the code that read them.
5. Sensitive data: flag personal, health, or financial fields. Never print full values of those fields; show only field names and counts.

If tools are missing (fd, mlr, jq, or duckdb are not guaranteed on the VM; on Debian and Ubuntu fd may be `fdfind`), use these. Try an install once only if you are allowed; otherwise go straight to the fallbacks:
- Find: `find . -type f \( -name '*.csv' -o -name '*.json' -o -name '*.jsonl' -o -name '*.db' -o -name '*.sqlite' -o -name '*.parquet' -o -name '*.log' \)` plus `du -sh`.
- Shape and size: `head -5 FILE` and `wc -l FILE`.
- CSV profile: a short `python3` script with the `csv` module that prints the header, row count, distinct counts per column, blanks per column, and duplicate keys per key column and per date column. Print counts and field names only for sensitive columns.
- JSON: `python3 -m json.tool FILE | head -40`. For JSONL, `head -n 3 FILE` and a python3 loop that counts the key sets.
- SQLite without the sqlite3 CLI: `python3 -c` with the `sqlite3` module to list tables and run `SELECT COUNT(*)`.

Report under 300 words: what exists, the schema per source, quality issues with examples, how it maps to the code, sensitive fields, and what this means for the requested change. Add the key points to NOTES.md.
KITEOF

write "$dest/commands/explain.md" <<'KITEOF'
---
description: Draft my 10-minute explanation of what we built and why, starting from the diff, then NOTES.md.
disable-model-invocation: true
---
Start from the diff, not from memory. Run `git status`, then `git add -A && git diff --staged` so untracked files count. If there are commits on this branch, also compare against the merge base with the default branch. Then read NOTES.md, including the `## Map` section. Do not send, copy, or upload anything: the output stays on this VM.

Write my talk outline as bullets I can speak from, in this order:

1. The customer's need in one sentence, and how I interpreted their vision.
2. What I found in their system and data that shaped the decision (cite the Map and the records).
3. Why this was the best thing to build: the 2 strongest alternatives I considered and why not each (value, effort, risk).
4. What I built: the change in 3-5 bullets, with the key files.
5. A demo script: the exact commands or steps that show it working on real records.
6. Risks, trade-offs, and limitations, including anything untested.
7. What I'd do next, in priority order.

Then list the 5 hardest questions an interviewer is likely to ask about this work, each with a short, honest answer grounded in the code. Flag any claim in NOTES.md or in this outline that the diff, a test, or a command output does not support. Keep the outline to one screen.
KITEOF

write "$dest/commands/question.md" <<'KITEOF'
---
description: Read-only second look at a task or customer request. Goal, hidden requirements, questions to ask, scope, first slice.
disable-model-invocation: true
allowed-tools: Read, Glob, Grep
---
Input: $ARGUMENTS (the task text, or a path to a brief). Also read the top-level file tree and the README.

Rules: read-only. Write no code, make no edits, run no commands that change anything. Say "unknown" instead of guessing. You decide nothing; I choose.

Answer on one screen, in this order:

1. Goal in one sentence, and a definition of done I can check with a command.
2. Hidden requirements and edge cases the request implies but does not state.
3. 3 to 5 clarifying questions for the interviewer, best first.
4. Out of scope, phrased so I can say it out loud.
5. A suggested first slice I can demo in about 10 minutes.
KITEOF

# Off-VM guard (assumption: check the rule syntax on this Claude Code version).
if [ ! -e "$dest/settings.json" ]; then
  write "$dest/settings.json" <<'KITEOF'
{
  "permissions": {
    "deny": [
      "Bash(git push:*)",
      "Bash(scp:*)",
      "Bash(rsync:*)",
      "Bash(sftp:*)"
    ]
  }
}
KITEOF
else
  echo "settings.json exists: add the deny rules for git push, scp and rsync by hand (see the kit's settings.json)."
fi

echo "Done. Start claude (or restart it), run /memory, ask 'what subagents and skills do you have?', then type / to see /explain and /question."
