_stand-in run, not Claude Code_

Cap: about 5 minutes. This is the first /10x-build.

**Project in 30 seconds**

**Product:** Harbor & Pine sells outdoor gear. Ops uses this tool to check return eligibility and refunds.

**Workflow:** Ops runs a report that checks policy, computes refunds, and prints totals by reason and category.

**Today's task:** Marcus Bell needs to know why return cost is rising and where Ops should act. Today's report does not answer that.

**Inputs:** One return is an order line with a reason, amount, and notes, plus orders, products, and customers.

**What the code does:** The code checks the 30-day and final-sale rules and computes a refund from the order-line price. It skips reason cleanup and notes.

**Output:** A summary by reason and category, with no product view or cause.

**What we found:** The $11.5 million refund total is inflated, because one warehouse system records refunds in cents and the report reads them as dollars (inferred, needs client confirmation). The Ridgeline Boot is 201 of 982 rows.

**Code pointers:** See `src/cli.ts`, `src/reports/summary.ts`, and `src/services/returnsService.ts`.
