# Plan eval (golden case)

This eval checks one thing: when /10x-build is run on a fixed customer case, does Explore and Plan stay in the same shape, and does the plan stay as ambitious and as safe as the approved baseline? It is not part of pytest and it is not part of the client install. It is a tool for the kit author.

The flow is: record a run, review and approve it as the baseline, then compare later runs with that baseline.

## The golden case

One fixed, original, fictional case: `cases/returns` (Harbor & Pine Outfitters, synthetic records). The offline pytest tests use the same case. The other cases in `cases/` are for mock practice only, and nothing here depends on them.

## Files

- `golden/candidate/`: the latest recorded run waiting for review (agent-summary.md, plus explore.md and board.md extracts for comparison, and run-info.md). It is not the baseline until it is approved.
- `golden/approved/`: the approved baseline. Empty until a reviewer runs `approve-baseline.sh`.
- `rubric.md`: the shape-gate checks and what the baseline comparison looks for.
- `check-shape.sh`: the deterministic first gate. Explore, plan, and trail modes read agent-summary.md: Explore scores the Project in 30 seconds walkthrough, plan scores the Slice board, and trail scores Need your decision and the audit.
- `run-plan-eval.sh`: records a Claude Code run, or scores saved text, then runs the shape gate and, when a baseline is approved, the comparison.
- `compare-to-baseline.sh`: the semantic comparison against `golden/approved/`.
- `approve-baseline.sh`: copies `golden/candidate/` to `golden/approved/`. It does not commit.
- `results/`: other saved runs, each labeled as a real Claude Code run or a stand-in.

There is no hand-written reference board. The approved baseline is the reference.

## Record a run with Claude Code

Use your existing Claude Code login. The script never uses an API key and unsets `ANTHROPIC_API_KEY` for its own calls.

    sh 10x/evals/run-plan-eval.sh

It copies `cases/returns/repo` to a temporary project, installs the kit, runs /10x-req and /10x-build with `claude -p`, stops after Plan, and runs the shape gate. If an approved baseline exists, a second `claude -p` call compares the run with that baseline. If `claude` is missing or not logged in, it exits with a clear message and you use stand-in mode.

## Stand-in mode

When Claude Code is not available, another assistant follows the installed /10x-req and /10x-build instructions on the case, as Claude would, stops after Plan, and saves `agent-summary.md`. `explore.md` and `board.md` may be saved as extracts from that summary for comparison with the approved baseline. Label every file "stand-in run, not Claude Code". To score a folder, `DIR` must hold `agent-summary.md`:

    sh 10x/evals/run-plan-eval.sh --score DIR --label "stand-in run, not Claude Code"

If a baseline is already approved and you are also standing in for the reviewer, pass `--stand-in-comparison FILE` with the difference list.

A stand-in result shows that the commands can produce a plan like this. It does not show that Claude Code does.

## Approve a candidate

Review `golden/candidate/` line by line. When you accept it:

    sh 10x/evals/approve-baseline.sh

That copies the candidate to `golden/approved/`. The candidate folder is left unchanged. Commit the approved files if you want them saved in git.

## How a later run is scored

1. Shape gate (`check-shape.sh` on `agent-summary.md`): the eight Explore labels, including a spoken What we found that names an as-of moment and does not label check types, a trail audit that names all five check types with counts, three cards, a deterministic fallback for any model or agent slice, per-method requirements, a value-for-risk Decision, a reason line when a higher slice does not use a model or agent, the safety boundary, no internal-code-looking tokens outside Verify and Code pointers, and **Blocker**, **Clarification questions**, and **Assumptions to confirm** in that order under ## Need your decision, with a cents or units question under Ask, not Assumptions, and each item under Blocker and Clarification questions written as one direct question ending with a question mark. A run that fails this gate fails overall.
2. Baseline comparison: a reviewer checks that the run states the same facts, points to the same files, and proposes the same kind of design for each slice, at the same ambition and the same safety boundary. Each material difference is labeled worse, equivalent, or better. A worse difference fails the run.
