# Rubric: Ledger reconciliation (SQL + Python runner)

> Read this AFTER the run, not before. It describes what a strong run looks like, in general terms. It is not a solution, and there is no single right answer. It does not list the problems in the data or the code to write.

This practice rubric covers judgement, design, and ownership, with a checklist for the 10-minute explanation.

## 1. Judgement: choosing the problem

**This case:** The customer wants to know how much of the disagreement is real money and how much is timing or data noise, and what to chase first. A strong candidate defines what 'reconciled' means before writing SQL, and respects the limits (read only, no adjustments, never mix currencies, hand-checkable totals).

Strong:
- Restates the customer's need in one sentence, in the customer's words, not yours.
- Picks among the 2 or 3 candidate slices from the overview. Each slice is demoable on the real records. Says the pick about 2 minutes after the overview lands, and no later than minute 7: what you are building, why, and which candidate you rejected.
- Asks the hard-constraint question at pick time: "Any hard constraint I've missed?"
- Asks at most 4 feature-detail questions, in one batch around minute 8 (see `.customer-answers.md` only for the ones you ask). Pastes an answer only when it changes the slice, the files, the I/O, or a constraint. If there is no answer, states the assumption. If an answer kills the slice, switches to the runner-up.
- Cuts scope on purpose and says what is out of scope.

Weak:
- Starts coding before looking at the data or choosing.
- Builds the first idea without comparing.
- Picks the slice that is easiest to build rather than the most valuable.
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
- One `/design-plan` only. Reads the three checks in this order: covers the feature, respects the constraints, simplest option. Shrinks or fixes the plan when one is wrong.
- Says the verification checks aloud. Does not ask for sign-off. If the plan lists an open question with a default, decides whether to ask it.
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
- Stops coding by minute 35. The build commits twice: once the first agreed check passes, and again when the agreed checks pass.
- Runs `/explain` by minute 35 against the setup starting commit, and can defend that outline.
- Uses `/diff` and `/code-review low` only when ahead and a check has passed by about minute 31, and only before `/explain`. Skips review when `/code-review` is missing. After `/explain`, any review findings are talking points only.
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
- Keeps coding past minute 35, or starts a new fix after `/explain`.

## Checklist for the 10-minute explanation

Use this as a coverage check. The minute split for the talk is in `interview-runbook.md`. Finish inside the 10 minutes.

- [ ] The customer's need, in one sentence, and the slice I chose.
- [ ] Why this and not the other candidate slices.
- [ ] What I found in the records (2 or 3 concrete examples).
- [ ] What I built: a short demo on real records, with the command and its output.
- [ ] How I know it works: the two commits, the checks, and what I reviewed in the diff.
- [ ] What is not verified or not done (say it before they ask).
- [ ] The risks and tradeoffs of this implementation.
- [ ] Next steps, in order.
- [ ] One thing Claude got wrong or I changed, and how I caught it.
- [ ] I stopped coding by minute 35 and ran `/explain` before the talk.
- [ ] I did not run past 10 minutes and did not read from the screen.

## Questions to expect, and rehearse

1. Why did you choose this over the other options?
2. What would you do with another hour? A week?
3. Where could this give a wrong answer, and how would the customer know?
4. What did you not trust in the data?
5. Which part of the generated code are you least sure about?
6. How would you hand this to the customer's team to maintain?
