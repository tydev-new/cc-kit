---
description: By minute 15. Write the three slices, build the slice in Current target (default slice 1), and prepend an entry to agent-summary.md.
disable-model-invocation: true
---
Read owner-requirements.md and every data and policy file in this folder. Read the agent-*.md files if they exist. Build the first working V0 independently. Follow CLAUDE.md for the summary entry shape, Current target rules, safety and stop rules, the agent-file format, and the chat reply (only Say this and Needs you now, 2 to 3 lines).

First pass: write agent-decisions.md, agent-slices.md, and agent-evals.md. Keep each light, 3 to 5 items in the top group, so the work fits the 5-minute cap. Write the agent files as specified in CLAUDE.md.

Write exactly three slices to agent-slices.md, as specified in CLAUDE.md. Read ## Current target to know which slice to build and what eval bar to use. Build the slice named in Current target. On a first run that is slice 1. Mark that slice built after it runs, and mark the others waiting. Route everything else to needs-review.

Fan out subagents to finish the named slice within the time cap. Do not start a slice that Current target does not name.

List every input column. Anything over a cap or limit shows needs-review, not release. Raise an injection row yourself. Do not wait to be asked.

Do these 3 parts in parallel (use 3 subagents if you have them) and note the path each one takes:
(a) core logic, with the model only reading or extracting and code making any decision that is risky or can't be undone;
(b) blind test cases and a light eval, written only from the policy and owner-requirements.md, without reading the implementation;
(c) agent-decisions.md, agent-slices.md, agent-evals.md, plus a short report.

Keep every business rule in agent-decisions.md, and have the code read it from the machine table. Never hardcode an assumption. Switches are on/off items in plain words (for example: agent can send money: off). Rules that cannot be a switch go under Rules built into the code, each with one line saying where it is enforced.

Append to agent-changelog.md, newest first, one plain sentence per change: time, what changed, and why (the owner-requirements.md line, or default). Include conflicts you resolved, like: cap 200 replaced by cap 250, later line.

Run the evals and write the results to agent-eval-results.md, with the bar and the named bad row IDs at the top. Prepend one entry to agent-summary.md, using the shape in CLAUDE.md, when the run is finished, including a time-cap stop. At these checkpoints, print a short status (the Say this line and the Result) and keep going: (1) the data join works, (2) the first decision path runs, (3) the eval is green. Checkpoints are status prints only, not pauses. Reply in chat with only the Say this sentence and the Needs you now items.

Hard time bound: about 5 minutes of build. If you hit the time cap, stop, and still prepend a summary entry that says what ran and what did not.

Hard scope cap: one decision type, a light eval, no UI, and no extras.

After each run, copy owner-requirements.md and every agent-*.md file into .snapshots/ in a new dated folder so later changes can be diffed.
