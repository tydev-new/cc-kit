# Live build cheat sheet

The runbook is below. The full prompts are in Reference, for pasting into a chat tool.

Before the clock, from the project folder run:

```
curl -sL https://github.com/tydev-new/cc-kit/archive/refs/heads/main.tar.gz | tar xz -C /tmp && bash /tmp/cc-kit-main/tools/10x.sh .
```

Linux:

```
wget -qO- https://github.com/tydev-new/cc-kit/archive/refs/heads/main.tar.gz | tar xz -C /tmp && bash /tmp/cc-kit-main/tools/10x.sh .
```

1. `/10x-req <client's prompt>` (saves the goal).
2. `/10x-build` (explores and asks the blocker questions).
3. Ask the client the questions, then `/10x-req <client's answers>`.
4. `/10x-build`. Say the decision sentence when it prints.
5. For a change or the next slice: `/10x-req <change>`, then `/10x-build`. If stuck at minute 15: `/10x-build go`. If the results go wrong: `/10x-reset`.
6. At minute 38, read the Demo pitch from the latest entry. Stop coding at 40.

You only change `owner-requirements.md`, with `/10x-req` or by typing a Notes line. Change the slice or the eval bar only with `/10x-req`. The `agent-*.md` files are read-only for you. Start with `agent-summary.md`. The Slice board is on top, and the trail is below it, newest entry on top.

## Fixes

Template: "Fixes: [the client's problem]. For example, [ID] [what happened], so we [what the slice did]." Calder example: "Fixes: wires going out twice, or for the wrong amount. For example, W2401512 is a queued $198,500 payoff that repeats already-sent W2401511, so we held it." Put background under What it does NOT do, or in the trail, not on this line.

## Value line

One number, one example and one blank. The math stays off the card. The number must come from the client. Never invent one. The ID is a real row from the data.

Template: "Each [bad thing] we stop saves about [client's number]. For example, [ID] is [what's wrong], so we [held it]. I need [missing number] to total it."

Calder example: "Each bad wire we stop saves about $3,200. For example, W2401781 is $2,500 over its demand, so we held it. I need how many bad wires go out a month to total it."

A second line in the same shape is fine when the client has given a second number, for example review time: "Officers spend about $38,400 a month on review today. For example, the 66 clean lines come to them pre-checked. I need the share of review time this removes."

## How it decides

Name the pattern on every card. Examples: rules in code; a model call that extracts and code that decides; a model call that classifies with a confidence score, and low confidence goes to a person; an agent that looks things up with read-only tools. Anything risky or that can't be undone is decided by code, never the model. If the slice uses a model, the evals also cover the model's answers, with named rows where a wrong read would matter. Tests must not depend on a live model call. Save the model's answers to a cache file so reruns match.

When the solution needs a model call, use a Claude model through claude -p with my existing Claude Code login, and never ask for or use an API key. When it needs an agent, use the Claude Agent SDK, which runs on the same login.

Calder: Slice 1 and Slice 3 use rules in code. Slice 2 [illustrative] uses a model call that reads free-text notes and line descriptions, then code that decides.

## Slice roles

Set by `/10x-build` once no blocker question is open (or on `go`). Slice 1 finds the problem (read-only, safe). Slice 2 sharpens it (fewer false alarms and fewer misses) and is a natural fit for a model call, for example catching what rules miss in free text. Slice 3 stops the bad outcome. The board starts with three lines that show how they build on each other.

---

## Reference

### Slash commands, full text

Paste these into a chat tool if you cannot run the apply script. Paste `owner-requirements.md` and samples of the data above the prompt, paste the prompt, and save the reply as the file it names. In a chat tool, replace `$ARGUMENTS` with your text, or delete that part.

#### /10x-req

