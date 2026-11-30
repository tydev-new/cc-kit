---
name: explore-slice
description: Map only the code and I/O for the chosen slice, then write the map and up to 4 interviewer questions to a file.
argument-hint: [chosen slice]
disable-model-invocation: true
---

Do not edit any code except writing the map file at the end.

Use the Explore subagent if helpful, with thoroughness medium. Scope: only the code needed for: $ARGUMENTS
Skip unrelated packages. If notes/project-overview.md exists, use it as context and do not repeat the overview.

Give a short map of that slice:
- What this slice does and which files matter
- Input and output data and formats for this slice
- Existing tests that already touch this slice, with file paths. If there are none, say so.
- One plain ASCII flow diagram of the path, readable in a terminal on a dark background. No Mermaid, no color.

If a task needs a model, confirm model access.
The SDK is installed.
The API key is present in the environment. Never print it.
One tiny call works. Note the result.

Cite a file path for every claim. If you cannot find something, say so. Do not invent files, types, or fields.

Then add up to 4 questions for the interviewer, best first, only ones whose answer would change the slice, the files, the I/O, or the checks. These are feature-detail questions. Do not ask whether a hard constraint is missing; that was already asked when the slice was picked. Do not treat unanswered questions as facts.

When you have the findings, write the map and the questions to notes/feature-map.md and stop. Don't edit anything else.
