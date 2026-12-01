# Practice cases

Four end-to-end rehearsals of a timed practice session: a small company codebase, a pile of messy records, and a customer with a loose vision. The build is 45 minutes, and the present, including the demo and the score, is 11.

These are our own practice cases, not a real company's interview prompts. The scope is a guess: one bounded, demoable slice.

Our practice timing is a 45-minute build plus a 5 minute buffer, 50 minutes total. Setup is before the clock. Claude has 20 minutes: overview 3, slice 2, plan 2, build 11, explain 2. You have 25: explore read/pick 4, skim map 2, say plan and checks 4, review and diff 4, present including the demo and the score 11. Always stop coding at least 5 minutes before the talk. The clock is in `interview-runbook.md`.

| Case | Stack | Customer vision (short) |
|---|---|---|
| [`prior-auth`](prior-auth/) | Python, pytest | A health plan's nurse reviewers are buried in prior-auth requests. Help them spend time where it matters. |
| [`returns`](returns/) | TypeScript on Node (no installs), node:test | An outdoor-gear retailer's returns costs keep climbing and nobody knows why. Help ops stop it. |
| [`ledger-recon`](ledger-recon/) | SQL (SQLite) with a Python runner, unittest | A payments company's finance team never reconciles ledger, processor and bank on time. Show where the money disagrees. |
| [`claims-batch`](claims-batch/) | COBOL sources and Python, unittest | An auto insurer's claims desk wants to catch expensive mistakes before the nightly job posts a payment. You tell them what to build first. |

Each case folder has:

| File | What | When to read it |
|---|---|---|
| `repo/` | The company codebase and `records/` (this is what you copy to the VM) | During the run, after setup |
| `CUSTOMER.md` | The customer's one-paragraph vision | At the start, out loud, as the customer request |
| `.customer-answers.md` | The customer's answers to likely questions | Only when you ask a question. Never read it up front, and never paste the whole file into Claude |
| `RUBRIC.md` | What strong judgement, design and ownership look like, plus a checklist for the explanation | After the run |

`claims-batch` also has `DRILL.md`, a 45-minute fan-out practice (and a 20-minute daily variant) for launching parallel subagents and choosing a slice by minute 15. The other cases do not have this file.

There are no solutions in this repo. The records are synthetic: no real people or health data.

## Run one case end to end (on a Linux VM)

**1. Set up the kit, once**

```bash
wget -qO- https://raw.githubusercontent.com/tydev-new/cc-kit/main/setup.sh | bash
```

No internet on the VM: paste `setup.sh` into the shell instead.

`setup.sh` installs the five skills, nano, tmux, and the mouse clipboard. It does not copy `interview-runbook.md` onto the VM, and it does not start a timer. Keep the runbook and the clock on your own computer.

**2. Copy one case out of the kit and make it its own repo.** Copy only `repo/`. Do not work inside `~/cc-kit`, and do not copy `RUBRIC.md` or `.customer-answers.md` into the project.

```bash
case=prior-auth        # or: returns, ledger-recon, claims-batch
mkdir -p ~/work && cp -r ~/cc-kit/cases/$case/repo ~/work/$case
cd ~/work/$case && git init -q && git add -A && git -c user.name=me -c user.email=me@localhost commit -qm "baseline"
git rev-parse --short HEAD
echo notes/ >> .git/info/exclude
```

That short hash is the starting commit for `/explain`.

**3. Check the tools before the clock starts**

```bash
wget -qO- https://raw.githubusercontent.com/tydev-new/cc-kit/main/setup.sh | bash -s -- --check
cat README.md | head -30          # the run and test commands are in the case README
```

`bash setup.sh --check` is the same read-only check when `setup.sh` is already on the VM.

**4. Open tmux**

```bash
tmux new-session -s interview \; split-window -h
```

- One pane: `claude`, started in `~/work/<case>`. Confirm auto mode, or accept-edits. Type `/` and confirm the kit commands and `/code-review` are listed. If `/code-review` is missing, skip review later. Do not use `/review` as a substitute.
- The other pane: a shell in the same folder, for `git diff`, `less -N`, and the tests.
- The runbook and the clock stay on your own computer.

**5. Read the customer paragraph**

