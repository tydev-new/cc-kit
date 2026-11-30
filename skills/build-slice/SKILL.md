---
name: build-slice
description: Implement only the approved plan and verify it with the agreed checks, committing after the first passing check and at the end.
argument-hint: [optional plan note]
disable-model-invocation: true
---

Implement only the approved plan. If a plan file or verification section is in this conversation or at $ARGUMENTS, follow that. Do not add features, expand scope, or make unrelated cleanups or refactors. Do not edit extracted records or sample data unless the plan says to. If the plan must change, stop and ask first.

The agreed verification section is the definition of done.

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
3. Implement the slice.
4. As soon as the first agreed check passes, commit only the files you changed, with a message that names this slice. If this commit also includes tests for later checks, and those tests still fail, say so in the commit message.
5. Finish the slice until all agreed checks pass, then re-run the baseline tests and all checks.
6. Update notes/verify-results.md with evidence for each check: the test or command, the result, and whether it really covers the check. Note any check still not covered. If something fails, say what failed and stop after one short retry. Do not weaken tests or skip checks.
   If the score check misses, list the failing cases in notes/verify-results.md, name the step that caused each, and say whether it changes the final decision. Use the one short retry only on those that do, and only within scope.
7. Commit again with a message that names this slice. Then add a short Next note at the end of notes/verify-results.md: the build is done, and the user should follow the interview runbook. Do not run /diff or /code-review yourself.

If the user says the mapping is wrong, stop, fix the mapping, and redo only the affected tests and code.
Cite file paths for the changes. Do not invent files, types, or fields.
Stop when the verification section is met and the Next note is written, or when you are blocked.
