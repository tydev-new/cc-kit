---
description: Minute 0. Find the blocker questions. Does not build. Writes agent-questions.md and prepends an entry to agent-summary.md.
disable-model-invocation: true
---
Read owner-requirements.md if it exists. Read every data and policy file in this folder. Do not build. Do not write code. Do these 3 parts in parallel (use 3 subagents if you have them), then write the result to agent-questions.md.
1. Data: profile the inputs, join them where they link, flag records that break the rules or look wrong (name every flagged record by id), and list the gaps where the rules are silent. Call out any input column the rules never mention. Those columns go to a person, never to release or send. Sort every gap into BLOCKERS or TUNERS. Under 10 lines.
2. Discovery: list the client questions whose answers would most change the design, the risk, or the value. Ask only. Do not guess answers, even when the data tempts you.
3. Value: write the value formula with blanks for volume, time or cost per item, error cost, and anything that can't be undone. Leave unknowns as blanks. Do not treat the sample row count as monthly volume.
Always define exactly three slices, no more and no fewer. Slice 1 is the lowest hanging fruit: the highest-volume work with the clearest rule. The agent builds slice 1 automatically, within the time cap, fanning out subagents as needed. Slice 2 is higher stakes: harder or riskier work with greater value. Do not build it until I say so. Slice 3 is the all-out play: maximum return, maximum work, and maximum risk. Do not build it until I say so. For slices 2 and 3, list the client questions to ask before building each, plus a one-line note on the value and the risk.
Write agent-questions.md with:
- the top 3 BLOCKER questions (a wrong answer changes the design or the risk)
- TUNER questions to hold for later (a wrong guess only changes a number)
- the value formula with blanks
- a 5-line V0 recommendation: what I would build, why, and what I would skip
- the 3-slice outline: slice 1 (lowest hanging fruit, built first), slice 2 (higher stakes), and slice 3 (all-out)
- for slices 2 and 3, the client questions to ask before building, plus a one-line value and risk note for each
Do not write agent-slices.md. /10x-build does that.
agent-summary.md is the one file I read. It is a running trail. Prepend every new entry at the top. Never append, and never overwrite older entries. Every command writes one entry, headed exactly like this, with the current time: **HH:MM /10x-<cmd>** (use the real command name, for example **14:02 /10x-build**). Then write these four parts, in this order, every time. Each item is one full short plain sentence. Most important first. No fragments, no jargon, no arrows. Say this: one sentence under 20 words I can read aloud. Needs you now: any bad row that would be released, any failed eval, and any stop-and-ask item, one line each. If there is nothing, write Nothing. Result: up to 3 lines with real numbers. Ask the client: up to 3 questions, most important first, written so I can ask them word for word. If there is nothing to ask, write Nothing. Pull only the lines I need from the other agent files. Do not copy those files in full.
After those four parts, add this overview, written so I can read it in about 2 minutes. 1. What this is: one sentence that says what the system does and who uses it. 2. The money path: 3 to 5 steps from input to decision, one sentence each, and each sentence names the file. 3. The data: for each file, the row count, the columns that drive decisions, and how many rows look broken. 4. Where it can go wrong: the top 3 risks, worst first, with a dollar amount when the data shows one. 5. What's missing: rules or data that are absent, and which of those become the blocker questions. Do not write a separate overview file.
Every reply starts with one line under 20 words I can say out loud, then at most 3 bullets, then details.
