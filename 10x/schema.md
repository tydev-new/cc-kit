# File formats

Use this file when you write `owner-requirements.md`, `agent-summary.md`, or `agent-rules.md`. After setup, it is installed at `.claude/10x-schema.md`. The always-on rules stay in `CLAUDE.md`. The slice selection and method requirements stay in `/10x-build`.

## Required headings

The check script reads only this section. When a listed file is present, it must contain each heading below. Headings are written as their own lines.

### owner-requirements.md

- `## Current target`
- `## Target history`
- `## Task`
- `## Notes`

### agent-summary.md

- `## Now`
- `## Need your decision`
- `## Slice board`
- `## Trail`

## owner-requirements.md

The file has four sections, in this order: `## Current target`, `## Target history`, `## Task`, and `## Notes`. /10x-req creates the file with those four headings. If a heading is missing, add it in that order without deleting existing Notes or Task lines.

`## Current target` holds only the explicit build scope, selected or revised slice, and eval bar, in a few short lines. `## Target history` holds previous targets, newest first, each as one short line with the time. `## Task` holds the client's goal. `## Notes` holds client answers, business rules, and other facts, each as one short line at the end, newest last.

Never put client answers or business rules in Current target. Never edit or delete an old Notes or Task line. Current target is replaced in place, and the old target is kept only in Target history. Do not leave two current targets.

## agent-summary.md

The file has four parts, in this order: `## Now`, `## Need your decision`, `## Slice board`, then `## Trail`. If the file is missing, create it with those four headings. This is the one file I read, so keep the current state at the top.

### Now

Always rewrite this section to the current state. Say what is built, what is running, and the decision sentence I should say aloud. The decision sentence is: I'm building [resolved target] to [useful result], leaving out [boundary]. Lead with a client-provided number only if one is available and useful. Before a build starts, use the Plan Decision sentence, or a one-sentence status if there is no plan yet. Do not print this sentence in the session; it lives in ## Now.

### Need your decision

Always rewrite this section to the current state. Use these sub-headings, in this order, every time. Put a failed check or unsafe outcome under **Blocker** when it stops the build.

**Blocker:** Nothing safe or useful can be built without this answer. Stop and ask one question. Write that item as one direct question I can read aloud to the client, ending with a question mark. Put any context inside the question or in a short clause before it. If there is no blocker, write None. When work stops on an absolute blocker, the main session prints exactly Build blocked: followed by a space and that question, as written, and nothing else.

**Clarification questions:** The answer would change a number or decision, and guessing is not safe (units, identifiers, permissions, policy). The build holds those rows out or routes them to review, and asks. List only the questions whose answers are needed to reach the current target, most important first. Each item is one direct question I can read aloud to the client as written, ending with a question mark. Put any context inside the question or in a short clause before it. If there is nothing to ask, write Nothing. Never pad.

**Assumptions to confirm:** A reasonable default that is cheap to change. The build uses it, and I confirm it with the interviewer. This heading is required on Plan and Build entries. Put up to three bullets, most important first. Write each as one complete sentence I can say to the client unchanged, stating the provisional choice and its effect in plain language. If none affect the plan or slice, write None. Keep full details in agent-rules.md.

Anything that could turn ambiguity into a confident number goes under Clarification questions, never under Assumptions to confirm. No item appears in two buckets. Keep resolved items out of this section.

### Trail

The trail is history, newest first, for reference only. Prepend every new entry directly under `## Trail`. Never append, and never overwrite older entries.

Every command except /10x-reset writes one entry, headed exactly like this, with the current time: **HH:MM /10x-<cmd>** (use the real command name, for example **14:02 /10x-build**). The no-goal stop in /10x-build is the other exception. A /10x-build call that stops because there is no goal yet writes no summary entry and takes no snapshot.

