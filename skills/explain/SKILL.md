---
name: explain
description: Draft a one-screen speaking outline of what was built and why, for the 10-minute explanation.
argument-hint: [optional focus]
disable-model-invocation: true
---

Do not edit any code except writing the outline file at the end. Do not present to the interviewer. Do not send, copy, or upload anything off this machine.

Write a one-screen speaking outline I can talk from, not a script to read verbatim.

Use these sources, and say when one is missing:
- This conversation: interviewer Q&A, decisions, and alternatives already discussed
- The Explore notes: notes/project-overview.md (including the candidate slices) and notes/feature-map.md
- The approved plan, including the approaches compared and the verification section. Look in this conversation and under ~/.claude/plans/.
- notes/verify-results.md
- The actual change: run git status, git log --oneline -5, and git diff against the starting commit recorded in Setup (the git rev-parse --short HEAD value from the start of the session). If that commit was not recorded, use the commit before this slice's first commit. List untracked files that are part of the change. Do not git add or commit.

If the user passed a focus, use it only to tighten the outline: $ARGUMENTS

The outline, in this order:
1. The need, and the slice I chose (judgement)
2. Why that was the best thing to build in 40 minutes: the candidate slices I rejected and why, and any interviewer answers that changed the choice
3. What I built, with evidence from the diff and notes/verify-results.md, plus a short demo command I can run. State the score from the score check and the result on the costly error.
4. Risks and tradeoffs of this implementation (design sense), including anything unverified
5. What I would do next, in priority order
If more than one agent was considered and not built, say why, and list it as a next step.
Next steps include the production loop: what to log, which outputs to sample for human review, how corrections become new cases for the score check, and moving to a cheaper model only if the score check still passes.

If the slice uses a model, the risks cover wrong or made-up answers, cost and latency per call, prompt injection from the records, and how a person catches a bad answer.
For an agent, also wrong tool choices and runaway loops.

Then list 3 to 5 hard "why not X?" questions an interviewer is likely to ask, each with a short, honest answer grounded in the code, the plan, or the conversation.
Always include "How would you know if this broke?"
If the slice uses a model or an agent, include "why not one step lower?"

Flag any claim that the diff, a test, a command output, a notes file, or a clear exchange in this conversation does not support. Do not invent files, types, fields, answers, or results.

Use plain language, and plain ASCII if a diagram helps, readable in a terminal on a dark background. No Mermaid, no color.

Write the outline to notes/explain.md and stop. Don't edit anything else.
