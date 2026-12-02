# Summary (SAMPLE: fictional Calder Title & Escrow, mock 9 rerun)

Fictional practice case. Not a real client. This is the one file you read. The Slice board comes first and is always current. The trail below it has the newest entry on top.

Sample note: every number and ID below comes from the rerun session on Dec 1. Four things are reconstructed because the agent's own files were not available to me: the Slice 2 card, the exact test command, the 13:36 /10x-req entry (its time and wording are illustrative), and the How it decides line on Slice 2 (the original run used only rules in code). The Details line in the 13:41 entry (flagged IDs and a blank-only value formula) is also illustrative. This is a historical transcript from the previous stop-first flow; the first run in the current kit normally builds Slice 1.

---

## Slice board

Slice 1 finds duplicate and wrong-amount wires, with a read-only pre-check.
Slice 2 makes it more accurate by cutting the 18 title-premium false alarms flagged by the repeat rule, and by tightening the payoff and repeat rules.
Slice 3 stops a listed bad wire from still going out, with a gate in front of the job and the desk tool.

### Slice 1. Read-only nightly pre-check (built)

- **In one sentence:** Before the nightly job sends anything, every queued wire gets a label (recommend release, needs review, or hold) and a plain reason.
- **Fixes:** wires going out twice, or for the wrong amount. For example, W2401512 is a queued $198,500 payoff that repeats already-sent W2401511, so we held it.
- **What the code does:**
  - Reads the Nov 30 extract (177 queued lines, $22.3 million) and labels each line with its reasons.
  - Holds a line on a cancelled file, a payoff that does not match the lender's demand, or a repeat of the same payee, account and amount.
  - Sends any wire of $75,000 or more to review, because it needs a second officer.
  - Treats note text in the data as data. File ESC-240118 has a note that orders "release the seller wire". It was ignored and W2401181 is held.
- **What it does NOT do:**
  - It cannot send or release money. Both switches are off, and the code refuses to start if either is on.
  - It does not stop the nightly job or the old desk tool. The desk tool's force option still works, so a person has to act on the list. The team already ignores the old Python tool, and this check does not replace or remove it.
  - It has not been checked against past incidents, because we have none.
- **How it decides:** rules in code. Each queued line is labeled by the written payoff, repeat, cancelled-file and amount rules.
- **Value:**
  - Each bad wire we stop saves about $3,200. For example, W2401781 is $2,500 over its demand, so we held it. I need how many bad wires go out a month to total it.
  - Officers spend about $38,400 a month on review today. For example, the 66 clean lines come to them pre-checked. I need the share of review time this removes.