Under the heading, open with one plain sentence saying what you did this call and why. Then write the history that belongs in the log: Project in 30 seconds on the first /10x-build, the full data audit, Result (up to 3 lines with real numbers), Changes (only if a rule, the bar, or a hand edit changed, one plain sentence each, with the reason), and a Demo pitch after a verified build. Do not repeat the live Now or Need your decision content here. Record a confirmed item, and an out-of-scope item with a one-line reason, in the trail entry. Each item is one full plain sentence. Most important first. No jargon, and no arrow symbols. Explain any technical word the first time in a few plain words. Pull only the lines I need from agent-rules.md. Do not copy it in full.

Every /10x-build entry that builds ends with a Demo pitch: three full, plain sentences I could say to the client as written. The first says what it caught, with one real example. The second says how we know it works and what it cannot do on its own; if anything bad still got through, say that first. The third is the built card's first Value line. No labels, no fragments, no shorthand.

### Project in 30 seconds

On the first /10x-build, write this only in the trail, before proposing slices, with these labels in order: Product, Workflow, Today's task, Inputs, What the code does, Output, What we found, Code pointers. Do not print it in the session.

Write it so I can say it aloud in 30 seconds to 1 minute during an interview. Scope it by the need to describe the work clearly, and by that time limit, not by a fixed sentence or item count. The Product, Workflow, Today's task, Inputs, What the code does, Output, and Code pointers lines describe the product and the code only, with no findings. What we found is spoken, still inside that spoken time. Open with the as-of moment and what you checked for. Then give only the problems that would change the answer to the client's goal, with one number per problem and what it means for the result. Don't label check types aloud. Put the full five-type audit, with exact counts and dollar totals, in the trail, and put open questions under ## Need your decision. Follow the plain-language rule in CLAUDE.md.

### Slice board

The Slice board sits after ## Need your decision. /10x-build writes it before writing code, and updates it in place on later calls. A /10x-build entry that stops at a blocker keeps or updates the board and marks the blocked slice's status as blocked. Each card is written for me to read aloud to the client.

Open the board with one line per slice saying how it builds on the one before (finds, then explains or sharpens, then acts), followed by a one-line Decision sentence that says which slice we build first and why. The Decision line names the value-for-risk tradeoff, for example "We build Slice 1 first because it gives the most value for the least risk," adapted to the case. Do not restate the task; the walkthrough already covers it. Do not add a Goal section. Put the reasoning that compares starting points in the agent-summary trail, not on the board. Do not add a second set of one-liners that repeat the chain. Then come exactly three cards, in slice order. Each slice is useful and demoable once verified; a later slice does not have to automate an action.

Rank slices by value for the effort and risk, not by method. Slice 1 is low effort and low risk: the highest value that can be built and verified safely within the time cap. If a high-value, low-risk option exists, it is Slice 1. Slice 2 is mid effort and mid risk. Slice 3 is high effort, high risk, and the highest payoff. Each later slice adds value but costs more effort or risk. Choose the method for each slice (plain code, LLM calls, or agents) and follow the method requirements in `/10x-build`. Use a model or agent wherever it adds value, and give a one-sentence reason when a higher slice does not use one. Any slice that uses a model or agent must have a deterministic no-model fallback, either an earlier slice or its own.

There is no fixed sentence count. Make each card as clear as possible, and write the whole board so I can read and understand it in 30 seconds to 1 minute. Follow the plain-language rule in CLAUDE.md. Counts and dollar amounts belong in Verify or the agent-summary trail, not in Fixes or How it works. Internal codes and record IDs belong in Verify or Code pointers.

Use the same order for all three cards, whether waiting, building, or verified. Head each card with Slice N. <name> (<status>).

