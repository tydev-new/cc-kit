---
name: explain
description: Draft a one-screen speaking outline of what was built and why, for the 11-minute explanation.
argument-hint: [optional focus]
disable-model-invocation: true
---

Do not edit any code except writing the outline file at the end. Do not present to the interviewer. Do not send, copy, or upload anything off this machine.

Time budget: 2 minutes of working time. At the start, run `date +%s` and keep that epoch. Before each later step, run `date +%s` again. Elapsed minutes are (now - start) / 60.

Steps, in order. Check the clock before each step after the first:
1. Read the notes and the diff.
2. Write the card and the outline.

When 2 minutes are used and a step is still left, stop. Ask once, in one line, and do not ask again: 'Explain budget used (2 min). Still left: <the unfinished step>. Continue 3 more minutes, or wrap up now?' If the user says no, or when those 3 extra minutes are gone, write what you have. Mark notes/explain.md, and any section you did not finish, with the words not finished. Do not invent the missing parts.

Write a one-screen speaking outline I can talk from, not a script to read verbatim. The one-screen limit applies to the detail under the divider. The card is the part a reader can take in about 60 seconds, and it is not part of that screen.

Use these sources, and say when one is missing:
- This conversation: interviewer Q&A, decisions, and alternatives already discussed
- The Explore notes: notes/project-overview.md (including the candidate slices) and notes/feature-map.md
- The approved plan in notes/plan.md, including the approaches compared and the verification section. Also look in this conversation and under ~/.claude/plans/. Say when notes/plan.md is missing.
- notes/verify-results.md
- The actual change: run git status, git log --oneline -5, and git diff against the starting commit recorded in Setup (the git rev-parse --short HEAD value from the start of the session). If that commit was not recorded, use the commit before this slice's first commit. List untracked files that are part of the change. Do not git add or commit.

If the user passed a focus, use it only to tighten the outline: $ARGUMENTS

The chat reply and notes/explain.md are the same text. Both start with the summary card. Next, a line whose only characters are three hyphens. Then the detail. Do not put anything before the card, and do not add a second summary after it. The detail below the divider is the backup. Leave it complete. The card follows the same rule as the detail: do not invent files, types, fields, answers, or results.

Summary card. A reader should understand it in about 60 seconds. Use complete, plain sentences. No fragments. No "label: value" shorthand. No arrows. No tables. No diagrams. Wrap near 100 columns. The card is about 15 to 25 lines, counting headings and the blank lines between sections. The divider is not part of that count.

Each section is a fixed bold heading alone on its line, then one short paragraph. Put a blank line between sections. Do not drop a heading. Keep each paragraph to one or two sentences and at most two lines. If the card would pass 25 lines, shorten the sentences.

Every section ends with its source in parentheses, as the last words of the paragraph. Use one of these and no other ending:
- File paths the sentences came from, for example (`CUSTOMER.md`, `records/past_decisions.csv`, `priorauth/engine.py`).
- (Our recommendation, based on the sections above)
- (Inference, not stated in any file)
- (Not answered in any file)
Cite paths when a file states it. Use the recommendation ending only when the section is our pick. Use the inference ending when we concluded it and no file states it. Use the last ending when nothing answers it. Do not stack two endings. If the only source is this conversation and no file contains it, use the inference ending. Do not invent a file path.

Numbers come before the explanation. Write "9 of 10 labeled cases agree, so the pass bar holds." Do not write "Agreement: 9/10 -> pass." The score in the card is a number recorded in notes/verify-results.md or printed by a command in this session. Never invent a score.

Only the 3 data problems that change the build go in the card. Every other bad or surprising case stays in the detail.

The ladder, the pick checks, the score check model, and ASCII-only diagrams stay in the detail, in the wording below. Do not rewrite them.

The lines under the headings below are instructions. Do not copy them into the card.

**Customer**
Who they are and what they asked for.

**What was the issue**
The problem, and the slice that was chosen.

**What we built**
What the diff actually contains.

**The demo**
The command to run, and what the audience should see. If you have no command, say so.

**The score and what it means**
The recorded score, numbers first, then what it means for the costly error. If no score was recorded, say so.

**How would you know if this broke**
The check that would go red, and what a person would notice.

**Next steps**
The first next step, then the production loop: what to log, which outputs a person samples, how corrections become new cases for the score check, and a cheaper model only if the score check still passes.

**Questions for the customer**
Questions still worth asking the customer, as complete sentences. The why-not questions stay in the detail. If none are open, say so.

Detail, below the divider. Write the outline this skill asks for, in full. Do not drop it, shorten it, or move it into the card.

The outline, in this order:
1. The need, and the slice I chose (judgement)
2. Why that was the best thing to build in this 45-minute build: the candidate slices I rejected and why, and any interviewer answers that changed the choice
3. What I built, with evidence from the diff and notes/verify-results.md, plus a short demo command I can run. State the score from the score check and the result on the costly error.
4. Risks and tradeoffs of this implementation (design sense), including anything unverified
5. What I would do next, in priority order
If more than one agent was considered and not built, say why, and list it as a next step.
Next steps include the production loop: what to log, which outputs to sample for human review, how corrections become new cases for the score check, and moving to a cheaper model only if the score check still passes.

If the slice uses a model, the risks cover wrong or made-up answers, cost and latency per call, prompt injection from the records, and how a person catches a bad answer.
For an agent, also wrong tool choices and runaway loops.

Then list 3 to 5 hard "why not X?" questions an interviewer is likely to ask, each with a short, honest answer grounded in the code, the plan, or the conversation.
Always include "How would you know if this broke?"
If the slice uses a model or an agent, include "why not one step lower?"

Flag any claim that the diff, a test, a command output, a notes file, or a clear exchange in this conversation does not support. Do not invent files, types, fields, answers, or results.

Use plain language, and plain ASCII if a diagram helps, readable in a terminal on a dark background. No Mermaid, no color.

Write the card, the divider, and the outline to notes/explain.md, use that same text as the chat reply, and stop. Don't edit anything else.
