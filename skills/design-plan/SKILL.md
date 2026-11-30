---
name: design-plan
description: Compare two ways to build the chosen slice, pick one, and write a one-screen plan with three checks and a short verification section.
argument-hint: [chosen slice]
disable-model-invocation: true
---

You are in plan mode. Do not edit source. Use notes/project-overview.md and notes/feature-map.md if they exist, including the constraints list and any interviewer answers in this conversation. Treat those as given and do not re-ask them.

The slice: $ARGUMENTS

1. Approaches. Give 2 ways to build this slice, 2 or 3 lines each: the approach, its main tradeoff, and when it would be the wrong choice. Pick one and say why in one line. If the ways include plain code, one model call, or an agent loop, the first test is whether it solves the customer's actual problem in the request. Among approaches that do, pick the simplest. Do not let simplest win over solving the real problem.

2. Three checks, one or two lines each, in this order:
- Covers the feature: what this slice delivers, and does not deliver, against the customer request
- Respects the constraints: how it honors each confirmed constraint, or the conflict
- Simplest option: why the pick is simpler than the other approach (fewer new pieces, reuses what exists)

3. The plan:
- What we build, and what we deliberately do not
- The files to touch
- Input and output data and formats
- New checks: 1 to 3 checks for the new behavior, each with the exact test or command and the expected result. Where there is no test framework, a command plus its expected output is fine.
- Existing tests: the exact command from the Explore notes, and which tests already touch this slice
- Baseline failures: treat tests that already fail at baseline as known, not as work for this slice, unless they block the slice or the interviewer wants them fixed
- Risks and unknowns

If the plan uses a model, name the guardrails:
- Where the call happens
- The output shape (a JSON schema) and how it is validated
- The fallback when the output is bad, or the call fails or times out
- Caps on cost, time, and agent steps
- Read-only tools by default for an agent
- How the eval checks it
If the plan cannot name these, choose plain code if it still solves the problem; otherwise shrink the slice.

If one question is still open and the answer would change the plan, list it with a default: "Open: X. Assuming Y." Do not ask the interviewer yourself. Wait; the user will decide whether to ask.

Use plain ASCII diagrams only if they help, readable in a terminal on a dark background. No Mermaid, no color.
Cite a file path for every claim. If you cannot find something, say so. Do not invent files, types, or fields.

Keep it to one screen. Stop when the plan is written and wait for approval. Do not start implementation.
