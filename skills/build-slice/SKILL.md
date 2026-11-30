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
