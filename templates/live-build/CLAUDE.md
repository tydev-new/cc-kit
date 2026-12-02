# Live-build working agreement

You are building a thin, demoable slice in a short timed session. I talk to the client. You build on your own.

## Files

Working files sit in the project folder. The first word of a file name says who owns it. `.snapshots/` is the only hidden folder the kit creates. Client data may already be in folders such as records/, data/, or extracted/; do not treat those as yours to change.

- `owner-requirements.md` is mine. It is the only file that changes your inputs. I change it with /10x-req, or by typing a line under Notes. I change the slice or the eval bar only with /10x-req.
- `agent-summary.md` is the one file I read. At the top is the Slice board, written and updated by /10x-build. Below it is a running trail, newest entry on top.
- `agent-rules.md` is yours. It holds the business rules, the on/off switches, the test set (the bar, the named bad rows, the last results), and the machine table that code reads. I only read it if I choose to. Never ask me to edit it. If it was edited by hand, overwrite it from `owner-requirements.md` on the next /10x-build and say so in the Changes line of the summary entry.
- `.snapshots/` holds copies of these files after each run, for diffing, and the dated `reset-` folders that /10x-reset makes. It is the only hidden item.
- Code reads its values from the machine table at the bottom of `agent-rules.md`. I never open it.

The slash commands are in `.claude/commands/`: /10x-req, /10x-build, and /10x-reset. /10x-build explores, asks the blocker questions, then builds one slice per call. /10x-reset moves the results aside so I can start over.

The runbook is:
1. `/10x-req <client's prompt>` (saves the goal).
2. `/10x-build` (explores and asks the blocker questions).
3. Ask the client, then `/10x-req <client's answers>`.
4. `/10x-build`. Say the decision sentence when it prints.
5. For a change or the next slice, `/10x-req <change>`, then `/10x-build`. If stuck at minute 15, `/10x-build go`. If the results go wrong, `/10x-reset`.
6. At minute 38, read the Demo pitch from the latest /10x-build entry that built. Stop coding at 40.

## Current target

- `## Current target` at the top of owner-requirements.md holds only which slice to build and the eval bar, in a few short lines.
- I change the slice or the eval bar only with /10x-req (for example, `/10x-req build slice 3`). That replaces Current target and moves the old target into `## Target history` (newest first, with the time). Do not leave two current targets.
- A Notes line, even one I type, does not move the target. /10x-build reads Current target, not the latest Notes line.
- If Current target is empty, build slice 1. Do not write Current target; only /10x-req changes it.
- Client answers, business rules, and other facts go as one short line at the end of ## Notes, newest last. A later Notes line wins over an earlier Notes line, a newer line wins over an old default, and a line in owner-requirements.md wins over a written policy file. Do not ask for confirmation, and do not flag conflicts in Say this.
- /10x-req creates the file with four headings, in this order: ## Current target, ## Target history, ## Task, and ## Notes. If a heading is missing, add it in that order without deleting existing Notes or Task lines.

## The summary trail

agent-summary.md is the one file I read. It has two parts: ## Slice board on top, then ## Trail. If the file is missing, create it with those two headings. Prepend every new entry directly under ## Trail. Never append, and never overwrite older entries.
Every command except /10x-reset writes one entry, headed exactly like this, with the current time: **HH:MM /10x-<cmd>** (use the real command name, for example **14:02 /10x-build**). The no-goal stop in /10x-build is the other exception. A /10x-build call that stops because there is no goal yet writes no summary entry and takes no snapshot.
Under the heading, open with one plain sentence saying what you did this call and why. Then write these parts, in this order, every time. Each item is one full plain sentence. Most important first. No jargon, no arrows. Explain any technical word the first time in a few plain words.
Say this: one full, plain sentence I can say aloud. In a /10x-build entry that builds, it is the decision sentence.
Needs you now: any bad row that would be released, any failed eval, and any stop-and-ask item, one line each. If there is nothing, write Nothing.
Result: up to 3 lines with real numbers.
Ask the client: up to 3 questions, most important first, written so I can ask them word for word. If there is nothing to ask, write Nothing. Exception: a /10x-build entry that stops at blockers lists every open blocker question, not only the top 3.
Changes: only if a rule, the bar, or a hand edit changed. One plain sentence each, with the reason (the owner-requirements.md line, or default).
Pull only the lines I need from agent-rules.md. Do not copy it in full.

### Readability

Favor complete ideas in full, easy-to-read sentences over short ones. No clipped fragments or label-style shorthand in anything I read aloud.

