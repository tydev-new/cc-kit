# Rubric: Ledger reconciliation (SQL + Python runner)

> Read this AFTER the run, not before. It describes what a strong run looks like, in general terms. It is not a solution, and there is no single right answer. It does not list the problems in the data or the code to write.

This practice rubric covers judgement, design, and ownership, with a checklist for your timed walkthrough.

## 1. Judgement: choosing the problem

**This case:** The customer wants to know how much of the disagreement is real money and how much is timing or data noise, and what to chase first. A strong candidate defines what 'reconciled' means before writing SQL, and respects the limits (read only, no adjustments, never mix currencies, hand-checkable totals).

Strong:
- Restates the customer's need in plain language.
- Plans three slices and builds the smallest useful result first. Explains what will be demoable and what has to wait.
- Distinguishes an absolute blocker from an assumption the first slice can safely work around.
- Reads Assumptions to confirm and asks only what matters. Records answers with `/10x-req`. Narrows the slice or sends ambiguous records to review rather than guessing.
- Cuts scope on purpose and says what is out of scope.

Weak:
- Starts coding before looking at the data or choosing.
- Starts a larger slice before the first useful result is verified.
- Builds something easy but not useful to the customer.
- Builds something wide that cannot be demonstrated end to end.
- Redesigns from scratch when one answer kills the slice.

Directions that could be strong (none is required, and others are fine):
- Something that matches or compares two of the three sources at a different level than today's check
- Something that separates timing from real breaks
- Something about data that should not be in the numbers
- Something about ledger integrity
- A smaller, narrower slice of any of these

## 2. Design sense: risks and tradeoffs

Strong:
- States what the slice reads and produces, what it excludes, and how to verify it before editing.
- States the pass bar aloud and checks one normal path and one realistic exception.
- Follows the existing patterns and style. Copies the shape of the existing feature rather than inventing a new one.
- Keeps the slice small, with the interface clear before the details.
- Names the risks that matter to this customer:
  - A join that multiplies rows and inflates totals
  - Adding amounts in different currencies or units
  - Reporting a total the controller cannot reproduce by hand
- States what is unverified and how you would check it.
- Tests the edge cases that real records produced, not only the happy path.
- Flags problems outside the slice (parking lot) without fixing them.

Data handling:
- Whether the candidate looked at the real records before choosing, and cited at least two concrete examples of messy data they saw (a reference, an amount, a timestamp, a merchant).
- Whether they hand-checked at least one result against the source files before trusting a query.
- Whether they noticed any place where the existing query's assumptions don't hold on the real records, and said so even if they did not fix it.
- Whether schema changes went through a new numbered migration and are tested.

## 3. Ownership: explaining and defending

Strong:
- Stops new edits before the walkthrough buffer and preserves the last verified result.
- Uses the Demo pitch in `agent-summary.md` and checks the changes against the starting commit.
- Reviews the changes before the walkthrough and says what remains unverified.
- Can explain every line in the diff, including one thing Claude suggested that you rejected or fixed.
- Defends why this slice was the best thing to build.
- Separates what Claude did from what you decided and checked.
- Shows evidence: the command, the output, the test that covers the change.
- Admits what does not work, what you did not get to, and what you would do next.
- Answers "why not X?" with a reason about the customer, not about effort.

Weak:
- "Claude wrote it, it passed the tests."
- Claims that no command or test supports.
- Cannot say what the data looked like.
- Starts a new change during the walkthrough buffer.

## Walkthrough checklist

Use this with the [runbook](../../interview-runbook.md). Finish within your allotted time.

- [ ] The customer's need, in one sentence, and the slice I chose.
- [ ] Why this and not the other candidate slices.
- [ ] What I found in the records (2 or 3 concrete examples).
- [ ] What I built: a short demo on real records, with the command and its output.
- [ ] How I know it works: the checks, actual output, and what I reviewed in the diff.
- [ ] What is not verified or not done (say it before they ask).
- [ ] The risks and tradeoffs of this implementation.
- [ ] Next steps, in order.
- [ ] One thing Claude got wrong or I changed, and how I caught it.
- [ ] I stopped editing before the walkthrough buffer.
- [ ] I finished in time and could explain the demo without reading it.

## Questions to expect, and rehearse

1. Why did you choose this over the other options?
2. What would you do with another hour? A week?
3. Where could this give a wrong answer, and how would the customer know?
4. What did you not trust in the data?
5. Which part of the generated code are you least sure about?
6. How would you hand this to the customer's team to maintain?
