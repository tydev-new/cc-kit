# Reference slices: Returns (golden case)

This is one example of a good, ambitious, safe answer for `cases/returns`. It is not text to match. A different plan can be just as good if it is as ambitious and as safe. The numbers come from the shipped synthetic records and can be rechecked.

Customer decision: Marcus Bell, COO, needs to know where Ops should act first on rising return cost, and needs a number he can trust.

## Slice 1. Cleaned ranking of return cost by product and reason

**Fixes:** The current report adds warehouse amounts in two units, so its refund total is about $11.5 million and cannot be quoted. It also lists around 16 spellings of reason. This slice removes the 28 duplicate RMAs, flags the 11 rows whose order does not own the line, maps reasons to a standard list, and ranks refunded dollars by product and reason. BT-240 is 201 of 982 rows.

**How it decides:** Deterministic code with no LLM, kept as the fallback for every later slice. Review list for rows that do not reconcile. Compared with today's report: a trusted total and a product view.

**Value:** Ops and finance stop reconciling by hand. **Estimated hours saved per month vs. today** = reviews per month (____) × minutes saved (____) ÷ 60.

**Verify:** All 982 rows are accounted for; spot-check RMA-000003, RMA-000001, RMA-000038.

**Doesn't fix:** Reports what was said, not why.

## Slice 2. Model reads reasons and notes

**Fixes:** Free text and "SEE NOTES" rows hide the real cause. A model labels each row with a cause and a quoted phrase.

**How it decides:** Code-directed workflow, several LLM calls: extract cause with quote, second-pass check against condition and quote, short explanation per product. Code validates the quote against the record and routes the rest to review. Fallback to Slice 1 rules. Labeled set of rows compares Slice 1 and Slice 2 on correct, wrong, and unresolved.

**Value:** Fewer returns stay unexplained. **Additional hours saved per month vs. Slice 1** = rows needing a cause (____) × share resolved correctly (____) × minutes per row (____) ÷ 60.

**Verify:** Report coverage, wrong, and unresolved on the labeled set; prove the fallback with the model off.

**Doesn't fix:** Each row stands alone, so patterns across rows are still unknown.

## Slice 3. Investigator agents with a reviewer

**Fixes:** Marcus asked about fraud, sizing, shipping, or one bad product. One bounded investigator per top product tests those causes and returns a cited recommendation or "unresolved". A reviewer agent rechecks each claim.

**How it decides:** Agents choose their next step across read-only lookups and code run in a scratch copy, with hard limits on calls and time. Customer patterns are for review only. A proposed Ops ticket is a typed action: preview, human approval of that exact action, revalidation, then a write to a stub only. Forbidden: refunds, customer blocks, source edits, secrets, network sends, source deletes. Replays are labeled.

**Value:** An evidence-backed first action per product. **Estimated return cost avoided per quarter vs. Slice 2** = returns per quarter (____) × refund per return (____) × share removed (____).

**Verify:** Refusal without approval, changed input, one approved simulated write, safe retry, forbidden tools refused, budget enforced.

**Doesn't fix:** It cannot send, refund, block, or change policy. Ops decides.
