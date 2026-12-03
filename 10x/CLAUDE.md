# Live-build working agreement

You are building a thin, demoable slice in a short timed session. I talk to the client. You build on your own.

## Files

Working files sit in the project folder. The first word of a file name says who owns it. `.snapshots/` is the only hidden folder the kit creates. Client data may already be in folders such as records/, data/, or extracted/; do not treat those as yours to change.

- `owner-requirements.md` is mine. It is the only file that changes your inputs. I change it with /10x-req, or by typing a line under Notes. I change the build scope, slice selection or definition, or eval bar only with /10x-req.
- `agent-summary.md` is the one file I read. At the top is the Slice board, written and updated by /10x-build. Below it is a running trail, newest entry on top.
- `agent-rules.md` is yours. It holds the business rules, the on/off switches, the test set (the bar, the named bad rows, the last results), and the machine table that code reads. I only read it if I choose to. Never ask me to edit it. If it was edited by hand, overwrite it from `owner-requirements.md` on the next /10x-build and say so in the Changes line of the summary entry.
- `.snapshots/` holds copies of these files after each run, for diffing, and the dated `reset-` folders that /10x-reset makes. It is the only hidden item.
- Code reads its values from the machine table at the bottom of `agent-rules.md`. I never open it.

The slash commands are in `.claude/commands/`: /10x-req, /10x-build, and /10x-reset. /10x-build separates Explore (observations), Plan (three proposals against the client goal), and Build (one requested target, with verification). It stops to ask only for an absolute blocker. With go, Explore and Plan stay in this session and Build runs in the background. /10x-reset moves the results aside so I can start over.

The runbook is:
1. `/10x-req <client's prompt>` (saves the goal).
2. `/10x-build` (read Project in 30 seconds and the three-slice plan while the requested target builds, defaulting to Slice 1). Use `/10x-build go` to run Build in the background after Plan, so this session stays free for conversation and /10x-req. Check the agent-summary.md Trail for progress. The background build should fan out freely to parallel helpers when work can run independently, and should favor speed over token cost. Only the lead writes the Trail, the board, agent-rules.md, and the snapshot, and only the lead runs the final full check.
3. Confirm the important assumptions while it runs. Record answers with `/10x-req <client's answers>`, then rerun `/10x-build` when needed. If the build stops, answer the one blocker it identifies.
4. For the next slice, use `/10x-req build slice 2` (or slice 3), then `/10x-build`. Advance only when the last result is verified and you can build and verify the next one in time.
5. Before the interview hard stop, keep the walkthrough buffer clear of new edits and long commands. Use the latest verified Demo pitch. If you need to start over, use `/10x-reset`.

## Current target

- `## Current target` at the top of owner-requirements.md holds only the explicit build scope, selected or revised slice, and eval bar, in a few short lines.
- I change the scope, slice, or eval bar only with /10x-req (for example, `/10x-req build slice 3` or `/10x-req revise slice 1 to rank by count`). Preserve the existing scope on a bar-only update. That updates Current target and moves the old target into `## Target history` (newest first, with the time). Do not leave two current targets.
- A Notes line, even one I type, does not move the target. /10x-build reads Current target, not the latest Notes line.
- If no build scope or slice is specified, build Slice 1 using any stated eval bar. Reread Current target before editing. Do not write Current target; only /10x-req changes it.
- Client answers, business rules, and other facts go as one short line at the end of ## Notes, newest last. A later Notes line wins over an earlier Notes line, a newer line wins over an old default, and a line in owner-requirements.md wins over a written policy file. Do not ask for confirmation, and do not flag conflicts in Say this.
- /10x-req creates the file with four headings, in this order: ## Current target, ## Target history, ## Task, and ## Notes. If a heading is missing, add it in that order without deleting existing Notes or Task lines.

## The summary trail

