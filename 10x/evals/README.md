# Plan eval (golden case)

This eval checks one thing: when /10x-build is run on a fixed customer case, does it explore well and plan three slices that are ambitious and safe? It is not part of pytest and it is not part of the client install. It is a tool for the kit author.

## The golden case

One fixed, original, fictional case: `cases/returns` (Harbor & Pine Outfitters, synthetic records). The offline pytest tests use the same case. The other cases in `cases/` are for mock practice only, and nothing here depends on them.

## Files

- `reference-slices.md`: three reference slices. This is one example of a good, ambitious, safe answer. It is not text to match.
- `rubric.md`: the checks. Script checks are deterministic. Judgment checks are made by a reviewer.
- `check-shape.sh`: the deterministic checks for the Explore text and the Slice board.
- `run-plan-eval.sh`: runs the whole eval with Claude Code, or scores saved text.
- `results/`: saved results. Each file says whether it came from a real Claude Code run or a stand-in run.

## Run it with Claude Code

Use your existing Claude Code login. The script never uses an API key and unsets `ANTHROPIC_API_KEY` for its own calls.

    sh 10x/evals/run-plan-eval.sh

It copies `cases/returns/repo` to a temporary project, installs the kit, runs /10x-req and /10x-build with `claude -p`, stops after Plan, extracts the Slice board, runs the shape checks, asks a second `claude -p` call to judge the board against the rubric and the reference, and writes a results file. If `claude` is missing or not logged in, it exits with a clear message and you use stand-in mode.

## Stand-in mode

When Claude Code is not available, another assistant follows the installed /10x-build Plan instructions on the case, as Claude would, and saves the Explore text as `explore.md` and the board as `board.md` in a folder. That assistant then writes `judgment.md` with one `J1` to `J4` line each (`PASS` or `FAIL` and a reason). Then score the folder:

    sh 10x/evals/run-plan-eval.sh --score results/<folder> --label "stand-in run, not Claude Code"

A stand-in result shows that the commands can produce a good plan. It does not show that Claude Code does, and the same author wrote the reference, so treat its judgment lines with care.