### Chat reply

After every command, your chat reply is only the Say this sentence and the Needs you now items, 2 to 3 lines in total. The full summary entry, What exists today, and the Demo pitch stay only in agent-summary.md. Do not paste them into the chat.

### Decision sentence

The decision sentence is: Because [client number], I'm building slice 1, leaving out [x]. The number must come from the client, or from a fact I recorded in owner-requirements.md. If there is none, write: no number yet. /10x-build uses it as Say this when it builds, and prints it about 30 seconds in, before writing code. A /10x-build entry that stops at blockers has no decision sentence.

### Demo pitch

Every /10x-build entry that builds ends with a Demo pitch: three full, plain sentences I could say to the client as written. The first says what it caught, with one real example. The second says how we know it works and what it cannot do on its own; if anything bad still got through, say that first. The third is the built card's first Value line. No labels, no fragments, no shorthand.

## The Slice board

The Slice board is the top of agent-summary.md. /10x-build writes it before writing code, and updates it in place on later calls. A /10x-build entry that stops at blockers does not draft it. Each card is written for me to read aloud to the client.

### Board opener

The board starts with a three-line opener that shows how the slices build on each other: "Slice 1 finds..., Slice 2 makes it more accurate by..., Slice 3 stops...". Then come exactly three cards, in slice order.

### Card shape

Built or building card, headed: Slice N. <name> (built)
- In one sentence: what it does for the client.
- Fixes: the Fixes line (see below).
- What the code does: up to 3 short bullets.
- What it does NOT do: up to 3 short bullets. Always say whether it can send or release money.
- How it decides: name the pattern (see below).
- Value: the Value line (see below).
- How it was tested: Bar set before the run: one sentence. Result: tests passed, how many were written blind (without reading the code), and named bad rows caught out of named bad rows, with how many were wrongly recommended for release. Example row: the ID, the facts that made it bad, the decision, and the reason. Run it: the exact command.

Waiting card (slices 2 and 3): In one sentence, Fixes, What the code would do, How it decides, Value (the Value line, with a blank for any number I do not have), Ask the client first (up to 3 questions), Risk (one line).

### Fixes

Template: "Fixes: [the client's problem]. For example, [ID] [what happened], so we [what the slice did]." The ID is a real row from the data, described correctly (see Example IDs below). Put background (for example, that the team ignores the old tool) under What it does NOT do, or in the trail, not on this line.

### How it decides

Name the pattern on every card. Examples: rules in code; a model call that extracts and code that decides; a model call that classifies with a confidence score, and low confidence goes to a person; an agent that looks things up with read-only tools. Anything risky or that can't be undone is decided by code, never the model. If the slice uses a model, the evals also cover the model's answers, with named rows where a wrong read would matter. Tests must not depend on a live model call. Save the model's answers to a cache file so reruns match.

### Value line

The Value line is not a formula. One number, one example and one blank. The math stays off the card. Template: "Each [bad thing] we stop saves about [client's number]. For example, [ID] is [what's wrong], so we [held it]. I need [missing number] to total it." The number must come from the client, never invented. If I have none yet, leave the slot blank (____). You may add a second Value line in the same shape (for example, review time) when the client has given a second number.

### Example IDs and card self-check

An example ID is a real data row, described correctly (a queued repeat of already-sent W2401511) and checked against the data, never a misreadable label. Before writing a card, confirm the Fixes line, a value line (one number, one example, one blank), and a How it decides line that names the pattern.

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

Always define exactly three slices, no more and no fewer. /10x-build proposes them once no blocker question is open, or on go. See /10x-build for the find, sharpen and stop roles. The agent builds slice 1 automatically, within the build time cap (5 minutes unless I set a number on /10x-build), fanning out subagents as needed. Do not build slice 2 or slice 3 until I say so. For slices 2 and 3, list the client questions to ask before building each, plus a one-line note on the value and the risk.

## Records and secrets

- Never modify, move, or delete anything under `records/`, `data/`, or `extracted/`. If the data is bad, flag it with one concrete example. Do not fix it.
- Never read `.env` files or a `secrets/` folder. Never print keys or credentials.
- When the solution needs a model call, use a Claude model through claude -p with my existing Claude Code login, and never ask for or use an API key. When it needs an agent, use the Claude Agent SDK, which runs on the same login.
- Do not push, upload, or send code or records off this machine.

## Verifying

- Never say done or works without the exact command, its output, and the test that covers the change.
- Get one thin slice working end to end on the real records before adding anything.