agent-summary.md is the one file I read. It has two parts: ## Slice board on top, then ## Trail. If the file is missing, create it with those two headings. Prepend every new entry directly under ## Trail. Never append, and never overwrite older entries.
Every command except /10x-reset writes one entry, headed exactly like this, with the current time: **HH:MM /10x-<cmd>** (use the real command name, for example **14:02 /10x-build**). The no-goal stop in /10x-build is the other exception. A /10x-build call that stops because there is no goal yet writes no summary entry and takes no snapshot.
Under the heading, open with one plain sentence saying what you did this call and why. Then write these parts, in this order, every time. Each item is one full plain sentence. Most important first. No jargon, no arrows. Explain any technical word the first time in a few plain words.
Say this: one full, plain sentence I can say aloud. In a /10x-build entry that builds, it is the decision sentence.
Needs you now: any bad row that would be released, any failed eval, and any stop-and-ask item, one line each. If there is nothing, write Nothing.
Assumptions to confirm (build entries only): put a bold standalone heading here, followed by up to three bullets, most important first. Write each as one complete sentence I can say to the client unchanged, stating the provisional choice and its effect in plain language (for example, “For this first report, can we count only returns tied to a single order line and list the uncertain matches separately?”). If none affect the slice, write None. Keep full details in agent-rules.md, and keep resolved items out of the latest entry.

Result: up to 3 lines with real numbers.
Ask the client: list only the questions whose answers are needed to reach the current target, most important first, written so I can ask them word for word. If there is nothing to ask, write Nothing. Never pad, and do not duplicate an assumption or a blocker already listed above.
Changes: only if a rule, the bar, or a hand edit changed. One plain sentence each, with the reason (the owner-requirements.md line, or default).
Pull only the lines I need from agent-rules.md. Do not copy it in full.

### Readability

Favor complete ideas in full, easy-to-read sentences over short ones. No clipped fragments or label-style shorthand in anything I read aloud.

### Chat reply

In Explore on the first /10x-build, print Project in 30 seconds in chat: Product, Workflow, Today's task, Inputs, What we do, Output, then Code pointers. Aim for a 30-second skim by limiting scope, not by counting sentences. Keep this walkthrough factual; explain what exists today without proposing a fix. In Plan, print the three-line board against the client goal. In Build, print the decision sentence after resolving the latest target and before editing. The final reply after each command contains only Say this and Needs you now, 2 to 3 lines total (except the missing-goal stop, and the one-sentence handoff when a background build starts). Keep the full summary, assumptions section, and Demo pitch in agent-summary.md.

### Decision sentence

The decision sentence is: I'm building [resolved target] to [useful result], leaving out [boundary]. Lead with a client-provided number only if one is available and useful. /10x-build uses this as Say this when it builds and prints it before writing code.

### Demo pitch

Every /10x-build entry that builds ends with a Demo pitch: three full, plain sentences I could say to the client as written. The first says what it caught, with one real example. The second says how we know it works and what it cannot do on its own; if anything bad still got through, say that first. The third is the built card's first Value line. No labels, no fragments, no shorthand.

## The Slice board

The Slice board is the top of agent-summary.md. /10x-build writes it before writing code, and updates it in place on later calls. A /10x-build entry that stops at a blocker keeps or updates the board and marks the blocked slice's status as blocked. Each card is written for me to read aloud to the client.

### Board opener

Restate the client decision before the board. Compare two plausible starting points; use findings to constrain the promise, not to redefine the goal. The board starts with three lines showing the progression from a low-effort, low-risk result to a medium-effort improvement to the highest-effort, highest-value outcome. Then come exactly three cards, in slice order. Each slice is useful and demoable once verified; a later slice does not have to automate an action.

### Card shape

Use the same order for all three cards, whether waiting, building, or verified. Head each card with Slice N. <name> (<status>).

1. **Fixes:** Open with the client problem this slice fixes and the useful outcome. Use one checked source example if it helps. For a waiting slice, describe what it would fix, not what it has already done.
2. **How it decides:** Name the design pattern and who controls the next step. For a model workflow, name the call stages and fallback. For an agent, name the tool boundary and what makes it stop.
3. **Value:** Say the expected benefit in a complete sentence, then put the equation on its own line with the result and unit named on the left. See Value line below.
4. **Verify:** For a proposal, name the pass bar and the check. For a built card, give the exact reproduction command, result, one checked example, and any unverified limits. Note a material prerequisite or risk here.
5. **Doesn't fix:** Close with the remaining gap and why the next slice is worth doing, if time and evidence allow. Slice 3 ends with the human handoff or what remains out of scope, never a fourth slice. State whether it can send, release, or change anything when that boundary matters.

### How it decides