```bash
cat ~/cc-kit/cases/$case/CUSTOMER.md
```

If you have a partner or a bot to play the customer, give them `.customer-answers.md`. Alone, ask a question aloud, then look up only that answer.

**6. Follow the four stages**

`interview-runbook.md` is the checklist. It is not installed on the VM. Stay out of plan mode during Explore.

- `/explore-overview` with the customer request. Its budget is 3 minutes. It writes `notes/project-overview.md` (summary card, then a constraints list and 2 or 3 candidate slices). You pick.
- Look at the records in the other pane. Note anything bad or surprising.
- Optional, once you have the records path: `chmod -R a-w <path>`. Undo with `chmod -R u+w <path>`. Skip a database file and copy that file to `/tmp` instead. `ledger-recon` keeps a SQLite file in `records/`.
- Pick the slice during your 4 minute read, no later than minute 7. Say what you are building and why, and ask: "Any hard constraint I've missed?"
- `/explore-slice` for that slice. Its budget is 2 minutes. Start a baseline in the other pane once you have the test command. If the suite is heavy, run only the tests `/explore-slice` names.
- During the 2 minute skim (minutes 9 to 11), ask at most 4 feature-detail questions from `notes/feature-map.md`. If an answer kills the slice, switch to the runner-up. Do not redesign from scratch.
- Design, minutes 11 to 17: plan mode, then one `/design-plan` (budget 2 minutes). Read the three checks in order (covers the feature, respects the constraints, simplest option). Say the plan and the checks aloud, including the score check and its pass bar. Do not ask for sign-off. If the plan lists an open question with a default, you decide whether to ask it. After you approve and leave plan mode, it writes `notes/plan.md`.
- Build, minutes 17 to 28: approve into auto mode, or accept-edits. Never bypass. `/build-slice` reads `notes/plan.md` and writes the test map to `notes/verify-results.md` first, then continues. Its budget is 11 minutes. At 9 minutes it stops adding features and goes to the tests and the score check. The build commits twice. Confirm with `git log --oneline`.
- Review, minutes 28 to 32: `/diff`, then `/code-review low`, and only before `/explain`. Never `/code-review ultra`.
- Stop coding by minute 28. `/explain` (budget 2 minutes) against the starting commit. Open `notes/explain.md`. After the review, findings are talking points only.
- Minutes 39 to 50: you present for 11 minutes, including the demo and the score. Claude stays quiet unless you ask.

Rules for the run: the VM's own Claude Code does the work, you check it. Do not edit the records. Use Esc if a check is uncovered, scope creeps, tests get weakened, or records are edited.

**7. After the run:** read `RUBRIC.md`, then fill in the debrief below.

**Reset and rerun:** if you made the records unwritable, undo that, then delete the copy and copy it again.

```bash
chmod -R u+w ~/work/$case/records
rm -rf ~/work/$case
```

## Self-debrief template

Copy this into a note and fill it in within 10 minutes of finishing.

```
Case:                     Date:
Time at which I picked a slice:       (target: by minute 7)
Time at which I stopped coding:       (target: minute 28)

1. The customer's need, in one sentence:
2. The slice I chose, and the candidate I rejected:
3. The hard constraint I confirmed at pick time:
4. Two things I found in the data (with a concrete example each):
5. One thing in the existing code that did not fit the data:
6. What I can prove (command + output):
7. What I could not verify:
8. One thing Claude got wrong or I changed:
9. Did /explain land by minute 34? Did the talk fit in 11 minutes?
10. Kit friction: what slowed me down (permissions, tmux, editor, review)?
11. One change for next time:
```

## Kit checks to do on the first practice run

Confirm these on the VM's Claude Code version.

- Typing `/` shows `explore-overview`, `explore-slice`, `design-plan`, `build-slice`, and `explain`. The kit does not install custom subagents.
- `/code-review` is listed, or you have already decided to skip review. `/review` is not a stand-in.
- Setup does not change `CLAUDE.md` and does not create `~/interview-runbook.md`.
- Setup does not create or edit `~/.claude/settings.json`.
- Optional `chmod -R a-w <path>` makes a non-database file unwritable. A database file is skipped; copy it to `/tmp`.

More cases: see [`new-case.md`](new-case.md).
