_stand-in run, not Claude Code_

Cap: about 5 minutes. This is the first /10x-build.

**Project in 30 seconds**

**Product:** Harbor & Pine sells outdoor gear. Ops uses this tool to check return eligibility and refunds.

**Workflow:** Ops runs a report that checks policy, computes refunds, and prints totals by reason and category.

**Today's task:** Marcus Bell needs to know why return cost is rising and where Ops should act. Today's report does not answer that.

**Inputs:** One return is an order line with a reason, amount, and notes, plus orders, products, and customers.

**What the code does:** The code checks the 30-day and final-sale rules and computes a refund from the order-line price. It skips reason cleanup and notes.

**Output:** A summary by reason and category, with no product view or cause.

**What we found:** As of December 3, 2026, Pacific Time, the files have received and order dates but no due, expiry, or good-through fields, so nothing is stale against the run night. Dollar totals below use the order-line price except the printed warehouse total. Time: 71 returns arrived more than 30 days after the order ($14,463.63), and 2 have a received date before the order ($550.00) but are still marked eligible. State: every matched order is delivered; 64 returns are for discontinued products ($17,773.76); 62 are final sale, including 3 hidden by a trailing space; 31 sit on closed accounts ($5,039.85); 20 sit on merged accounts ($5,122.88). Consistency: one warehouse system records refunds in cents and the report reads them as dollars, so the printed $11,508,622.38 total is inferred and needs confirmation; 130 returns sit on Canadian-dollar orders ($41,646.00); 68 of 971 matched amounts do not agree with the order line as dollars or as cents. Identity: 28 return ids appear twice (56 rows, $17,302.68 on 55 lines); 11 name a missing order; 24 product codes miss the catalog as written and all match after trim and case. Completeness: 11 returns have a blank reason ($2,219.96 on 10 lines); other required fields are filled and readable. The Ridgeline Boot is 201 of 982 as written, and 207 once messy codes are folded.

**Code pointers:** See `src/cli.ts`, `src/reports/summary.ts`, and `src/services/returnsService.ts`.
