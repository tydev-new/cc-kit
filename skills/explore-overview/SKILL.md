---
name: explore-overview
description: Thin project overview for a live build, ending with 2 or 3 candidate slices and a recommendation.
argument-hint: [customer request]
disable-model-invocation: true
---

Do not edit any code except writing the overview file at the end.

Use the Explore subagent if helpful, with thoroughness quick. Keep this pass thin. Do not inventory every data structure or map unused packages.

Time budget: 3 minutes of working time. At the start, run `date +%s` and keep that epoch. Before each later step, run `date +%s` again. Elapsed minutes are (now - start) / 60. This pass reads only the brief, the README, the main code path, and samples of the record files (a few rows or records from each file, not the full file).

Steps, in order. Check the clock before each step after the first:
1. Read the brief.
2. Read the README.
3. Read the main code path.
4. Sample the record files. Do not read a record file through to the end.
5. Write the card and the detail.

When 3 minutes are used and a step is still left, stop. Ask once, in one line, and do not ask again: 'Overview budget used (3 min). Still left: <the unfinished step>. Continue 3 more minutes, or wrap up now?' If the user says no, or when those 3 extra minutes are gone, write what you have. Mark the notes file, and any section you did not finish, with the words not finished. Do not invent the missing parts.

The customer request: $ARGUMENTS

The chat reply and notes/project-overview.md are the same text. Both start with the summary card. Next, a line whose only characters are three hyphens. Then the detail. Do not put anything before the card, and do not add a second summary after it. The detail below the divider is the backup. Leave it complete.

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

**Customer**
Who they are and what they asked for.

**What's the issue**
The problem in their operation, as stated.

**Our goal**
The outcome this build is for.

**What the code does today**
What the program does on the main path. Name the entry point in the sentence.

**Data problems that change the build**
At most three problems that change the build, numbers first. If none change the build, say that and cite what you inspected. If you could not inspect the records, say so.

**Ground truth**
Historical decisions, labels, or expected outputs, with the file and field. If no file states one, say so, and say the draft is 5 hand-labeled cases.

**What we'll build first**
The one slice you recommend, the costly error, and the score check with its pass bar. Phrase it as a recommendation. End with (Our recommendation, based on the sections above).

**Additional questions for the customer**
Questions whose answers would change the slice, as complete sentences. If none, say so.

Detail, below the divider. Write the overview this skill asks for, in full. Do not drop it, shorten it, or move it into the card. The ladder and any ASCII diagram stay here.

Give a short project overview:
- What the project does
- A plain ASCII block diagram of the main pieces, readable in a terminal on a dark background. No Mermaid, no color.
- Where any customer brief, sample data, or extracted records live
- A short profile of those records: shape, and any bad or surprising cases (missing fields, wrong types, duplicates, empty or truncated files), with one concrete example each. If you cannot inspect them, say so.
- Ground truth: any historical decisions, labels, or expected outputs in the records, such as a past decisions file. Name the file and field. If there are none, say so, and plan to hand-label 5 cases as draft truth.
- Input and output data and formats on the main path only
- How to run the existing tests: the exact command, where the tests live, and where you found that (the project's CLAUDE.md, README, package.json, Makefile, CI, or similar). If you cannot find a command, say so. Do not run the full suite in this pass.
- A short constraints list: tools, data, and stated must-nots already visible in the brief or repo. Cite where you found each one. Do not invent constraints.

Then give 2 or 3 candidate slices for the customer request. Each must be buildable in the 11 minute build and demoable on the real records. Present them as a table:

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

When you have the findings, write the card, the divider, and the detail (the overview and the candidate slices) to notes/project-overview.md, use that same text as the chat reply, and stop. Don't edit anything else.
