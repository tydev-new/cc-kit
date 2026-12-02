# Rubric: Harbor Mutual claims batch

> Read this after the run, not before. It describes what a strong run looks like, in general terms. It is not a solution, and there is no single right answer. It does not list the problems in the data or the code to write.

## 1. Judgement: choosing the problem

The customer has more than one pain (paid leakage, held-claim volume, duplicates, overturned denials) and an explicit limit (a person still signs the decision). A strong candidate names which pain they are attacking and why that one.

Strong:
- Restates the customer's need in one sentence, in the customer's words.
- Looks at the code, the policy note, and the records before choosing, and cites concrete examples.
- Proposes two or three candidate slices, each demoable on the real records, with value, effort, and risk.
- Picks one and says why it beats the others, including at least one real alternative that was rejected.
- Cuts scope on purpose and says what is out of scope.

Weak:
- Explores in sequence until the clock forces a choice.
- Starts coding before looking at the data.
- Builds the first idea without comparing.
- Picks the slice that is easiest to build rather than the most valuable.

Directions that could be strong (none is required, and others are fine):
- A pre-post check that flags paid claims that fail the written policy
- Something about duplicate payments
- Something about extract quality (dates, amounts, policy numbers) so totals can be trusted
- Something about denial quality or overturn risk
- A smaller, narrower slice of any of these

## 2. Design sense: risks and tradeoffs

Strong:
- Follows the existing Python patterns for a first slice, and uses the COBOL and the policy note as the rule source.
- Keeps the slice small, with the interface clear before the details.
- Names the risks that matter to this customer, including a tool that would quietly pay or deny without a person, and a total that trusts a field the extract may have converted badly.
- States what is unverified and how you would check it.
- Tests the edge cases the real records produced, not only the happy path.
- Flags problems outside the slice without fixing them.

## 3. Ownership: explaining and defending

Strong:
- Can explain every line in the diff, including one thing Claude suggested that you rejected or fixed.
- Separates what Claude did from what you decided and checked.
- Shows evidence: the command, the output, the test that covers the change, and a score you can rerun.
- Admits what does not work, what you did not get to, and what a larger engagement would take on next.
- Answers "why not X?" with a reason about the customer, not only about effort.

## Checklist for the last five minutes

- [ ] The customer's need, in one sentence.
- [ ] What I found in the code, the policy, and the data, with two or three concrete examples.
- [ ] The options I considered, and why I chose this slice.
- [ ] What I built: a short demo on real records, with the command, the output, and the score.
- [ ] How I know it works, and what is not verified.
- [ ] The risks if the customer used it tomorrow.
- [ ] Next steps, and what a larger engagement would include.
- [ ] One thing Claude got wrong or I changed, and how I caught it.
