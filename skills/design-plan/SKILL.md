---
name: design-plan
description: Write a tight implementation plan and a short verification section, plus questions for the interviewer about those checks.
argument-hint: [chosen approach]
disable-model-invocation: true
---

You are in plan mode. Do not edit source or write code. Use the Explore notes if they exist: notes/project-overview.md and notes/feature-map.md. Plan only the approach already chosen: $ARGUMENTS

Write a short plan that includes:
- The thin slice we will build, and what we will not build
- The files we expect to touch
- Input and output data and formats for this slice
- A short verification section, not a full test plan: success criteria, which existing tests to run, and 1 to 3 checks for the new behavior. For the existing tests, use the exact command and any slice-related tests from the Explore notes. Do not invent a new command. If a baseline run has already produced results, include them. Treat already-failing tests as known, not as work for this slice, unless they block the slice or the interviewer wants them fixed.
- Risks or remaining unknowns

Then add 2 or 3 questions for the interviewer about that verification section, only ones that would change the checks. Cover, if relevant:
- Whether these are the right checks
- Whether any check should be added or dropped
- Whether a specific test input or dataset is required

Do not repeat the Design A questions about alternatives, extra resources, or broader constraints. Do not treat unanswered questions as facts.

Use plain ASCII diagrams if a diagram helps, readable in a terminal on a dark background. No Mermaid, no color.
Cite a file path for every claim. If you cannot find something, say so. Do not invent files, types, or fields.

Keep the plan short enough to review in a few minutes. Stop when the plan and questions are written and wait for the interviewer's answers. Do not start implementation.
