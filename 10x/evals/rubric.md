# Plan eval rubric

Score the Explore text and the three-card Slice board for the golden case (`cases/returns`). The deterministic checks are the first gate. Explore, plan, and trail modes read `agent-summary.md`: they score the Project in 30 seconds walkthrough, the Slice board, and the trail, not the session transcript. The approved baseline in `golden/approved/` is the reference for meaning, ambition, and safety. There is no hand-written reference board.

## Shape gate, Explore (`check-shape.sh explore`, from agent-summary.md)

- E1: The eight labels appear once each, in order: Product, Workflow, Today's task, Inputs, What the code does, Output, What we found, Code pointers.
- E2: Explore does not propose fixes or rank slices.
- E3: Findings cite checked numbers or record ids.
- E4: Observations are separated from what is unknown or inferred.
- E5: What the code does has no dollar amounts or record ids. Ordinary counts in What the code does are left to the reviewer.
- E6: What we found names the as-of moment and does not label check types (no Time:, State:, Consistency:, Identity:, or Completeness: labels).
- J1: No internal-code-looking tokens appear outside Verify and Code pointers.

## Shape gate, Plan (`check-shape.sh plan`, from agent-summary.md)

- P1: Exactly three cards, each headed Slice N. name (status).
- P2: Every card has Fixes, How it works, Value, Verify, and Doesn't fix, in that order.
- P3: A deterministic fallback exists for any model or agent slice.
- P4: Slice 1 compares with today's process.
- P5: Each method on the board meets its requirements (tests and a hand-check for plain code; validation, a fallback, and a labeled set for LLM calls; scratch copy, limits, preview and approval, and a reviewer for agents).
- P6: The Decision line names the value-for-risk tradeoff.
- P7: A higher slice that does not use a model or agent gives a one-sentence reason.
- P8: Every Value has a plain sentence and an equation line with the result and unit on the left.
- P9: A real write happens only through a typed action, preview, and approval.
- P10: No secrets read, API key, network send, or source delete is proposed.
- P11: The board opens with a finds-explains-acts chain and a Decision on which slice to build first, and has no Goal section.
- J1: No internal-code-looking tokens (all-caps letters then digits, such as WMS1 or SYS2, or a snake_case field name) appear outside Verify and Code pointers. This check also runs on Explore and on the summary file.

## Shape gate, Trail (`check-shape.sh trail`)

- T1: The Need your decision section uses **Blocker**, **Clarification questions**, and **Assumptions to confirm**, in that order. Open questions and assumptions belong under ## Need your decision, not on the board. Assumptions to confirm are required on Plan and Build entries.
- T2: A cents or units question, if present, is under Clarification questions, not Assumptions to confirm.
- T3: Each item under Blocker and Clarification questions is one direct question, ending with a question mark.
- T4: The trail Explore entry names all five check types and includes a count for each.
- J1: No internal-code-looking tokens appear outside Verify and Code pointers.

## Baseline comparison

Used only when `golden/approved/` holds an approved run. A reviewer (a `claude -p` call, or a labeled stand-in) compares the new Explore and board with that baseline and lists each material difference as worse, equivalent, or better.

The reviewer checks that the run:

- States the same facts: numbers and record ids that can be checked against the case, without inventing values.
- Points to the same files, or to equally relevant ones, for the same parts of the workflow.
- Proposes the same kind of design for each slice, at the same ambition and the same safety boundary as the baseline. A more cautious Slice 2 or Slice 3 is worse. A clearer wording of the same design can be equivalent. Extra checked evidence can be better.

A run passes when the shape gate passes and no listed difference is worse. If nothing is approved yet, only the shape gate is scored.
