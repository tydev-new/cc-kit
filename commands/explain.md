---
description: Draft my 10-minute explanation of what we built and why, starting from the diff, then NOTES.md.
disable-model-invocation: true
---
Start from the diff, not from memory. Run `git status`, then `git add -A && git diff --staged` so untracked files count. If there are commits on this branch, also compare against the merge base with the default branch. Then read NOTES.md, including the `## Map` section. Do not send, copy, or upload anything: the output stays on this VM.

Write my talk outline as bullets I can speak from, in this order:

1. The customer's need in one sentence, and how I interpreted their vision.
2. What I found in their system and data that shaped the decision (cite the Map and the records).
3. Why this was the best thing to build: the 2 strongest alternatives I considered and why not each (value, effort, risk).
4. What I built: the change in 3-5 bullets, with the key files.
5. A demo script: the exact commands or steps that show it working on real records.
6. Risks, trade-offs, and limitations, including anything untested.
7. What I'd do next, in priority order.

Then list the 5 hardest questions an interviewer is likely to ask about this work, each with a short, honest answer grounded in the code. Flag any claim in NOTES.md or in this outline that the diff, a test, or a command output does not support. Keep the outline to one screen.