```
Record requirements in owner-requirements.md. Do not build. The only other file you may change is agent-summary.md, where you prepend one entry. Follow CLAUDE.md for the trail, the board, and the cards.
owner-requirements.md has four sections, in this order: ## Current target, ## Target history, ## Task, and ## Notes. /10x-req is the only way to change the slice or the eval bar. A Notes line does not move the target. Never put client answers or business rules in Current target.
0. First list the folder (ls). Read owner-requirements.md and agent-summary.md only if they appear in the list. Never run cat on a file that is not listed. If a command is refused for permissions, say so in Needs you now (for example: type /sandbox first) and stop. Do not retry.
1. If owner-requirements.md is not in the list, create it with the four headings above, Current target first. Create agent-summary.md the same way if it is missing.
2. If this text is not empty, it is what to record: $ARGUMENTS
   - If it is about which slice to build or about the eval bar (for example, "build slice 3"), replace ## Current target with that new target, and move the old Current target, if any, to the top of ## Target history as one short line with the current time.
   - If the Task section is empty, put the text under Task as the goal. A first call with only the client's prompt is enough. You do not need answers yet.
   - Otherwise add it as one short plain line at the end of Notes (newest last).
3. If that text is empty, scan this chat since my last /10x-req (or the whole chat if there was none):
   - If the Task section is empty, fill it from the interview prompt found in the chat.
   - If I named a new slice or eval bar, update Current target as in step 2.
   - Find the client answers, business rules, and corrections I stated. Add each as one short plain line at the end of Notes, newest last. Skip anything already in the file, and skip anything that came from you, the data, or a file instead of from me. Do not put those in Current target.
4. Never edit or delete an old Notes or Task line. A later Notes line wins. Current target is replaced in place, and the old target is kept only in Target history.
5. Prepend one entry to agent-summary.md, using the shape in CLAUDE.md. If you added nothing, still prepend an entry that says so.
```

#### /10x-build

```
Follow CLAUDE.md for the trail, the board, and the cards. This is the only command that explores and builds. Each call leaves results for the next call, so do only the work that has not been done yet.

1. Goal. List the folder and read owner-requirements.md first. The goal is the text under ## Task. If owner-requirements.md is missing or the Task section is empty, reply only with this sentence and then stop: Run /10x-req with the client's prompt first.

2. Last results. Read agent-summary.md (the latest entries and the Slice board), agent-rules.md (the rules, and the Test set with its bar and named bad rows), and the code and tests built earlier. Compare owner-requirements.md with the newest copy in .snapshots/ (ignore the reset- folders) to see what changed. If agent-summary.md has no /10x-build entry, this is the first call, so there is nothing earlier to reuse or compare. A call that stopped at blockers leaves no agent-rules.md yet, so rely on its entry. If agent-rules.md was edited by hand and owner-requirements.md does not explain the change, overwrite it from owner-requirements.md and say so in Changes.

3. Explore only what is not yet explored. On the first call that is everything. Reuse earlier findings instead of profiling again, and look again only at what changed. Exploration time cap: about 3 minutes. If a part is not back by then, use what you have, write "not finished" next to what is missing, and still finish the entry.
   - Data: read every data and policy file, with the goal in mind. Profile the inputs and join them where they link. Flag records that break the rules or look wrong, and name every flagged record by id. List the gaps where the rules are silent, and call out any input column the rules never mention (those go to a person, never to release or send). Sort every gap into BLOCKERS or TUNERS.
   - Questions: list the client questions whose answers would most change the design, the risk, or the value, including volume, time per item, and the cost of a bad outcome. Ask only. Do not guess answers, even when the data tempts you.
   - Value: write the value formula with blanks for volume, time or cost per item, error cost, and anything that can't be undone. Do not treat the sample row count as monthly volume.
   Keep the flagged record ids, the sorted gaps, and the value formula in a Details line below the questions, so the next call can reuse them. Facts only from files you read, and mark any guess as guess. Put any extra detail there too, for example a README claim that the files do not support.

4. Stop at open blockers. If a BLOCKER question is not answered in owner-requirements.md and I did not type go, write the entry and stop. Write no slices, no code, and no decision sentence. On the first call, add a section headed What exists today above the questions, in full, plain sentences: how the work flows from start to finish and who does what with which tools, which data files were found and their key counts, where it breaks with one real example row described correctly, and what is missing or unclear. Under Ask the client list every open blocker, BLOCKERS first and then TUNERS, each written so I can ask it word for word. You may end with one tentative V0 line (what I might build first). In Needs you now, tell me to ask the questions and then type /10x-req with the answers.

5. Otherwise build. Before proposing or updating the slices, decide for each slice: which parts are fixed rules (code), which need reading messy text or judgment (one model call), and which need several steps with tools (an agent). Slice 2 (sharpen) is a natural fit for a model call, for example catching what rules miss in free text. Propose the Slice board, or update it, and keep the existing three slices and roles unless the new requirement changes them. Slice 1 finds the problem: it is read-only, safe, and built automatically. Slice 2 sharpens it: it makes the finding more accurate, with fewer false alarms and fewer misses, using the client's answers. Slice 3 stops the bad outcome: it blocks the action, and it is the highest risk.
   About 30 seconds in, before writing any code, print the Slice board and the decision sentence, so I can say it to the client while the code runs. Do not wait for me. Then build the slice named in ## Current target (slice 1 if empty), using its eval bar. Build one slice per call. Do not start a slice that Current target does not name. Mark the built slice built and the others waiting.
   Keep and extend the code already built. Keep the test bar and the named bad rows, seed named bad rows from the flagged record ids found while exploring, and add new named rows for each change. Rerun all tests, so earlier slices are proven not to break. Any unanswered tuner and any other assumption becomes a labeled assumption in agent-rules.md and goes under Ask the client. Fill the Value line from the value formula once the client has given the number.

6. Go. If I typed `go`, build even with a blocker open. Write each open answer as a labeled assumption in agent-rules.md and add it to Ask the client, so I can raise it at minute 15.

Building:
Keep every business rule in agent-rules.md and have the code read it from the machine table. Never hardcode an assumption. Rules that cannot be a switch go under Rules and limits, each with one line saying where it is enforced. List every input column. Anything over a cap or limit shows needs-review, not release, and everything else with no rule routes to needs-review. Raise an injection row yourself. Do not wait to be asked. Keep it light, 3 to 5 items in the top group, so the work fits the cap.
Fan out subagents and do these 3 parts in parallel (note the path each one takes):
(a) core logic, following the How it decides pattern on the card;
(b) blind test cases and a light eval, written only from the policy and owner-requirements.md, without reading the implementation;
(c) agent-rules.md, updates to the built card's tested lines, plus a short report.
Run the evals and write the bar, the named bad row ids, and the results into the Test set in agent-rules.md. Fill the built card's How it was tested lines from it, and pick one named bad row as the example row. At these checkpoints print a short status (the Say this line and the Result) and keep going: (1) the data join works, (2) the first decision path runs, (3) the eval is green. Checkpoints are status prints, not pauses.
Hard time bound: about 5 minutes of build. Hard scope cap: one decision type, a light eval, no UI, and no extras.

The entry:
Prepend one entry to agent-summary.md when the run is finished, including a time-cap stop. Put bad rows and failed evals first in Needs you now. A build entry's Say this is the decision sentence. On a later build, say after the opening sentence what changed since the last Demo pitch. Put every change in the Changes line, one plain sentence each with the time, what changed, and why (the owner-requirements.md line, or default), including conflicts you resolved, like: cap 200 replaced by cap 250, later line. End a build entry with the Demo pitch, as specified in CLAUDE.md.
After each run, including one that stops at blockers, copy owner-requirements.md, agent-rules.md (if it exists), and agent-summary.md into a new dated folder in .snapshots/ so later changes can be diffed.
```

