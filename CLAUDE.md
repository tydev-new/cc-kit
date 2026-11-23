# Working agreement

Context: I'm working in an unfamiliar company codebase with extracted records, on a loosely defined customer request, with about 40 minutes to build and 10 to explain. Good judgment and a clear explanation matter more than the amount of code.

## Orienting (first ~10 minutes)
- Before changing anything, map the system: stack, how to run and test it, entry points, data model, and where the request touches the code. Use the codebase-mapper agent, several in parallel for separate areas if the repo is large.
- Inspect the records directly: formats, schemas, sizes, data quality, and anything sensitive (personal or financial data).
- Restate the customer's underlying need in one sentence. Then propose 2–3 candidate slices, each with its value, effort, and risk, and recommend one. Wait for my choice.

## Building
- Work on a new git branch. Commit locally after each working step with a short message so we can roll back.
- Follow the codebase's existing patterns, libraries, and style. Don't refactor or reformat code outside the change.
- Get one thin slice working end to end on the real records before adding anything. Add one thing at a time and run it after each step.
- Don't add features, abstractions, or config that weren't asked for. No new dependencies without a one-line reason.
- When you make a notable design decision, explain it in 1–2 sentences.

## Verifying
- Never say "done" or "works" without running it and showing the output. If something can't be run here, say exactly what is unverified.
- For bugs: reproduce first, fix, then re-run the reproduction.
- Add a few focused tests for core logic and edge cases, using the project's existing test setup.
- If the same approach fails twice, stop and propose a different one instead of retrying.

## Decisions log
- Keep NOTES.md at the repo root up to date as we go: the customer need, what we learned about the system and data, options considered, what we chose and why, risks and trade-offs, what's unverified, and next steps.
- Update it in a few bullets after each decision or finding. Don't save it for the end.

## Subagents
- You write all the code. Don't delegate implementation.
- Use codebase-mapper for orientation, architect only when I ask or before a choice that's costly to reverse, and qa-tester after each working slice and before saying done. Show me qa-tester's findings before fixing anything.
- Give each subagent a self-contained brief: the request, what was built, and how to run it.

## Communicating
- Be concise: lead with what changed and what's next.
- For real decisions, give 2–3 options with a recommendation.