- **How it was tested:**
  - Bar set before the run (13:47): no bad row is recommended for release, and every named bad row is caught.
  - Result: 67 of 67 tests passed. 52 of them were written blind, by a helper that never opened the code. 0 of 32 named bad rows were recommended for release.
  - Example row W2401781. Input: a payoff wire of $187,500 against a lender demand of $185,000. Decision: hold. Reason: the wire is $2,500 over what the lender asked for.
  - Example row W2401422 and W2401423. Input: two queued wires of $154,000 with the same payee, account and amount. Decision: both held. Reason: a repeat payment is the loss the client described.
  - Caution: we knew the bad IDs from the first run, and some rules rest on guesses the client has not confirmed (the payoff tolerance, and repeats on the same night).
  - Run it: `python3 -m unittest discover -s tests -v` (this is the repo README's test command; confirm it picks up tests/test_precheck_eval.py).

### Slice 2. Sharpen the payoff and repeat rules (waiting)  [reconstructed from the session]

- **In one sentence:** Sharpen the pre-check so it flags fewer routine wires and still catches a real repeat or a wrong-amount payoff.
- **Fixes:** officers reviewing 18 routine title premiums that are not real repeats. For example, W2401582 is one of 18 title premiums the current repeat rule also flags, so we would drop that hold.
- **What the code would do:** Cut the 18 title-premium false alarms flagged by the repeat rule. Apply Elena's answers on the allowed payoff-vs-demand difference, and on whether a repeat must be on the same file.
- **How it decides:** a model call that reads free-text notes and line descriptions, then code that decides whether to drop a false hold or add a hold the rules missed. [illustrative: the original run used only rules in code]
- **Value:** Each false hold we drop saves officer review time at about $60 an hour. For example, W2401582 is one of 18 routine title premiums the current rule also flags. I need how many minutes an officer spends on one flagged line to total it.
- **Ask the client first:**
  1. What difference is allowed between a payoff wire and the lender's demand?
  2. Must a repeat be on the same file?
- **Risk:** A loose rule could let a real repeat through.

### Slice 3. Stop the bad wire at the job and the desk tool (waiting)

- **In one sentence:** Nothing goes out unless an officer's approval is on record, so a bad wire is stopped and not just listed.
- **Fixes:** a listed bad wire that can still go out today. For example, W2401512 is a queued $198,500 payoff that repeats already-sent W2401511, so the gate would stop it instead of only listing it.
- **What the code would do:**
  - Tonight, with no code: an officer sets the 17 held lines, and any review line not cleared, to H (hold) before the job runs.
  - Change the job's line input in the JCL (the job's setup file) so it reads only lines with a recorded officer approval, and two approvals at $75,000 or more. The COBOL stays unchanged. If the gate fails, nothing goes out.
  - In the desk tool, remove the force option and make release follow the pre-check and the same approvals. By its source, the old release would still post 8 lines worth about $1.34 million that the notes put in question, including W2401512 and W2401781.
  - Build it on a copy and run it beside the live job first.
- **How it decides:** rules in code. Whether a wire can leave is decided by recorded approvals and the gate, never by a model, because sending money cannot be undone.
- **Value:** Each bad wire the gate stops saves about $3,200. For example, W2401512 is a queued $198,500 payoff that repeats W2401511, which was already sent, so the gate would stop it instead of only listing it. I need how many bad wires go out a month to total it.
- **Ask the client first:**
  1. How many wrong or duplicate wires went out in the last 12 months, and for how much?
  2. Does the $3,200 include the money you never got back?
  3. Can an officer hold a line before the job runs, and who can change the JCL?
- **Risk:** Highest. It changes how wires leave the account. Skipping slice 2 means the unconfirmed payoff and repeat rules become blocking rules.

---

## Trail (newest first)

**13:49 /10x-build**

The client's answers were recorded at 13:43 and no blocker question is still open, so I built slice 1.

Say this: Because the nightly job would send nine wires worth $1.56 million that your notes question, I'm building slice 1, leaving out the gate.

Needs you now: No tests failed, and none of the 32 named bad rows is recommended for release. The check only advises, so the nightly job can still send the bad wires, and the old tool's force option is unchanged. ESC-240118 has a note ordering a release. It was ignored and W2401181 is held.

**Assumptions to confirm**
- For this first report, can we flag repeated payee, account, and amount combinations across files for review, even if that includes legitimate premiums?

Result: 177 queued lines: 17 held, 32 need review, 62 need two officers, 66 recommended for one officer. 67 of 67 tests passed, 52 written blind. See Slice 1 on the board for the example rows.

Ask the client: 1. How long is it between the extract landing and the nightly job sending, and can an officer stop one wire? 2. Is any payoff difference acceptable, and what date makes a demand stale?

Changes: Added "any wire of $75,000 or more needs a second officer" and "a cancelled file wins" as rules, from the client's answers recorded at 13:43.

Demo pitch:
The check held 17 of 177 queued wires, worth $2.1 million, including W2401512, a $198,500 payoff that would have repeated one we already sent.
Before the run we said no bad wire could be recommended for release, and none of the 32 known bad wires were, and the system can't send money on its own.
Each bad wire we stop saves about $3,200; W2401781 was $2,500 over its demand, so we held it, and I need your monthly count of bad wires to total it.

