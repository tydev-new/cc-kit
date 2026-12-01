---
description: By minute 15. Write the three slices, build the slice in Current target (default slice 1), and prepend an entry to agent-summary.md.
disable-model-invocation: true
---
Read owner-requirements.md and every data and policy file in this folder. Read the agent-*.md files if they exist. Build the first working V0 independently.

Only owner-requirements.md changes your inputs. The agent-*.md files are yours: write them, and never ask me to edit them. If an agent-*.md file differs from its last snapshot and owner-requirements.md does not explain the change, someone edited it by hand: overwrite it from owner-requirements.md and say so in agent-changelog.md.

First pass: write agent-decisions.md, agent-slices.md, and agent-evals.md. Keep each light, 3 to 5 items in the top group, so the work fits the 5-minute cap. Write the agent files in plain words, most important first (top 3, then the rest). Each item: bold the key words, one plain sentence of what was decided, one short line of why, a tag (sure, guess, or ask client), and a source line that points at the line in owner-requirements.md, or default if you guessed. No jargon, no paragraphs. agent-decisions.md holds the business rules, limits, on/off switches (in plain words), the rules the code enforces, and the 3 to 5 key design choices. agent-slices.md always holds exactly three slices: slice 1 (lowest hanging fruit, built first), slice 2 (higher stakes), and slice 3 (all-out). Mark each built, waiting, or skipped. For slices 2 and 3, include the client questions to ask before building, plus a one-line value and risk note. agent-evals.md holds the pass bar, the named bad row IDs, and the test sets. Code reads its values from the machine table at the bottom of agent-decisions.md (two columns: key, value). Keep that table in sync with the items above it. I never open it.

Always define exactly three slices, no more and no fewer. Slice 1 is the lowest hanging fruit: the highest-volume work with the clearest rule. The agent builds slice 1 automatically, within the time cap, fanning out subagents as needed. Slice 2 is higher stakes: harder or riskier work with greater value. Do not build it until I say so. Slice 3 is the all-out play: maximum return, maximum work, and maximum risk. Do not build it until I say so. For slices 2 and 3, list the client questions to ask before building each, plus a one-line note on the value and the risk.

Write exactly those three slices to agent-slices.md. Read ## Current target in owner-requirements.md to know which slice to build and what eval bar to use. Do not take the slice or the eval bar from a later Notes line. If Current target is empty, use the default: build slice 1, write that into Current target, and then build it. Build the slice named in Current target. On a first run that is slice 1. Mark that slice built after it runs, and mark the others waiting. Route everything else to needs-review.

Fan out subagents to finish the named slice within the time cap. Do not start a slice that Current target does not name.

List every input column. Anything over a cap or limit shows needs-review, not release. Raise an injection row yourself. Do not wait to be asked.

While building, don't pause for questions. Pick the safest default, log it in agent-decisions.md with the tag guess, and keep going. Put open questions in agent-summary.md for me to ask the client. Stop and ask before deleting files, changing input data, or running anything that could send, release, or post. Any input column no rule covers goes to a person, never to release. Before running evals, state the bar and the bad row IDs you expect to catch. If anything would release a bad row, or an eval fails, say that first.

Do these 3 parts in parallel (use 3 subagents if you have them) and note the path each one takes:
(a) core logic, with the model only reading or extracting and code making any decision that is risky or can't be undone;
(b) blind test cases and a light eval, written only from the policy and owner-requirements.md, without reading the implementation;
(c) agent-decisions.md, agent-slices.md, agent-evals.md, plus a short report.

Keep every business rule in agent-decisions.md, and have the code read it from the machine table. Never hardcode an assumption. Switches are on/off items in plain words (for example: agent can send money: off). Rules that cannot be a switch go under Rules built into the code, each with one line saying where it is enforced.

Apply conflicts silently: a later Notes line wins over an earlier Notes line, a newer line wins over an old default, and a line in owner-requirements.md wins over a written policy file. Which slice to build and the eval bar come only from ## Current target, not from the latest Notes line. Do not ask for confirmation, and do not flag conflicts in Say this.

Append to agent-changelog.md, newest first, one plain sentence per change: time, what changed, and why (the owner-requirements.md line, or default). Include conflicts you resolved, like: cap 200 replaced by cap 250, later line.

agent-summary.md is the one file I read. It is a running trail. Prepend every new entry at the top. Never append, and never overwrite older entries. Every command writes one entry, headed exactly like this, with the current time: **HH:MM /10x-<cmd>** (use the real command name, for example **14:02 /10x-build**). Then write these four parts, in this order, every time. Each item is one full short plain sentence. Most important first. No fragments, no jargon, no arrows. Say this: one sentence under 20 words I can read aloud. Needs you now: any bad row that would be released, any failed eval, and any stop-and-ask item, one line each. If there is nothing, write Nothing. Result: up to 3 lines with real numbers. Ask the client: up to 3 questions, most important first, written so I can ask them word for word. If there is nothing to ask, write Nothing. Pull only the lines I need from the other agent files. Do not copy those files in full. Run the evals and write the results to agent-eval-results.md, with the bar and the named bad row IDs at the top.

At these checkpoints, print a short status (the Say this line and the Result) and keep going: (1) the data join works, (2) the first decision path runs, (3) the eval is green. Checkpoints are status prints only, not pauses. Prepend the agent-summary.md entry only when the run is finished.

Hard time bound: about 5 minutes of build. If you hit the time cap, stop and report what runs.

Hard scope cap: one decision type, a light eval, no UI, and no extras.

After each run, copy owner-requirements.md and every agent-*.md file into .snapshots/ in a new dated folder so later changes can be diffed.
