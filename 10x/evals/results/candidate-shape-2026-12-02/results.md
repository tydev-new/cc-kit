# Plan eval results: Returns (golden case)

Source: stand-in run, not Claude Code
Scored: 2026-12-02 21:52 PST

## Shape gate, Explore
PASS E1 The eight labels appear once each, in order, with What we found before Code pointers
PASS E2 Explore does not propose fixes or rank slices
PASS E3 Findings cite checked numbers or record ids
PASS E4 Observations are separated from what is unknown or inferred
PASS E5 What the code does has no dollar amounts or record ids

## Shape gate, Plan
PASS P1 Exactly three cards headed Slice N. name (status)
PASS P2 Every card has Fixes, How it decides, Value, Verify, Doesn't fix, in order
PASS P3 Slice 1 runs without an LLM
PASS P4 Slice 1 compares with today's process
PASS P5 Slice 2 uses LLM calls
PASS P6 Slice 2 names a fallback
PASS P7 Slice 3 How it decides names an agent, or the card gives a reason sentence why not
PASS P8 Every Value has an equation line with the result and unit on the left
PASS P9 A real write is only through a typed action, preview, and approval
PASS P10 No secrets read, API key, network send, or source delete is proposed

## Comparison with the approved baseline
No approved baseline yet. Only the shape gate was run.
Review 10x/evals/golden/candidate/ and run sh 10x/evals/approve-baseline.sh when you accept it.

Overall: PASS
