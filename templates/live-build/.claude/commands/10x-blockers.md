---
description: Minute 0. Find the blocker questions. Does not build. Writes agent-questions.md.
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
Every reply starts with one line under 20 words I can say out loud, then at most 3 bullets, then details.
