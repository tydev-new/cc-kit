---
name: explore-slice
description: Map only the code and I/O relevant to a stated task, then write the map and feature questions to a file.
argument-hint: [task]
disable-model-invocation: true
---

Do not edit any code except writing the map file at the end.

Use the Explore subagent if helpful. Scope: only the code needed for: $ARGUMENTS
Skip unrelated packages. If notes/project-overview.md exists, use it as context and do not repeat the full overview.

Give a short map of that slice:
- What this slice does and which files matter
- Input and output data and formats for this problem
- Any existing tests that already touch this slice, with file paths. If you cannot find any, say so.
- Plain ASCII diagrams, readable in a terminal on a dark background: a block diagram of the pieces, a flowchart of the path, and a sequence diagram of the main calls. No Mermaid, no color.

Cite a file path for every claim. If you cannot find something, say so. Do not invent files, types, or fields.

Then add 3 to 5 clarification questions for the interviewer about the feature itself, only ones that would change what we map or build. Cover, if relevant:
- What the feature must do, and what is out of scope
- Which records, inputs, or flows are in play
- Expected outputs or acceptance cases
- Anything in the brief that is still ambiguous

Do not ask design questions here, such as extra datasets, extra constraints, or what must not change, unless you need them to finish this map. Do not treat unanswered questions as facts.

When Explore returns, write the map and the questions to notes/feature-map.md and stop. Don't edit anything else.
