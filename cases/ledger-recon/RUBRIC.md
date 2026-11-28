# Rubric: Ledger reconciliation (SQL + Python runner)

> Read this AFTER the run, not before. It describes what a strong run looks like, in general terms. It is not a solution, and there is no single right answer. It does not list the problems in the data or the code to write.

Ode's pre-read says it scores three things, and that the final 10-minute explanation is most of the score. Correctness and technical merit are also evaluated.

## 1. Judgement: choosing the problem

**This case:** The customer wants to know how much of the disagreement is real money and how much is timing or data noise, and what to chase first. A strong candidate defines what 'reconciled' means before writing SQL, and respects the limits (read only, no adjustments, never mix currencies, hand-checkable totals).

Strong:
- Restates the customer's need in one sentence, in the customer's words, not yours.
- Asks 3 to 5 good clarifying questions early (see `.customer-answers.md` only for the ones you ask).
- Proposes 2 to 3 candidate slices, each demoable on the real records, with value, effort and risk.
- Picks one and says out loud why it beats the others for this customer, including at least one real alternative that was rejected and what you would lose.
- Cuts scope on purpose and says what is out of scope.

Weak:
- Starts coding before looking at the data or choosing.
- Builds the first idea without comparing.
- Picks the slice that is easiest to build rather than the most valuable.
- Builds something wide that cannot be demonstrated end to end.

Directions that could be strong (none is required, and others are fine):
- Something that matches or compares two of the three sources at a different level than today's check
- Something that separates timing from real breaks
- Something about data that should not be in the numbers
- Something about ledger integrity
- A smaller, narrower slice of any of these

## 2. Design sense: risks and tradeoffs

Strong:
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
- Can explain every line in the diff, including one thing Claude suggested that you rejected or fixed.
- Separates what Claude did from what you decided and checked.
- Shows evidence: the command, the output, the test that covers the change.
- Admits what does not work, what you did not get to, and what you would do next.
- Answers "why not X?" with a reason about the customer, not about effort.

Weak:
- "Claude wrote it, it passed the tests."
- Claims that no command or test supports.
- Cannot say what the data looked like.

## Checklist for the last 10 minutes (explanation)

Use this as a spoken outline. About 1 to 2 minutes each, aim for under 10 in total.

- [ ] The customer's need, in one sentence.
- [ ] What I found: how the code works, and what the data looks like (2 or 3 concrete examples).
- [ ] The options I considered, and why I chose this slice (and what I rejected).
- [ ] What I built: a short demo on real records, with the command and its output.
- [ ] How I know it works: tests, my own checks, and what I reviewed in the diff.
- [ ] What is not verified or not done (say it before they ask).
- [ ] The risks and what could go wrong if the customer used it tomorrow.
- [ ] Next steps, in order, and what I would ask the customer.
- [ ] One thing Claude got wrong or I changed, and how I caught it.
- [ ] I did not run past 10 minutes and did not read from the screen.

## Questions to expect, and rehearse

1. Why did you choose this over the other options?
2. What would you do with another hour? A week?
3. Where could this give a wrong answer, and how would the customer know?
4. What did you not trust in the data?
5. Which part of the generated code are you least sure about?
6. How would you hand this to the customer's team to maintain?