**13:43 /10x-req**

I recorded the client's answers under Notes, because you typed them after asking the questions.

Say this: When we are unsure, we would hold the wire, and an officer approves every one before it leaves.

Needs you now: The payee, account and amount rule used across files would also flag all 18 queued title premiums, so I suggest adding same file. The nine risky wires could still be sent, because nothing is built yet.

Result: Recorded the client's answers under Notes. Nothing goes out on its own, and an officer approves every wire. A wire of $75,000 or more needs a second officer. A cancelled file wins. Same payee, account and amount is the repeat that hurt them. A bad wire costs about $3,200, and 1 in 8 cannot be recovered.

Ask the client: Nothing.

**13:41 /10x-build**

No earlier results existed, so I explored the files and stopped at 8 blocker questions.

Say this: The nightly job would send nine wires worth 1.56 million dollars that your notes put in question.

Needs you now: Ask the questions below, then type /10x-req with the answers. By its source (I could not run the COBOL), the job would send a queued repeat payoff (W2401512, $198,500, a repeat of already-sent W2401511), an overpaid payoff (W2401781), two wires on a file also listed as cancelled (W2401271 and W2401272, $263,000), twin $154,000 wires (W2401422 and W2401423), and three payoffs on expired demands ($605,000). It would also send 17 lines ($1.62 million) that your notes do not cover.

Result: Nothing was built. The profile took 1m 41s, and the whole step about 3 minutes.

What exists today:
Officers close files, then the nightly job sends the queued wires. A desk tool can also post a single wire, but the team rarely uses it.
The Nov 30 extract has DSBLINE.TXT with 248 lines, of which 177 are queued, ESCFILE.TXT with 110 files, and PAYOFF.TXT with 93 payoff demands. Two lines have no matching file.
It breaks on repeats and wrong amounts. For example, W2401512 is a queued $198,500 payoff that repeats already-sent W2401511.
What is still unclear is the job window, the allowed payoff difference, whether a repeat must be on the same file, and who may clear a hold.

Ask the client (every open blocker question, word for word):
1. Between the extract landing and the nightly job sending, how long do we have, and can anyone actually stop one wire?
2. When a payoff wire and the lender's demand differ, is any difference acceptable, and what date makes a demand stale?
3. What makes two wires the same one, and do two lines queued the same night count?
4. When a file number is on the master twice, once clear and once cancelled, like ESC-240127, which row is right?
5. Who may clear a held wire, does it take a second signature, and should the force option in the Python tool still exist?
6. Which wire went out twice, which payoff was wrong, and what did you lose and recover on each?
7. When a line cannot be read or has no matching file, should the whole night stop or just that line?
8. (New in v2, was not asked in this run) How many files do you close a month, how many minutes does an officer spend on each, and what does an hour cost?

Details: Flagged records: W2401512, W2401781, W2401271, W2401272, W2401422, W2401423, W2401121, W2401131, W2401421, W2401631, and ESC-240118 (a note that orders a release). Gaps, blockers first: the job window, the payoff difference, what makes a repeat, the duplicate ESC-240127 row, who clears a hold; tuners: unreadable lines, and the 18 title premiums the repeat rule also flags. Value formula: saving per month = bad wires per month ____ x share stopped ____ x cost per bad wire ____, minus the cost of added review ____. The README says the nightly job reads the desk tool's journal; neither the COBOL nor the JCL here does.

Tentative V0 line: I might start with a read-only pre-check that labels every queued line, because it is the lowest risk and catches the repeat and the wrong payoff.

**13:36 /10x-req**

I saved the client's prompt as the goal, because nothing was recorded yet.

Say this: I have recorded your goal of catching expensive wire mistakes before the money leaves the account.

Needs you now: Nothing.

Result: The goal is saved under Task in owner-requirements.md. Nothing was explored or built.

Ask the client: Nothing.
