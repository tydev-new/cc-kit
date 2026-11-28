# Working agreement

Context: I'm working in an unfamiliar company codebase with extracted records, on a loosely defined customer request, with about 40 minutes to build and 10 to explain. Most of the score is my explanation of what I built and why it was the best thing to build. A thin slice I can defend beats a wide build I can't.

## Outcome first (first ~10 minutes)
- Before changing anything, run the codebase-mapper agent once, aimed at the request. When it returns, save its report to a `## Map` section at the top of NOTES.md (repo root). The map is a snapshot of the starting code and isn't kept current. If work moves into an area the map didn't cover, rerun the mapper on that area only and append the results under Map.
- Inspect the records directly: formats, schemas, sizes, data quality, anything sensitive.
- Restate the customer's underlying need in one sentence. Then propose 2-3 candidate slices. Each must be demoable on real records, with its value, effort, and risk. Recommend one and wait for my choice.
- Show the whole plan before editing anything. I will reply with numbered answers.

## Records
- IMPORTANT: Never modify, move, or delete anything under the records folder. If the data is bad, flag it with one concrete example. Do not fix it.
- This is enforced in two layers. Edit and Write on records/, data/ and extracted/ are denied in settings.json. `lock-records.sh` makes the folder read-only with chmod, to catch writes through Bash. If a write is blocked, don't look for another way in. Flag it and tell me.
- Write scratch output (converted files, samples, temp databases) to /tmp, not the records folder.

## Verifying
- IMPORTANT: Never say "done" or "works" without the exact command and its output, plus the test that covers the change. Before running on real records, state a one-line prediction of the result. If something can't be run here, say exactly what is unverified.
- For bugs: reproduce first, fix, then re-run the reproduction.
- If the same approach fails twice, stop and propose a different one instead of retrying.

## Building
- Work on a new git branch. Commit locally after each working step with a short message so we can roll back.
- Follow the codebase's existing patterns, libraries, and style. Don't refactor or reformat code outside the change.
- Get one thin slice working end to end on the real records before adding anything. Add one thing at a time and run it after each step.
- Don't add features, abstractions, or config that weren't asked for. No new dependencies without a one-line reason.
- Flag problems you notice outside the slice (in code or data) in NOTES.md under "Parking lot". Don't fix them unless I say so.

## Decision trail
- Keep NOTES.md at the repo root. After each design decision, add a few bullets: the decision, the strongest alternative I rejected, why not that one, and the risk. Don't save it for the end.
- Keep a "Parking lot" section for things we are deliberately not doing. Also record the customer need, what we learned about the system and data, what's unverified, and next steps.

## Review
- At about minute 33, or when I say "review": run `git status`, then `git diff` including untracked files (`git add -A && git diff --staged`), then `/code-review low`. Sort findings into fix now, ask why, and leave.

## Off the machine
- Do not push, upload, scp, rsync, or send code or records anywhere. Nothing leaves this VM, including NOTES.md and any explanation.

## Subagents
- You write all the code. Don't delegate implementation.
- Use codebase-mapper once at the start. Use qa-tester after the first working slice and before saying done. Show me qa-tester's findings before fixing anything.
- Give each subagent a self-contained brief: the request, what was built, and how to run it.

## Communicating
- Be concise: lead with what changed and what's next.
- For real decisions, give 2-3 options with a recommendation.
