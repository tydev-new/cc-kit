---
name: build-slice
description: Implement only the approved plan and verify it with the agreed checks. Use after the plan is approved.
argument-hint: [optional plan note]
disable-model-invocation: true
---

Implement only the approved plan. If a plan file or verification section is in this conversation or at $ARGUMENTS, follow that. Do not add features, do not expand scope, and do not make unrelated cleanups or refactors. Do not edit extracted records or sample data unless the approved plan says to. If you believe the plan must change, stop and ask before changing it.

Use the agreed verification section as the definition of done.

First, write a complete check-to-case mapping to notes/verify-results.md, before adding tests or feature code:
- Each agreed check, the exact test or command that will cover it, the input, and the expected result
- The existing tests you will run as a baseline
- Any extra tests you are tempted to add. Do not add them unless they are required to cover an agreed check. If a check has no covering test or command, say so and stop.

Do not wait for approval of this mapping. After it is written, continue immediately:

1. Run the existing tests named in the plan first and record the baseline. If any of those tests already fail, record the failures. Do not fix unrelated failures unless they block this slice.
2. Add or run the new tests from that mapping. They should fail if the behavior is not there yet. Write these tests from the mapping, not after the feature already works. Do not change those checks just to make them pass.
3. Implement the thin slice until those same cases pass.
4. Re-run the existing tests and the new checks.
5. Update notes/verify-results.md with evidence for each agreed check: the test or command used, the result, and whether it actually covers that check. Call out extras that ran and any check that is still not covered. If something fails, say what failed and stop after a short retry. Do not weaken tests, skip checks, or invent new requirements.
6. When the agreed checks pass, make a commit with a message that matches this slice. Then add a short Next note at the end of notes/verify-results.md: the build is done, and the user should follow the interview runbook for whether to review and then run /explain. Do not run /diff or /code-review yourself.

If the user says the mapping is wrong, stop, fix the mapping, and only redo the affected tests and code.

Cite file paths for the changes. Do not invent files, types, or fields.
Stop when the verification section is met and the Next note is written, or when you are blocked.
