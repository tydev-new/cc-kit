---
name: explain
description: Draft a one-screen speaking outline of what was built and why, for the 10-minute explanation.
argument-hint: [optional focus]
disable-model-invocation: true
---

Do not edit any code except writing the outline file at the end. Do not present to the interviewer. Do not send, copy, or upload anything off this machine.

Write a one-screen speaking outline I can talk from, not a script to read verbatim.

Use these sources, and say so when one is missing:
- This conversation: interviewer Q&A, decisions, and alternatives already discussed
- The Explore notes if they exist: notes/project-overview.md and notes/feature-map.md
- The approved plan, including alternatives, the chosen approach, and the agreed verification section. Look in this conversation and under ~/.claude/plans/.
- notes/verify-results.md
- The actual diff: run git status and git diff. If there is a commit for this slice, include that commit. List untracked files that are part of the change. Do not git add or commit unless the user asks.

If the user passed a focus, use it only to tighten the outline: $ARGUMENTS

The outline, in this order:
1. The need, and the slice I chose (judgement)
2. Why that was the best thing to build in 40 minutes, including the strongest alternatives I rejected, and any interviewer answers that changed the choice
3. What I built, with evidence from the diff and notes/verify-results.md, plus a short demo command I can run
4. Risks and tradeoffs of this implementation (design sense)
5. What I would do next

Then list 3 to 5 hard "why not X?" questions an interviewer is likely to ask, each with a short honest answer grounded in the code, the plan, or the conversation.

Flag any claim that the diff, a test, a command output, a note file, or a clear exchange in this conversation does not support. If a decision or Q&A is missing or unclear, say so. Do not invent files, types, fields, answers, or results.

Use plain language and plain ASCII if a diagram helps, readable in a terminal on a dark background. No Mermaid, no color.

Write the outline to notes/explain.md and stop. Don't edit anything else.
