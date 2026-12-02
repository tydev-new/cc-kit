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

Run `/10x-req` with the client’s prompt, then `/10x-build`. The first build prints a short product-first walkthrough (Product, Workflow, Today's task, Inputs, What we do, Output, Code pointers) and a three-slice plan, then builds Slice 1 without waiting unless it hits an absolute blocker. Read **Assumptions to confirm** in the latest summary entry and record answers with `/10x-req`. For the next slice, explicitly select it with `/10x-req build slice 2` (or slice 3), then run `/10x-build`. A number, as in `/10x-build 8`, caps the whole call. Leave a final walkthrough buffer before the interview hard stop. Use `/10x-reset` only if you need to start over.

You only change `owner-requirements.md`, with `/10x-req` or by typing a Notes line. The `agent-*.md` files are read-only for you. Start with `agent-summary.md`. The Slice board is on top, and the trail is below it, newest entry on top.

## Reference

### Slash commands, full text

Paste these into a chat tool if you cannot run the apply script. Paste `owner-requirements.md` and samples of the data above the prompt, paste the prompt, and save the reply as the file it names. In a chat tool, replace `$ARGUMENTS` with your text, or delete that part.

#### /10x-req

```
Record requirements in owner-requirements.md. Do not build. The only other file you may change is agent-summary.md, where you prepend one entry. Follow CLAUDE.md for the trail, the board, and the cards.
owner-requirements.md has four sections, in this order: ## Current target, ## Target history, ## Task, and ## Notes. /10x-req is the only way to change the slice or the eval bar. A Notes line does not move the target. Never put client answers or business rules in Current target.
0. First list the folder (ls). Read owner-requirements.md and agent-summary.md only if they appear in the list. Never run cat on a file that is not listed. If a command is refused for permissions, say so in Needs you now (for example: type /sandbox first) and stop. Do not retry.
1. If owner-requirements.md is not in the list, create it with the four headings above, Current target first. If agent-summary.md is missing, create it with ## Slice board and ## Trail, as in CLAUDE.md.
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
Follow the file, trail, and card formats in CLAUDE.md. If an older kit runbook conflicts with this command's first-run tour or blocker rules, use this command for those steps. Never override client permissions or project safety rules.

1. **Read the goal and target.** List the folder, then read owner-requirements.md if present. If the file or its Task is missing or empty, reply only: Run /10x-req with the client's prompt first. Write nothing and take no snapshot. Read the selected slice and eval bar from Current target (default: Slice 1). Build only that slice this call. Reuse the latest build entry, existing code and tests, and the latest non-reset snapshot as applicable. Compare requirements with the snapshot and inspect only relevant changes. Use later owner Notes over earlier Notes and provisional defaults. Restore unexplained hand edits in agent-rules.md from the owner requirements and supported defaults; record the change.
2. **Budget and orient.** Read $ARGUMENTS. A whole number from 1 to 30 caps this call, including exploration and checks; default to about 8 minutes on a first run and 5 on a return. If the number is invalid, say: That is not a usable time, so I am using the default. Accept legacy `go` as a no-op: a safe build is already the default, and `go` never overrides a blocker. Print the cap in the first status line. Honor any earlier interview hard stop given by the owner. Reserve the owner's walkthrough buffer (default five minutes) before an explicit interview hard stop, not before the end of every call. In that window, start no new edits or long commands; use the last verified result. Keep enough of the call cap for a short verification pass.
3. **On the first run, print Project in 30 seconds before editing.** Inspect only the source, policy and representative inputs needed to trace one path relevant to the task. In chat and in the trail, use these labels in order:
   - **Product:** Start with the whole product, who uses it, and what it helps them accomplish. No code names here.
   - **Workflow:** Trace one real path from the user's action or input to the result they see. Skip unrelated components.
   - **Today's task:** Explain what that workflow already does and the gap the client wants addressed. Keep the proposed result under Output. Don't misstate what the product already does.
   - **Inputs:** Name only the sources this slice uses. Say what one record, request or event in each source represents and name the fields that matter. Don't invent a data source.
   - **What we do:** Explain the one match, calculation or rule that turns the inputs into the result. State which records qualify and how uncertain inputs are handled.
   - **Output:** Say what the client sees in the proposed slice and what one output row or item represents. Name its useful fields and what it deliberately leaves out. Show one checked example if it makes the result clearer. Keep full schemas, extra examples and diagnostic counts in the trail if useful.
   - **Code pointers:** Last, point to the entry point and the one or two places most relevant to the task if present. Say if there is no implementation to point to.
   Aim for a roughly 30-second skim, not a fixed sentence count. Prefer short sentences and whitespace. Include only details that help the owner explain the product or the proposed change. Check the code and sample inputs rather than relying on the README alone; label anything you could not verify. On later calls, explore only what changed and do not repeat the walkthrough.
4. **Narrow before asking.** A blocker is absolute only if no safe, useful version of the selected slice is possible without the answer, required input, or permission. Try a narrower read-only output first, state the exclusion, and route ambiguous data to review. Do not infer units, identifiers, permissions, or policy that could turn ambiguity into a confident decision. If still blocked, put one specific question or request and what it unblocks in Needs you now, write the entry and stop before editing product code. Otherwise proceed without waiting. Record provisional assumptions in agent-rules.md with the tag guess, their impact, and a source or default. In the latest trail entry, put up to three consequential assumptions under **Assumptions to confirm**, one complete, client-ready sentence per assumption. Do not repeat them under Ask the client or Needs you now. When /10x-req supplies an answer, replace the provisional rule, note what changed, remove the resolved item from the latest assumptions section, and rerun affected and prior-slice regression checks.
5. **Plan three slices, build one.** Before editing, show a compact three-line board and say which slice you are building and what you are leaving out; do not wait for approval. In agent-summary.md keep exactly three cards: Slice 1 is low effort/risk, read-only and useful on its own; Slice 2 adds medium effort/risk and value; Slice 3 offers the most value, with the most effort/risk and explicit prerequisites. Do not force a model, agent, or automated gate where it adds no value. Build only Current target, never advance it for the owner, and preserve the last verified slice. A later slice needs satisfied prerequisites and enough time to build and verify it. Never perform live irreversible actions to demonstrate it.
6. **Set the pass bar before editing, then verify.** Name one useful result, the eligibility/exclusion rules, the check, and the expected result. For data tasks, run across all eligible records and account for exclusions; for other tasks, use checks appropriate to the output. Check at least one normal path by hand and one realistic failure or exclusion; use a synthetic edge case when helpful. Keep business settings in the agent-rules.md machine table; do not hardcode provisional defaults. Run focused checks and relevant existing regressions. If the normal runner is unavailable, run a safe smoke check and state what it did not cover. Report the exact reproduction command, actual result, and limits. Do not mark a slice built without verification or erase the last verified checkpoint.
7. **Leave the trail.** Prepend one entry under Trail, including on a blocker or time-cap stop (except the missing-goal case). Put failed checks and unsafe outcomes first under Needs you now. Keep Assumptions to confirm directly below it on build entries. Update the board with actual status and leave a short Demo pitch for the latest verified build. Snapshot owner-requirements.md, agent-summary.md, and agent-rules.md if present, in a new dated folder. Never modify the original client records, send, release, or post anything, or read secrets as part of the build.
```

#### /10x-reset

```
Move agent-summary.md, agent-rules.md, and the code and tests generated by earlier /10x-build calls into a new folder named .snapshots/reset-YYYYMMDD-HHMM, and list what moved in MOVED.txt there. Move, never delete. Skip anything that is not there. Do not touch owner-requirements.md, the client's data, or any other file. Write no summary entry, because agent-summary.md is gone. The next /10x-build then finds no agent-summary.md and starts over on the slice named in Current target.
Reply in two lines. Say this: where the results moved to, and that nothing was deleted. Needs you now: to undo, move the files from that folder back to the project folder; to start over, if Current target still names a later slice, run /10x-req build slice 1 first, then /10x-build.
```

### CLAUDE.md block

The template `CLAUDE.md` already has this. In a chat tool, paste it at the top of the chat.

```
# Live-build working agreement

You are building a thin, demoable slice in a short timed session. I talk to the client. You build on your own.

## Files

Working files sit in the project folder. The first word of a file name says who owns it. `.snapshots/` is the only hidden folder the kit creates. Client data may already be in folders such as records/, data/, or extracted/; do not treat those as yours to change.

- `owner-requirements.md` is mine. It is the only file that changes your inputs. I change it with /10x-req, or by typing a line under Notes. I change the slice or the eval bar only with /10x-req.
- `agent-summary.md` is the one file I read. At the top is the Slice board, written and updated by /10x-build. Below it is a running trail, newest entry on top.
- `agent-rules.md` is yours. It holds the business rules, the on/off switches, the test set (the bar, the named bad rows, the last results), and the machine table that code reads. I only read it if I choose to. Never ask me to edit it. If it was edited by hand, overwrite it from `owner-requirements.md` on the next /10x-build and say so in the Changes line of the summary entry.
- `.snapshots/` holds copies of these files after each run, for diffing, and the dated `reset-` folders that /10x-reset makes. It is the only hidden item.
- Code reads its values from the machine table at the bottom of `agent-rules.md`. I never open it.

The slash commands are in `.claude/commands/`: /10x-req, /10x-build, and /10x-reset. /10x-build gives a short product-first walkthrough and builds one slice per call, stopping only for an absolute blocker. /10x-reset moves the results aside so I can start over.

The runbook is:
1. `/10x-req <client's prompt>` (saves the goal).
2. `/10x-build` (read Project in 30 seconds and the three-slice plan while Slice 1 builds).
3. Confirm the important assumptions while it runs. Record answers with `/10x-req <client's answers>`, then rerun `/10x-build` when needed. If the build stops, answer the one blocker it identifies.
4. For the next slice, use `/10x-req build slice 2` (or slice 3), then `/10x-build`. Advance only when the last result is verified and you can build and verify the next one in time.
5. Before the interview hard stop, keep the walkthrough buffer clear of new edits and long commands. Use the latest verified Demo pitch. If you need to start over, use `/10x-reset`.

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
Assumptions to confirm (build entries only): put a bold standalone heading here, followed by up to three bullets, most important first. Write each as one complete sentence I can say to the client unchanged, stating the provisional choice and its effect in plain language (for example, “For this first report, can we count only returns tied to a single order line and list the uncertain matches separately?”). If none affect the slice, write None. Keep full details in agent-rules.md, and keep resolved items out of the latest entry.

Result: up to 3 lines with real numbers.
Ask the client: up to 3 questions, most important first, written so I can ask them word for word. If there is nothing to ask, write Nothing. Do not duplicate an assumption or a blocker already listed above.
Changes: only if a rule, the bar, or a hand edit changed. One plain sentence each, with the reason (the owner-requirements.md line, or default).
Pull only the lines I need from agent-rules.md. Do not copy it in full.

### Readability

Favor complete ideas in full, easy-to-read sentences over short ones. No clipped fragments or label-style shorthand in anything I read aloud.

### Chat reply

Before editing on the first /10x-build, print Project in 30 seconds in chat: Product, Workflow, Today's task, Inputs, What we do, Output, then Code pointers. Aim for a 30-second skim by limiting scope, not by counting sentences. Print the three-line plan and decision sentence before a build. The final reply after each command contains only Say this and Needs you now, 2 to 3 lines total (except the missing-goal stop). Keep the full summary, assumptions section, and Demo pitch in agent-summary.md.

### Decision sentence

The decision sentence is: I'm building [selected slice] to [useful result], leaving out [boundary]. Lead with a client-provided number only if one is available and useful. /10x-build uses this as Say this when it builds and prints it before writing code.

### Demo pitch

Every /10x-build entry that builds ends with a Demo pitch: three full, plain sentences I could say to the client as written. The first says what it caught, with one real example. The second says how we know it works and what it cannot do on its own; if anything bad still got through, say that first. The third is the built card's first Value line. No labels, no fragments, no shorthand.

## The Slice board

The Slice board is the top of agent-summary.md. /10x-build writes it before writing code, and updates it in place on later calls. A /10x-build entry that stops at blockers does not draft it. Each card is written for me to read aloud to the client.

### Board opener

The board starts with three lines showing the progression from a low-effort, low-risk result to a medium-effort improvement to the highest-effort, highest-value outcome. Then come exactly three cards, in slice order. Each slice is useful and demoable once verified; a later slice does not have to automate an action.

### Card shape

Built or building card, headed: Slice N. <name> (built)
- In one sentence: what it does for the client.
- Fixes: the Fixes line (see below).
- What the code does: up to 3 short bullets.
- What it does NOT do: up to 3 short bullets. Always say whether it can send or release money.
- How it decides: name the pattern (see below).
- Value: the Value line (see below).
- How it was tested: Bar set before the run: one sentence. Result: tests passed, how many were written blind (without reading the code), and named bad rows caught out of named bad rows, with how many were wrongly recommended for release. Example row: the ID, the facts that made it bad, the decision, and the reason. Run it: the exact command.

Waiting card: In one sentence, Fixes, What the code would do, How it decides, Value (the Value line, with a blank for any number I do not have), Ask the client first (up to 3 questions), Risk (one line).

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

Always plan exactly three slices. Build the selected slice only, defaulting to the smallest safe, useful version of Slice 1. Do not build Slice 2 or Slice 3 until I select it and its prerequisites are satisfied. For later slices, record the value, risk, and what must be confirmed before building.

## Records and secrets

- Never modify, move, or delete anything under `records/`, `data/`, or `extracted/`. If the data is bad, flag it with one concrete example. Do not fix it.
- Never read `.env` files or a `secrets/` folder. Never print keys or credentials.
- When the solution needs a model call, use a Claude model through claude -p with my existing Claude Code login, and never ask for or use an API key. When it needs an agent, use the Claude Agent SDK, which runs on the same login.
- Do not push, upload, or send code or records off this machine.

## Verifying

- Never say done or works without the exact command, its output, and the test that covers the change.
- Get one thin slice working end to end on the real records before adding anything.
```
