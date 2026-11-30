---
name: explore-slice
description: Map only the code and I/O for the chosen slice, then write the map and up to 4 interviewer questions to a file.
argument-hint: [chosen slice]
disable-model-invocation: true
---

Do not edit any code except writing the map file at the end.

Use the Explore subagent if helpful, with thoroughness medium. Scope: only the code needed for: $ARGUMENTS
Skip unrelated packages. If notes/project-overview.md exists, use it as context and do not repeat the overview.

Time budget: 2 minutes of working time. At the start, run `date +%s` and keep that epoch. Before each later step, run `date +%s` again. Elapsed minutes are (now - start) / 60.

Steps, in order. Check the clock before each step after the first:
1. Read notes/project-overview.md.
2. Read only the code and tests this slice needs.
3. If a task needs a model, confirm model access.
4. Write the card and the detail.

When 2 minutes are used and a step is still left, stop. Ask once, in one line, and do not ask again: 'Slice budget used (2 min). Still left: <the unfinished step>. Continue 3 more minutes, or wrap up now?' If the user says no, or when those 3 extra minutes are gone, write what you have. Mark the notes file, and any section you did not finish, with the words not finished. Do not invent the missing parts.

The chat reply and notes/feature-map.md are the same text. Both start with the summary card. Next, a line whose only characters are three hyphens. Then the detail. Do not put anything before the card, and do not add a second summary after it. The detail below the divider is the backup. Leave it complete.

Summary card. A reader should understand it in about 60 seconds. Use complete, plain sentences. No fragments. No "label: value" shorthand. No arrows. No tables. No diagrams. Wrap near 100 columns. The card is about 15 to 25 lines, counting headings and the blank lines between sections. The divider is not part of that count.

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

**The slice**
What we are mapping in this pass, in sentences.

**What's the issue for this slice**
The part of the customer's problem this slice takes on.

**Our goal**
What done looks like for this slice.

**What the code does today here**
The path through the files that matter, in sentences. No diagram in the card.

**Data problems that matter**
At most three problems that change this slice, numbers first. The rest stay in the detail.

**How we'll check it**
The score check and the pass bar, numbers first. If you are proposing them, end with the recommendation ending. If a file already states them, cite it.

**Open questions**
The feature-detail questions as complete sentences, best first, at most four. If none, say so.

Detail, below the divider. Write the map this skill asks for, in full. Do not drop it, shorten it, or move it into the card. Any ASCII diagram stays here.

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

When you have the findings, write the card, the divider, and the detail (the map and the questions) to notes/feature-map.md, use that same text as the chat reply, and stop. Don't edit anything else.
