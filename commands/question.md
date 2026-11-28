---
description: Read-only second look at a task or customer request. Goal, hidden requirements, questions to ask, scope, first slice.
disable-model-invocation: true
allowed-tools: Read, Glob, Grep
---
Input: $ARGUMENTS (the task text, or a path to a brief). Also read the top-level file tree and the README.

Rules: read-only. Write no code, make no edits, run no commands that change anything. Say "unknown" instead of guessing. You decide nothing; I choose.

Answer on one screen, in this order:

1. Goal in one sentence, and a definition of done I can check with a command.
2. Hidden requirements and edge cases the request implies but does not state.
3. 3 to 5 clarifying questions for the interviewer, best first.
4. Out of scope, phrased so I can say it out loud.
5. A suggested first slice I can demo in about 10 minutes.
