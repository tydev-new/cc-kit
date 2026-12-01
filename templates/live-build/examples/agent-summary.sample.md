# Summary (SAMPLE: fictional Calder Title & Escrow, mock 9)

Fictional practice case. Not a real client. This is the one file you read. Newest entry is on top.

**14:08 /10x-build**

Say this: I built the two-signature slice and held $2.1 million in wires.

Needs you now: Nothing.

Result: Slice 1 is running. 14 wires were held, totaling $2,142,000. The eval passed on the 7 named bad IDs, including cancelled file ESC-240127 and both $154,000 duplicates.

Ask the client: Is there a payoff tolerance, or does any amount over the demand go to review?

**13:47 /10x-blockers**

Say this: This is a wire-review helper for Calder closers, and I have three questions before we build.

Needs you now: Nothing.

Result: The sample has 28 wires and 12 files. 6 rows look broken or need a person. No rule covers a missing or Julian close date.

Ask the client: Should a wire of $75,000 or more need two signatures before it can move? If a file was cancelled, do we hold the wire even when clear-to-fund says Y? When two wires share the same file, type, and amount, should both be held?

1. What this is: This is a recommend-only helper that flags risky wires for Calder Title closers, and it never sends money.

2. The money path:
- A closer imports the day's wires from wires.csv and the open files from files.csv.
- The helper matches each wire to a file and checks the cap, the file status, and any duplicate amount.
- A wire that passes is marked ready to release. A wire that fails, or that no rule covers, is marked for a person to review.
- Nothing here posts or sends a payment.

3. The data:
- wires.csv has 28 rows. The columns that drive decisions are amount, type, file id, and close date. 4 rows look broken, including a zero close date and a Julian close date.
- files.csv has 12 rows. The columns that drive decisions are file status and clear-to-fund. 2 rows look off, including cancelled file ESC-240127 with clear-to-fund set to Y.

4. Where it can go wrong:
- Two $154,000 wires (W2401422 and W2401423) could both go out if duplicates are not held.
- Cancelled file ESC-240127 could still release if clear-to-fund is trusted on its own.
- A wire over a two-signature cap could release without a second reviewer.

5. What's missing:
- There is no written cap for two signatures, so that is a blocker question.
- There is no written rule for a cancelled file that still says clear-to-fund is Y, so that is a blocker question.
- There is no written rule for two wires with the same file, type, and amount, so that is a blocker question.
