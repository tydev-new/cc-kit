# Interview runbook

Your checklist for the hour. Keep this on your computer. The stage docs have the command text to install.

A slice is the one feature you will actually build and demo.

A 45-minute build, plus a 5 minute buffer, 50 minutes total. Setup is before the clock. Claude has 20 minutes inside the commands. You have 25 minutes.

Claude: /explore-overview 3, /explore-slice 2, /design-plan 2, /build-slice 11, /explain 2. At 9 minutes of the build, Claude stops adding features and goes to the tests and the score check.

You: explore read/pick 4, skim map 2, say plan and checks 4, review and diff 4, present including the demo and the score 11.

Clock: 0-3 overview, 3-7 read and pick, 7-9 slice map, 9-11 skim the map, 11-13 plan, 13-17 say the plan and the checks, 17-28 build, 28-32 review and diff, 32-34 explain, 34-39 buffer, 39-50 present.

Always stop coding at least 5 minutes before you have to talk. Coding stops at minute 28. The talk starts at minute 39.

## Setup (before the clock)

- [ ] tmux, two panes. Start Claude in the repo folder
- [ ] wget -qO- https://raw.githubusercontent.com/tydev-new/cc-kit/main/setup.sh | bash
  No internet on the VM: paste setup.sh into the shell instead.
- [ ] echo notes/ >> .git/info/exclude
  If there is no .git folder, git init and make a baseline commit first.
- [ ] git rev-parse --short HEAD
- [ ] claude --version
  Shift+Tab should show auto mode. If not, use accept-edits.
  Type / and confirm the kit commands and /code-review are listed. If /code-review is missing, skip review later.

## Explore (0 to 11)

Stay out of plan mode.

- [ ] /explore-overview <the customer request>
  Claude's budget is 3 minutes. It writes notes/project-overview.md, summary card first. It reads the brief, the README, the main code path, and samples of the record files, not the full files.
- [ ] Look at the records in the other pane. Note anything bad or surprising. This is part of your 4 minute read and pick.
- [ ] Optional: chmod -R a-w <path>
  To undo: chmod -R u+w <path>
  Skip a database file; copy that to /tmp instead.
- [ ] Pick the slice during those 4 minutes, no later than minute 7. Say: I'm building X because Y, not Z. Any hard constraint I've missed?
- [ ] Say the costly error out loud: which wrong answer costs the customer more. Name the ground truth file, or say you will hand-label a few cases.
- [ ] /explore-slice <the slice>
  Claude's budget is 2 minutes. It reads notes/project-overview.md and writes notes/feature-map.md, summary card first.
- [ ] Start a baseline in the other pane once you have the test command. If the suite is heavy, run only the tests /explore-slice names.
- [ ] Skim the map for 2 minutes (minutes 9 to 11). Ask at most 4 questions from notes/feature-map.md (feature details only).
- [ ] Paste an answer only if it changes the slice, files, I/O, or a constraint. No answer: say your assumption. If an answer kills the slice, switch to the runner-up.

STOP: Leave by minute 11 even if the map is thin.

## Design (11 to 17)

- [ ] Plan mode (Shift+Tab). Open ~/.claude/plans/ in the other pane.
- [ ] /design-plan <the slice>
  Claude's budget is 2 minutes. It reads notes/project-overview.md and notes/feature-map.md. Plan mode cannot write the file yet.
- [ ] Read the three checks: covers the feature, respects the constraints, simplest option. Shrink or fix first if one is wrong.
- [ ] If the plan lists an open question with a default, you decide whether to ask it.
- [ ] Say the plan and the checks aloud for 4 minutes (minutes 13 to 17), including the score check and its pass bar. Don't ask for sign-off.
- [ ] Approve and leave plan mode. /design-plan then writes notes/plan.md, summary card on top, and stops. It does not start the build.

STOP: Approve by minute 17. notes/plan.md should exist before you build.

## Build and test (17 to 28)

- [ ] Approve into auto mode, or accept-edits. Never bypass.
- [ ] /build-slice
  Claude's budget is 11 minutes. It reads notes/plan.md. A path argument overrides that file.
  At 9 minutes it stops adding features and goes straight to the tests and the score check.
  Open notes/verify-results.md in the other pane.
- [ ] Check the test map while it builds. Esc if a check is uncovered, scope creeps, tests get weakened, or records are edited.
- [ ] Narrate each design decision in one sentence.
- [ ] Confirm the two commits with git log --oneline
- [ ] Confirm the score script is committed and prints a score you can rerun in the demo.

STOP: Stop coding by minute 28, finished or not.

## Review (28 to 32)

Your 4 minutes.

- [ ] Review the diff and the score.
- [ ] /diff, then /code-review low. Never /code-review ultra. Fix one only if it is a clear, in-scope bug and you have time. If /code-review is missing, skip review.
- [ ] After this, review findings are talking points only. Do not start a new fix.

## Prepare (32 to 34)

- [ ] /explain
  Claude's budget is 2 minutes. It reads notes/plan.md, the explore notes, and notes/verify-results.md.
  Open notes/explain.md in the other pane.
- [ ] Drop any claim you cannot defend.

## Buffer (34 to 39)

Five minutes. Do not start new work.

## Present (39 to 50)

Your 11 minutes, including the demo and the score.

- [ ] You talk. Claude stays quiet unless you ask.
- [ ] Run the demo once, and read the score.
- Need and slice 1; why this and not the others 3; what you built, the demo, and the score 3.5; risks 1.5; next steps 1; questions 1.

## If you are behind

- Overview not back by 3: pick from what you have.
- Plan not approved by 17: approve the thin version.
- At 9 minutes into the build: stop adding features and go to the tests and the score check.
- Minute 28: stop coding.
- Cut questions to 2. Skip the review block if you must. Never take time from /explain or the present.

## Common tools

Some of these may be missing on the VM. Preflight shows which. Claude can run them for you.

tmux. Keep Claude in one pane. Use the other for records, git, and tests. Split, switch pane, or scroll.
`Ctrl-b %` and `Ctrl-b o`
`Ctrl-b [` (q to leave)

nano. Change a few lines in a note or a small file.
`nano notes/feature-map.md`

less. Read a long file or a record without editing it.
`less -N records/file.csv`

git. See what changed, set a mess aside, or put one file back.
`git status` and `git diff` and `git log --oneline -5`
`git stash` and `git restore path/to/file`

rg. Search the code, and limit it to one language.
`rg "amount" -t py`

fd. Find files by name. On some VMs the command is fdfind.
`fd csv` or `fdfind csv`

jq. Peek at the first JSON record to see its shape.
`jq '.[0]' records/file.json`

mlr. Head, a count (stats1), or a filter on a CSV while you look at the records.
`mlr --csv head -n 5 records/file.csv`
`mlr --csv filter '$amount > 0' records/file.csv`

duckdb. Run SQL straight on a CSV or a JSON file.
`duckdb -c "SELECT * FROM 'records/file.csv' LIMIT 5"`

sqlite3. Open a .db and list the tables or the schema.
`sqlite3 app.db ".tables"`
`sqlite3 app.db ".schema"`

pytest. Run one test, stop at the first failure, or match a name.
`python3 -m pytest tests/test_one.py -x`
`python3 -m pytest -k amount`
