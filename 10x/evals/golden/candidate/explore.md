_stand-in run, not Claude Code_

Cap: about 5 minutes. This is the first /10x-build.

**Project in 30 seconds**

**Product:** Harbor & Pine sells outdoor gear. Ops uses this tool to check return eligibility and refunds.

**Workflow:** Ops runs a report that checks policy, computes refunds, and prints totals by reason and category.

**Today's task:** Marcus Bell needs to know why return cost is rising and where Ops should act. Today's report does not answer that.

**Inputs:** One return is an order line with a reason, amount, and notes, plus orders, products, and customers.

**What the code does:** The code checks the 30-day and final-sale rules and computes a refund from the order-line price. It skips reason cleanup and notes.

**Output:** A summary by reason and category, with no product view or cause.

**What we found:** As of December 3, I checked the data for anything that would make the ranking wrong. The printed warehouse total of $11.5 million can't be trusted, because one system appears to store refunds in cents. 130 returns are on Canadian-dollar orders, so they need a conversion before we add them up. 28 returns appear twice, and 68 amounts don't match the order in either dollars or cents, so those go to review rather than into the total. The top product is the Ridgeline Boot, with 207 returns once messy product codes are cleaned up, not 201.

**Code pointers:** See `src/cli.ts`, `src/reports/summary.ts`, and `src/services/returnsService.ts`.