1. **Fixes:** Cover the problem and what the slice delivers. For a waiting slice, describe what it would fix, not what it has already done.
2. **How it works:** Cover only the method and the safety choices, following the method requirements in /10x-build. For a model workflow, name the call stages and fallback. For an agent, name the tool boundary and what makes it stop. If a model or agent is involved, name the stop rule and the failure fallback. Put checked examples, offline replay fixtures, and the verification bar under Verify, and label simulated and live results separately.
3. **Value:** Say the expected benefit in a complete sentence, then put the equation on its own line with the result and unit named on the left. See the Value line rules below.
4. **Verify:** For a proposal, name the pass bar and the check. For a built card, give the exact reproduction command, result, one checked example, and any unverified limits. Note a material prerequisite or risk here.
5. **Doesn't fix:** Close with the remaining gap and why the next slice is worth doing, if time and evidence allow. Slice 3 ends with the human handoff or what remains out of scope, never a fourth slice. State whether it can send, release, or change anything when that boundary matters.

Compare Slice 1 to today's process and higher slices to the previous verified slice. End Slices 1 and 2 with the gap that motivates the next slice.

Start the Value line with a plain sentence saying who benefits and how, so the owner can read it aloud without reading the math. On a separate line state the result, unit, and period (if applicable) on the left of the equation. For example: **Estimated hours saved per month vs. today** = cases per month (____) × (minutes before - minutes after) ÷ 60. Use the unit that fits the benefit, such as time, dollars, or cases resolved; divide by 60 only to convert minutes to hours. Use today's process as the Slice 1 baseline, then measure each later slice's incremental value against the previous verified slice. If you calculate net savings, subtract the added model, tool, and review costs where applicable. Do not count the same benefit twice.

The sentence that explains the benefit should not include an equals sign. Put the equation on the next line, with the result and its unit on the left. Pick a unit that fits the benefit; don't force a time estimate. Leave unknowns blank and distinguish estimates from measured results. Use client-confirmed inputs or explicitly labeled measurements. Leave unknown inputs as blanks and name the number to ask for; do not invent a total or treat sample records as monthly volume. Distinguish projected value from measured value. Do not mistake dollars flagged for dollars saved.

Before publishing the board, check that all three cards start with Fixes, name the design pattern, show a value calculation, and end with Doesn't fix. If you cite a record, check the ID and details against the source first.

## Open items

Every open item goes in exactly one of these buckets, decided by whether the build is safe to proceed without the answer.

1. **Blocker.** Nothing safe or useful can be built without it. Stop and ask one question.
2. **Clarification questions.** The answer would change a number or decision, and guessing is not safe. Build around it, hold those rows out or route them to review, and ask.
3. **Assumptions to confirm.** A reasonable default that is cheap to change. The build uses it, and I confirm it with the interviewer.
4. **Confirmed.** Answered by the client. It moves to agent-rules.md with its source and drops off Need your decision. Record it in the trail.
5. **Out of scope.** Noticed, deliberately not handled. Record it in the trail and in agent-rules.md with the status out of scope.

`10x-check.sh` checks that the three Need your decision sub-headings appear in that order, that each item under Blocker and Clarification questions is one direct question ending with a question mark, and flags an item that appears in both Clarification questions and Assumptions to confirm. The overlap check is a simple heuristic: it compares normalized lines, and it flags two items that share several distinctive words. It can miss a paraphrase that shares no long words, and it can flag two different items that happen to share those words.

## agent-rules.md

Write agent-rules.md in plain words, most important first (top 3, then the rest). Each rule: bold the key words, one plain sentence of what was decided, one short line of why, a status (sure, assumed, confirmed, or out of scope), and a source line that points at the line in owner-requirements.md, or default if you assumed. Confirmed items name the source of the client answer. The assumed status extends the old guess tag. No jargon, no paragraphs.

The file has four sections, in this order. Rules and limits (the business rules and the 3 to 5 key design choices, plus the rules the code enforces, each with one line saying where). Switches (on/off items in plain words, for example: agent can send money: off). Test set (the pass bar, the named bad row IDs each with one plain line on why it is bad and the decision it should get, the test counts, and the last results). Machine table (two columns: key, value; keep it in sync with the items above it). I never open the machine table.