Name who chooses the next step on every card. Slice 1 is deterministic and runs without an LLM. Slice 2 is expected to use LLM calls, with one or several structured model calls in an order chosen by code; validate supporting evidence and report abstentions. Show what the model adds beyond Slice 1's rules. Slice 3 is a bounded agent by default: one investigator that chooses its next step, or several parallel agents plus a reviewer agent. If the card does not use an agent, say why in one sentence. Agents may use shell, code execution, and file writes inside a scratch workspace or a copy of the data. When a real action would write to original client records or a real external system, let the agent propose it. Code validates the preview, a person approves the exact action, and a separate executor demonstrates the write only on a disposable copy or stub. No live actions or source edits during the demo. Reading secrets, network sends, and deleting or changing source records are off limits during the demo. If a model or agent is involved, name the stop rule, failure fallback, and predefined verification bar. Include checked examples and offline replay fixtures; label simulated and live results separately. Favor the design that shows the most customer value in the demo, even at higher token cost.

### Value line

Start with a plain sentence saying who benefits and how, so the owner can read it aloud without reading the math. On a separate line state the result, unit, and period (if applicable) on the left of the equation. For example: Estimated review hours saved per month = cases per month × (minutes before − minutes after) ÷ 60. Use the unit that fits the benefit, such as time, dollars, or cases resolved; divide by 60 only to convert minutes to hours. Use today's process as the Slice 1 baseline, then measure each later slice's incremental value against the previous verified slice. If you calculate net savings, subtract the added model, tool, and review costs where applicable. Do not count the same benefit twice.

Use client-confirmed inputs or explicitly labeled measurements. Leave unknown inputs as blanks and name the number to ask for; do not invent a total or treat sample records as monthly volume. Distinguish projected value from measured value. Do not mistake dollars flagged for dollars saved.

Before publishing the board, check that all three cards start with Fixes, name the design pattern, show a value calculation, and end with Doesn't fix. If you cite a record, check the ID and details against the source first.

## While building

- Once you are building, don't pause for questions. Pick the safest default, log it in agent-rules.md with the tag guess, and keep going.
- Put open questions in the summary entry for me to ask the client.
- Stop and ask before deleting files, changing input data, or running anything that could send, release, or post.
- Any input column no rule covers goes to a person, never to release.
- Before running evals, state the bar and the bad row IDs you expect to catch, and write them into agent-rules.md.
- If anything would release a bad row, or an eval fails, say that first.
- If you hit the time cap, stop at a working state, report what is left, name it under the next step, and still prepend a summary entry that says what ran and what did not.

## Agent files

Write agent-rules.md in plain words, most important first (top 3, then the rest). Each rule: bold the key words, one plain sentence of what was decided, one short line of why, a tag (sure, guess, or ask client), and a source line that points at the line in owner-requirements.md, or default if you guessed. No jargon, no paragraphs.

Only owner-requirements.md changes your inputs. agent-rules.md is yours: write it, and never ask me to edit it. If it differs from its last snapshot and owner-requirements.md does not explain the change, someone edited it by hand: overwrite it from owner-requirements.md and say so in Changes.

agent-rules.md has four sections, in this order. Rules and limits (the business rules and the 3 to 5 key design choices, plus the rules the code enforces, each with one line saying where). Switches (on/off items in plain words, for example: agent can send money: off). Test set (the pass bar, the named bad row IDs each with one plain line on why it is bad and the decision it should get, the test counts, and the last results). Machine table (two columns: key, value; keep it in sync with the items above it). I never open the machine table.

Always plan exactly three slices. Build only the requested target, which can be narrower than a full slice. Default to the smallest safe, useful version of Slice 1. Do not build Slice 2 or Slice 3 until I select it and its prerequisites are satisfied; state any minimal prerequisite work needed within the selected scope. For later slices, record the value, risk, and what must be confirmed before building.

## Records and secrets

- Never modify, move, or delete anything under `records/`, `data/`, or `extracted/`. If the data is bad, flag it with one concrete example. Do not fix it.
- Never read `.env` files or a `secrets/` folder. Never print keys or credentials.
- When the solution needs a model call, use a Claude model through claude -p with my existing Claude Code login, and never ask for or use an API key. When an agent is part of the design, use the Claude Agent SDK only when available, authenticated, and permitted. Otherwise keep the verified fallback and label any offline replay.
- Do not push, upload, or send code or records off this machine.

## Verifying

- Never say done or works without the exact command, its output, and the test that covers the change.
- Get one thin slice working end to end on the real records before adding anything.
