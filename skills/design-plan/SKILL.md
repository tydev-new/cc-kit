---
name: design-plan
description: Compare two ways to build the slice, pick with the checks in order, and write a one-screen plan. After approval, save it to notes/plan.md.
argument-hint: [chosen slice]
disable-model-invocation: true
---

You are in plan mode while you draft. Do not edit source, and do not write notes/plan.md yet. Plan mode cannot write files. Use notes/project-overview.md and notes/feature-map.md if they exist, including the constraints list and any interviewer answers in this conversation. Treat those as given and do not re-ask them.

Time budget: 2 minutes of working time. At the start, run `date +%s` and keep that epoch. Before each later step, run `date +%s` again. Elapsed minutes are (now - start) / 60. Time spent waiting for the user does not count. When you stop to wait, record the epoch, and when you resume, subtract that wait from the elapsed time.

Steps, in order. Check the clock before each step after the first:
1. Read the explore notes.
2. Compare two approaches and pick.
3. Write the card and the detail, and show them.
4. Wait for approval. This wait does not count.
5. Write notes/plan.md.

When 2 minutes of working time are used and a step is still left, stop. Ask once, in one line, and do not ask again: 'Plan budget used (2 min). Still left: <the unfinished step>. Continue 3 more minutes, or wrap up now?' If the user says no, or when those 3 extra minutes are gone, write what you have. If they have approved, notes/plan.md still gets written, and it is marked not finished where the plan is thin. Do not invent the missing parts. Do not start implementation.

The slice: $ARGUMENTS

The chat reply starts with the summary card. Next, a line whose only characters are three hyphens. Then the detail. Do not put anything before the card, and do not add a second summary after it. The detail below the divider is the backup. Leave it complete. notes/plan.md is written only after approval, and it is that same approved text.

Summary card. A reader should understand it in about 60 seconds. Use complete, plain sentences. No fragments. No "label: value" shorthand. No arrows. No tables. No diagrams. Wrap near 100 columns. The card is about 15 to 25 lines, counting headings and the blank lines between sections. The divider is not part of that count. The one-screen limit applies to the detail under the divider. The card is not part of that screen.

Each section is a fixed bold heading alone on its line, then one short paragraph. Put a blank line between sections. Do not drop a heading. Keep each paragraph to one or two sentences and at most two lines. If the card would pass 25 lines, shorten the sentences.

Every section ends with its source in parentheses, as the last words of the paragraph. Use one of these and no other ending:
- File paths the sentences came from, for example (`CUSTOMER.md`, `records/past_decisions.csv`, `priorauth/engine.py`).
- (Our recommendation, based on the sections above)
- (Inference, not stated in any file)
- (Not answered in any file)
Cite paths when a file states it. Use the recommendation ending only when the section is our pick. Use the inference ending when we concluded it and no file states it. Use the last ending when nothing answers it. Do not stack two endings. If the only source is this conversation and no file contains it, use the inference ending. Do not invent a file path.

Numbers come before the explanation. Write "9 of 10 labeled cases agree, so the pass bar holds." Do not write "Agreement: 9/10 -> pass."

Only the 3 data problems that change the build go in the card. A problem changes the build when it would change the slice, the files, or the checks. If more than three would, keep the three with the biggest effect. Every other bad or surprising case stays in the detail. Lead with the count, then say why it changes the build.

The score check is the slice's one eval, for every slice. It runs the slice on the real records, or the labeled subset, and prints agreement with ground truth. The pass bar is tied to the costly error, the wrong answer that costs more. Never invent a score. The ladder, the pick checks, the score check model, and ASCII-only diagrams stay in the detail, in the wording below. Do not rewrite them.

The lines under the headings below are instructions. Do not copy them into the card.

**Customer and goal**
Who the customer is and the outcome this plan serves.

**The plan in one paragraph**
What we will build and what we will not, in one paragraph. End with the recommendation ending.

**Approach and why not one step lower**
The pick, and the one reason the next step down the ladder falls short. End with the recommendation ending.

**Steps**
The tasks in order, each a sentence, and whether it is plain code, one model call, or an agent loop. Put counts and caps before the reason.

**How we'll check it**
The score check and the pass bar, numbers first. Tie the bar to the costly error.

**Risks**
The risks that could make the score check fail.

**Open questions**
The open question and its default, as complete sentences, or say there is none.

Detail, below the divider. Write the plan this skill asks for, in full. Do not drop it, shorten it, or move it into the card. The ladder, the pick checks, the score check model, and any ASCII diagram stay here.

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

Keep it to one screen. Show the plan and wait for approval. Do not start implementation.

When the user approves the plan, or exits plan mode with the plan accepted, write the approved plan to notes/plan.md and then stop. The file starts with the summary card, then a line whose only characters are three hyphens, then the detail. If the approval changes a line, the file has that change. The last chat reply is that same text. Do not start implementation.
