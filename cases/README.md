# Practice cases

Three end-to-end rehearsals of the Ode live build: a small company codebase, a pile of messy records, and a customer with a loose vision. You get about 40 minutes to build a feature and 10 minutes to explain it. The explanation is most of the score.

These are our own simulations from the pre-read. They are not Ode's real prompts, and the scope is a guess: one bounded, demoable slice.

| Case | Stack | Customer vision (short) |
|---|---|---|
| [`prior-auth`](prior-auth/) | Python, pytest | A health plan's nurse reviewers are buried in prior-auth requests. Help them spend time where it matters. |
| [`returns`](returns/) | TypeScript on Node (no installs), node:test | An outdoor-gear retailer's returns costs keep climbing and nobody knows why. Help ops stop it. |
| [`ledger-recon`](ledger-recon/) | SQL (SQLite) with a Python runner, unittest | A payments company's finance team never reconciles ledger, processor and bank on time. Show where the money disagrees. |

Each case folder has:

| File | What | When to read it |
|---|---|---|
| `repo/` | The company codebase and `records/` (this is what you copy to the VM) | During the run |
| `CUSTOMER.md` | The customer's one-paragraph vision | At minute 0, out loud |
| `.customer-answers.md` | The customer's answers to likely questions | Only when you ask a question. Never read it up front, and never paste it into Claude |
| `RUBRIC.md` | What strong judgement, design and ownership look like, plus a checklist for the explanation | After the run |

There are no solutions in this repo. The records are synthetic: no real people or health data.

## Run one case end to end (on a Linux VM)

**1. Set up the kit, once**

```bash
git clone https://github.com/tydev-new/cc-kit.git ~/cc-kit && bash ~/cc-kit/vm-setup.sh
```

That command installs skills, nano, tmux, and the mouse clipboard. It does not copy `interview-runbook.md` onto the VM, and it does not start a timer. Keep the runbook and the clock on your own computer.

(If the clone is not possible, use `bash bootstrap-paste.sh` as described in the main README.)

**2. Copy one case out of the kit and make it its own repo.** Copy only `repo/`. Do not work inside `~/cc-kit`, and do not copy `RUBRIC.md` or `.customer-answers.md` into the project.

```bash
case=prior-auth        # or: returns, ledger-recon
mkdir -p ~/work && cp -r ~/cc-kit/cases/$case/repo ~/work/$case
cd ~/work/$case && git init -q && git add -A && git -c user.name=me -c user.email=me@localhost commit -qm "baseline"
```

**3. Check the tools and the tests pass before the clock starts**

```bash
bash ~/cc-kit/preflight.sh
cat README.md | head -30          # the run and test commands are in the case README
```

**4. Open tmux**

```bash
tmux new-session -s interview \; split-window -h
```

- One pane: `claude`, started in `~/work/<case>`.
- The other pane: a shell in the same folder, for `git diff`, `less -N`, and the tests.
- The runbook and the clock stay on your own computer. Setup does not copy `interview-runbook.md` and does not start a timer.

**5. Read the customer paragraph**

```bash
cat ~/cc-kit/cases/$case/CUSTOMER.md
```

If you have a partner or a bot to play the customer, give them `.customer-answers.md`. Alone, ask a question aloud, then look up only that answer.

**6. Follow the runbook on your own computer**

`interview-runbook.md` in the kit repo is the checklist (Explore, Design, Build, Present). It is not installed on the VM. Confirm the constraints-and-resources list with the interviewer, then lock the records path. `/design-decide` is only for when those answers change the pick. `/design-plan` starts with three checks: covers the feature, respects the confirmed constraints, simplest option.

After the records path is confirmed, lock that path. Pass it explicitly. If the records are a database file, copy them to `/tmp` instead of locking in place.

```bash
bash ~/cc-kit/lock-records.sh ~/work/$case/records
```

Rules for the run: the VM's own Claude Code does the work, you check it. Nothing leaves the VM (the kit blocks `git push`, `scp`, `rsync` and `sftp`). Do not edit the records. Use Esc if the work leaves the approved plan.

**7. After the run:** read `RUBRIC.md`, then fill in the debrief below.

**Reset and rerun:** unlock the records, delete the copy, and copy it again.

```bash
bash ~/cc-kit/lock-records.sh --unlock ~/work/$case/records
rm -rf ~/work/$case
```

## Self-debrief template

Copy this into a note and fill it in within 10 minutes of finishing.

```
Case:                     Date:
Time at which I chose a slice:        (target: minute 20)
Time at which I stopped coding:       (target: 36 min)

1. The customer's need, in one sentence:
2. The slice I chose, and the strongest alternative I rejected:
3. Two things I found in the data (with a concrete example each):
4. One thing in the existing code that did not fit the data:
5. What I can prove (command + output):
6. What I could not verify:
7. One thing Claude got wrong or I changed:
8. The question in the rubric I would have struggled most with:
9. Did the explanation fit in 10 minutes? Did I read from the screen?
10. Kit friction: what slowed me down (permissions, subagents, tmux, editor)?
11. One change for next time:
```

## Kit checks to do on the first practice run

These are open items from the design: confirm them on the VM's Claude Code version.

- `/permissions` shows deny rules for `git push`, `scp`, `rsync`, and `sftp`. Setup does not add `Edit` or `Write` rules for `records/`, `data/`, or `extracted/`.
- `bash ~/cc-kit/lock-records.sh <records path>` makes a non-database file unwritable. A database file is refused; copy it to `/tmp`.
- Typing `/` shows the seven skills. The kit does not install custom subagents.
- Setup does not change `CLAUDE.md` and does not create `~/interview-runbook.md`.
- `git push` is refused.

More cases: see [`new-case.md`](new-case.md).
