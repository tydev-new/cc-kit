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
- Input and output data and formats on the main path only
- How to run the existing tests: the exact command, where the tests live, and where you found that (the project's CLAUDE.md, README, package.json, Makefile, CI, or similar). If you cannot find a command, say so. Do not run the full suite in this pass.
- A short constraints list: tools, data, and stated must-nots already visible in the brief or repo. Cite where you found each one. Do not invent constraints.

Then give 2 or 3 candidate slices for the customer request. Each must be buildable in about 20 minutes and demoable on the real records. Present them as a table:

Slice | Value | Effort | Risk | Files

For each slice, state the approach that fits: plain code, one model call, or an agent loop. The first test is whether the approach solves the customer's actual problem in the request. Among approaches that do, pick the simplest and give one reason. Do not let simplest win over solving the real problem.

Recommend one, say why, and say what would change your pick. Do not choose for me.

Cite a file path for every claim. If you cannot find something, say so. Do not invent files, types, or fields.

When you have the findings, write the overview and the candidate slices to notes/project-overview.md and stop. Don't edit anything else.