#### /10x-reset

```
Move agent-summary.md, agent-rules.md, and the code and tests generated by earlier /10x-build calls into a new folder named .snapshots/reset-YYYYMMDD-HHMM, and list what moved in MOVED.txt there. Move, never delete. Skip anything that is not there. Do not touch owner-requirements.md, the client's data, or any other file. Write no summary entry, because agent-summary.md is gone. The next /10x-build then finds no results and starts from the beginning.
Reply in two lines. Say this: where the results moved to, and that nothing was deleted. Needs you now: to undo, move the files from that folder back to the project folder; to start over, run /10x-build (and /10x-req build slice 1 first if Current target still names a later slice).
```

### The files

Everything sits in one folder. The first word of the name says who owns it.

- `owner-requirements.md`: yours, and the only file you change. `## Current target` is on top (which slice to build and the eval bar). Change the slice or the bar only with `/10x-req`. That replaces Current target and moves the old target into `## Target history` (newest first, with the time). A Notes line does not move the target. `## Task` holds the interview prompt. `## Notes` holds everything else, one short line per fact, newest last. A later Notes line wins, and a line here wins over a written policy file. `/10x-build` reads Current target, not the latest Notes line, to choose the slice and the eval bar.
- `agent-summary.md`: the one file you read. The Slice board is on top (exactly three cards, rewritten in place). The trail is below it, newest entry on top. Each entry is headed **HH:MM /10x-<cmd>**, then Say this, Needs you now, Result, and Ask the client. Each entry opens with one plain sentence saying what it did and why. A `/10x-build` entry that stops at blockers has a What exists today block in full sentences and lists every open blocker question. A `/10x-build` entry that builds prints the Slice board and the decision sentence before code, and ends with a Demo pitch of three full sentences I can say as written. Every command except `/10x-reset` prepends one entry. The chat reply is only Say this and Needs you now.
- `agent-rules.md`: written by the agent for its own use. You only read it if you choose to. It holds the business rules and limits, the on/off switches, the test set (the bar, the named bad rows, the last results), and the machine table the code reads. You never open the machine table.
- `.snapshots/`: copies of those three files after each run, for diffing, plus the dated `reset-` folders that `/10x-reset` makes. The only hidden item.

