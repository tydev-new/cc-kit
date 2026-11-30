---
name: design-plan
description: Compare two ways to build the slice, pick with the checks in order, and write a one-screen plan.
argument-hint: [chosen slice]
disable-model-invocation: true
---

You are in plan mode. Do not edit source. Use notes/project-overview.md and notes/feature-map.md if they exist, including the constraints list and any interviewer answers in this conversation. Treat those as given and do not re-ask them.

The slice: $ARGUMENTS

1. Approaches. Give 2 ways to build this slice, 2 or 3 lines each.
Say the approach, its main tradeoff, and when it would be wrong.
Keep the per-task split from Explore.
Each task is plain code, one model call, or an agent loop.
More than one agent only if a single agent cannot do it: the subtasks are truly independent and can run in parallel, or one context cannot hold the work. Name the reason.
Give one reason the lower step falls short.

2. Pick, using these checks in order:
- Solves the problem: does it fix the customer's actual problem in the request, on the real records? Drop any that don't.
- Respects the constraints: each confirmed constraint, or the conflict.
- Simplest: among what's left, the lowest step per task, fewer new pieces, reuses what exists.
Say the pick and why in one line.

3. The plan:
- What we build, and what we deliberately do not
- Files to touch
- Input and output data and formats
- The decision the slice makes and its costly error, from the overview
- For each task that uses a model, name where the call is
- Name its output schema and how it is checked
- Name its fallback on bad output, failure, or timeout
- Cap its cost, time, and steps. Read-only tools for an agent.
- New checks: 1 to 3. Exact command and expected result. The score check is one of them.
- The score check is the slice's one eval, for every slice, model or not. It is a small script or test in the repo that runs the slice over the real records, or the labeled subset, and prints agreement with ground truth, for example 9 of 10 agree.
- Keep the score check small: under about 20 lines and at most 10 labeled cases. If no ground truth exists, use 5 hand-labeled cases and call them draft truth.
- Tie the pass bar to the costly error, for example zero wrong approvals and at most 1 wrong denial.
- Include some bad or surprising records in the cases, not only easy ones.
- Check end to end. Add a per-step check only when the slice really chains steps, such as parse, decide, act. Keep the total within the 1 to 3. Judge a decision step on the input it was given.
- If a task uses a model, keep unit tests with the model and tools faked. The score check runs against the live model.
- For an agent, the score check also checks the path: tools called, within caps, stopped cleanly.
- For more than one agent, the score check also checks the handoffs between agents and caps across the whole run.
- Existing tests and baseline failures
- Risks and unknowns
If a model task cannot name its guardrails, use the lower step if it still solves the problem; otherwise shrink the slice.

If one question is still open and the answer would change the plan, list it with a default: "Open: X. Assuming Y." Do not ask the interviewer yourself. Wait; the user will decide whether to ask.

Use plain ASCII diagrams only if they help, readable in a terminal on a dark background. No Mermaid, no color.
Cite a file path for every claim. If you cannot find something, say so. Do not invent files, types, or fields.

Keep it to one screen. Stop when the plan is written and wait for approval. Do not start implementation.
