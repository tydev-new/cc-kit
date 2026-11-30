---
name: explore-overview
description: Thin project overview for a live build, ending with 2 or 3 candidate slices and a recommendation.
argument-hint: [customer request]
disable-model-invocation: true
---

Do not edit any code except writing the overview file at the end.

Use the Explore subagent if helpful, with thoroughness quick. Keep this pass thin. Do not inventory every data structure or map unused packages.

The customer request: $ARGUMENTS

Give a short project overview:
- What the project does
- A plain ASCII block diagram of the main pieces, readable in a terminal on a dark background. No Mermaid, no color.
- Where any customer brief, sample data, or extracted records live
- A short profile of those records: shape, and any bad or surprising cases (missing fields, wrong types, duplicates, empty or truncated files), with one concrete example each. If you cannot inspect them, say so.
- Ground truth: any historical decisions, labels, or expected outputs in the records, such as a past decisions file. Name the file and field. If there are none, say so, and plan to hand-label a few cases as draft truth.
- Input and output data and formats on the main path only
- How to run the existing tests: the exact command, where the tests live, and where you found that (the project's CLAUDE.md, README, package.json, Makefile, CI, or similar). If you cannot find a command, say so. Do not run the full suite in this pass.
- A short constraints list: tools, data, and stated must-nots already visible in the brief or repo. Cite where you found each one. Do not invent constraints.

Then give 2 or 3 candidate slices for the customer request. Each must be buildable in about 20 minutes and demoable on the real records. Present them as a table:

Slice | Value | Effort | Risk | Approach | Files

Approach is the step per task: plain code, one model call, an agent loop, or more than one agent.

For each candidate slice, state the decision it makes and which wrong answer costs more, for example a wrong approval or a wrong denial. Take it from the brief, or say it is unknown.

For each candidate slice, list its tasks.
For each task, use the lowest step that does the job on the real records.
Plain code first.
A single model call if plain code cannot.
An agent loop only if one call is still not enough.
More than one agent only if a single agent cannot do it: the subtasks are truly independent and can run in parallel, or one context cannot hold the work. Name the reason.
Give one reason why the lower step falls short.

Recommend one, say why, and say what would change your pick. Do not choose for me.

Cite a file path for every claim. If you cannot find something, say so. Do not invent files, types, or fields.

When you have the findings, write the overview and the candidate slices to notes/project-overview.md and stop. Don't edit anything else.