If `agent-rules.md` is edited by hand, the next `/10x-build` overwrites it from `owner-requirements.md` and says so in Changes. To change anything, change `owner-requirements.md`.

### CLAUDE.md block

The template `CLAUDE.md` already has this. In a chat tool, paste it at the top of the chat.

```
# Live-build working agreement

You are building a thin, demoable slice in a short timed session. I talk to the client. You build on your own.

## Files

Everything is in the project folder. There are no subfolders. The first word of a file name says who owns it.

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
6. At minute 38, read the Demo pitch from the latest entry. Stop coding at 40.

## Current target

- `## Current target` at the top of owner-requirements.md holds only which slice to build and the eval bar, in a few short lines.
- I change the slice or the eval bar only with /10x-req (for example, `/10x-req build slice 3`). That replaces Current target and moves the old target into `## Target history` (newest first, with the time). Do not leave two current targets.
- A Notes line, even one I type, does not move the target. /10x-build reads Current target, not the latest Notes line.
- If Current target is empty, use the default: build slice 1, write that into Current target, and then build it.
- Client answers, business rules, and other facts go as one short line at the end of ## Notes, newest last. A later Notes line wins over an earlier Notes line, a newer line wins over an old default, and a line in owner-requirements.md wins over a written policy file. Do not ask for confirmation, and do not flag conflicts in Say this.
- /10x-req creates the file with four headings, in this order: ## Current target, ## Target history, ## Task, and ## Notes. If a heading is missing, add it in that order without deleting existing Notes or Task lines.

## The summary trail

agent-summary.md is the one file I read. It has two parts: ## Slice board on top, then ## Trail. If the file is missing, create it with those two headings. Prepend every new entry directly under ## Trail. Never append, and never overwrite older entries.
Every command except /10x-reset writes one entry, headed exactly like this, with the current time: **HH:MM /10x-<cmd>** (use the real command name, for example **14:02 /10x-build**).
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

- Don't pause for questions. Pick the safest default, log it in agent-rules.md with the tag guess, and keep going.
- Put open questions in the summary entry for me to ask the client.
- Stop and ask before deleting files, changing input data, or running anything that could send, release, or post.
- Any input column no rule covers goes to a person, never to release.
- Before running evals, state the bar and the bad row IDs you expect to catch, and write them into agent-rules.md.
- If anything would release a bad row, or an eval fails, say that first.
- If you hit the time cap, stop, and still prepend a summary entry that says what ran and what did not.

## Agent files

Write agent-rules.md in plain words, most important first (top 3, then the rest). Each rule: bold the key words, one plain sentence of what was decided, one short line of why, a tag (sure, guess, or ask client), and a source line that points at the line in owner-requirements.md, or default if you guessed. No jargon, no paragraphs.

Only owner-requirements.md changes your inputs. agent-rules.md is yours: write it, and never ask me to edit it. If it differs from its last snapshot and owner-requirements.md does not explain the change, someone edited it by hand: overwrite it from owner-requirements.md and say so in Changes.

agent-rules.md has four sections, in this order. Rules and limits (the business rules and the 3 to 5 key design choices, plus the rules the code enforces, each with one line saying where). Switches (on/off items in plain words, for example: agent can send money: off). Test set (the pass bar, the named bad row IDs each with one plain line on why it is bad and the decision it should get, the test counts, and the last results). Machine table (two columns: key, value; keep it in sync with the items above it). I never open the machine table.

Always define exactly three slices, no more and no fewer. /10x-build proposes them once no blocker question is open, or on go. See /10x-build for the find, sharpen and stop roles. The agent builds slice 1 automatically, within the time cap, fanning out subagents as needed. Do not build slice 2 or slice 3 until I say so. For slices 2 and 3, list the client questions to ask before building each, plus a one-line note on the value and the risk.

## Records and secrets

- Never modify, move, or delete anything under `records/`, `data/`, or `extracted/`. If the data is bad, flag it with one concrete example. Do not fix it.
- Never read `.env` files or a `secrets/` folder. Never print keys or credentials.
- When the solution needs a model call, use a Claude model through claude -p with my existing Claude Code login, and never ask for or use an API key. When it needs an agent, use the Claude Agent SDK, which runs on the same login.
- Do not push, upload, or send code or records off this machine.

## Verifying

- Never say done or works without the exact command, its output, and the test that covers the change.
- Get one thin slice working end to end on the real records before adding anything.
```
