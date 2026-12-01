---
description: Minute 0. Find the blocker questions. Does not build. Writes agent-questions.md and prepends an entry to agent-summary.md.
disable-model-invocation: true
---
Read owner-requirements.md if it exists. Read every data and policy file in this folder. Do not build. Do not write code. Do these 3 parts in parallel (use 3 subagents if you have them), then write the result to agent-questions.md. Follow CLAUDE.md for the summary entry shape, Current target rules, safety and stop rules, the agent-file format, and the chat reply (only Say this and Needs you now, 2 to 3 lines).
1. Data: profile the inputs, join them where they link, flag records that break the rules or look wrong (name every flagged record by id), and list the gaps where the rules are silent. Call out any input column the rules never mention. Those columns go to a person, never to release or send. Sort every gap into BLOCKERS or TUNERS. Under 10 lines.
2. Discovery: list the client questions whose answers would most change the design, the risk, or the value. Ask only. Do not guess answers, even when the data tempts you.
3. Value: write the value formula with blanks for volume, time or cost per item, error cost, and anything that can't be undone. Leave unknowns as blanks. Do not treat the sample row count as monthly volume.
Outline exactly three slices as specified in CLAUDE.md.
Write agent-questions.md with:
- the top 3 BLOCKER questions (a wrong answer changes the design or the risk)
- TUNER questions to hold for later (a wrong guess only changes a number)
- the value formula with blanks
- a 5-line V0 recommendation: what I would build, why, and what I would skip
- the 3-slice outline: slice 1 (lowest hanging fruit, built first), slice 2 (higher stakes), and slice 3 (all-out)
- for slices 2 and 3, the client questions to ask before building, plus a one-line value and risk note for each
Do not write agent-slices.md. /10x-build does that.
Prepend one entry to agent-summary.md, using the shape in CLAUDE.md. After the four parts, add an overview of about half a page, only in this entry. 1. What this is: one sentence. 2. The money path: up to 4 short steps, each naming the file. 3. The data: for each file, the row count, the key columns, and how many rows look broken. 4. Where it can go wrong: the top 3 risks, worst first, with a dollar amount when the data shows one. 5. What's missing: rules or data that are absent, and which of those become the blocker questions. Do not write a separate overview file. Under Ask the client, list every blocker question, not only the top 3, each written so I can ask it word for word. Reply in chat with only the Say this sentence and the Needs you now items.
