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
git clone https://github.com/tydev-new/cc-kit ~/cc-kit && bash ~/cc-kit/vm-setup.sh && bash ~/cc-kit/install.sh
```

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

**4. Open tmux and put the timer in its own window**

```bash
tmux new -s work
# Ctrl-b c   opens a new window.  Ctrl-b 0 / 1 / 2 jumps between them.
```

- Window 0: `claude`, started in `~/work/<case>` (start it in the project root so the records rules match).
- Window 1: a plain shell in the same folder, for `git diff`, `less -N`, the tests.
- Window 2: the timer.

**5. Start the clock and the customer**

```bash
bash ~/cc-kit/cases/timer.sh          # 50 minutes. Warnings at 10, 30, 36, 40 and 50.
cat ~/cc-kit/cases/$case/CUSTOMER.md  # read the customer's paragraph out loud
```

If you have a partner or a bot to play the customer, give them `.customer-answers.md`. Alone, ask a question aloud, then look up only that answer.

**6. Build, with the kit's flow**

| Minutes | What |
|---|---|
| 0 to 3 | `/question <customer paragraph>` and start the `codebase-mapper`. Ask your top 2 questions. |
| 3 to 10 | Read the map (saved in `NOTES.md`). Look at the records yourself with `less -N` and `head`. |
| about 10 | `bash ~/cc-kit/lock-records.sh` (read-only backup lock, after the mapper has run). |
| 10 to 13 | Read the whole plan. Choose a slice, say why aloud, log what you rejected. |
| 13 to 30 | Thin slice on real data first, then one addition at a time. Commit each working step. |
| 30 to 36 | Verify: diff, `/code-review low`, `qa-tester`. Write what is unverified in `NOTES.md`. |
| 36 to 40 | Stop coding. Commit. `/explain`. Fix any claim you cannot defend. |
| 40 to 50 | **Explain aloud, to nobody or to a recorder on your laptop.** Use the checklist at the end of `RUBRIC.md`. |

Rules for the run: the VM's own Claude Code does the work, you check it. Nothing leaves the VM (the kit blocks `git push`, `scp`, `rsync` and `sftp`). Do not edit `records/`.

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
Time at which I chose a slice:        (target: 13 min)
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

- `/permissions` shows the deny rules, including `Edit(records/**)`. Ask Claude to edit a file under `records/`. It should be refused. If it is not, the path pattern does not match on this version and `lock-records.sh` is the only layer.
- The `/question` command's tool list really restricts it to reading.
- `git push` is refused.

More cases: see [`new-case.md`](new-case.md).
