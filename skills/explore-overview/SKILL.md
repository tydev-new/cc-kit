---
name: explore-overview
description: Thin project overview for a live build. ASCII block diagram, where records live, main-path I/O and formats.
argument-hint: [optional focus]
disable-model-invocation: true
---

Do not edit any code except writing the overview file at the end.

Use the Explore subagent if helpful. Keep this pass thin. Do not inventory every data structure or map unused packages.

Give a short project overview:
- What the project does
- A plain ASCII block diagram of the main pieces, readable in a terminal on a dark background. No Mermaid, no color.
- Where any customer brief, sample data, or extracted records live
- A short profile of those records: shape, and any bad or surprising cases (missing fields, wrong types, duplicates, empty or truncated files), with one concrete example each. If you cannot inspect them, say so.
- Input and output data and formats on the main path only
- How to run the existing tests: the exact command, where the tests live, and where you found that (the project's CLAUDE.md, README, package.json, Makefile, CI, or similar). If you cannot find a command, say so. Do not run the full suite in this pass.
- A short constraints-and-resources list, drawn from the items above plus any other tools, data, or stated must-nots already visible in the brief or repo. Cite the path or place you found each item. If you cannot find something, say so. Do not invent constraints, and do not write questions that ask the interviewer to list these.

Cite a file path for every claim. If you cannot find something, say so. Do not invent files, types, or fields.

If the user passed a focus, use it only to decide which path is main: $ARGUMENTS

When Explore returns, write that exact overview to notes/project-overview.md and stop. Don't edit anything else.
