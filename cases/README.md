# Sample cases

All records are synthetic. Each case has a runnable project, a short customer brief, and a rubric for the debrief.

| Case | Stack | Customer need |
|---|---|---|
| [Prior Auth](prior-auth/) | Python, pytest | Help nurse reviewers prioritize authorization requests. |
| [Returns](returns/) | TypeScript, Node | Figure out why items are coming back without punishing good customers. |
| [Ledger Recon](ledger-recon/) | Python, SQLite | Show Finance where ledger, processor, and bank records disagree. |

## Run a case

From the cc-kit clone, copy only the case's `repo/` to a fresh practice directory:

```bash
KIT="$PWD"
CASE=returns                    # or prior-auth, ledger-recon
WORK="$(mktemp -d)"
cp -R "$KIT/cases/$CASE/repo" "$WORK/$CASE"
cd "$WORK/$CASE"
git init
git add -A
git -c user.name=Practice -c user.email=practice@example.invalid commit -m "Practice baseline"
bash "$KIT/setup.sh" .
```

Read the copy's README for its run and test commands. In Claude Code, give `/10x-req` the paragraph from the case's `CUSTOMER.md`, then follow the [runbook](../interview-runbook.md). Keep `.customer-answers.md` out of the project; look up only answers to questions you actually ask. Read the rubric after the run.

[Example walkthroughs for all three cases](WALKTHROUGHS.md) show the expected format. Save them for after your first attempt if you want to rehearse cold.
