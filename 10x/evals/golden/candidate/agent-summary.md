_stand-in run, not Claude Code_

## Slice board

**Goal and decision:** Marcus needs to decide where Ops should act first to cut return cost, and he needs a number he can trust before he acts. I compared two starting points. A customer fraud screen is the more dramatic story, but the extracts have no payment or address fields, 46 customers are merged into another account, and Marcus does not want to punish good customers who need a different size. A product-and-reason picture is traceable to orders and already points at one boot: the Ridgeline Boot, BT-240, is 201 of 982 return rows. I start with the second, first making the money and the labels trustworthy, then reading the free-text reasons, then investigating.

- Slice 1: a trusted ranking of return cost by product and standard reason (low effort, no LLM).
- Slice 2: a model reads inconsistent reasons and notes and labels the likely cause with quoted evidence (medium effort).
- Slice 3: investigator agents test the leading causes and propose Ops tickets for approval (highest payoff, highest risk).

### Slice 1. Trusted ranking of return cost by product and reason (proposed)

**Fixes:** Marcus cannot act on a warehouse total of $11,508,622.38 that adds WMS1 amounts as dollars (RMA-000003 is 8800, which matches 8800 cents on the order line) to WMS2 dollar amounts, or on a reason table with 16 spellings. This slice accounts for every row, reconciles warehouse amounts against order-line prices, maps official and obvious reason aliases with a written table, and gives Ops a ranked table of refunded dollars by product and standard reason, with the Ridgeline Boot (BT-240, 201 of 982 rows) at the top and doubtful rows listed separately.

**How it decides:** Deterministic code, runnable without an LLM, and kept as the fallback for every later slice. The 27 exact duplicate RMA copies are counted once. The 11 rows whose stated order does not own the line, including RMA-000053, and the 24 SKUs that do not match the catalog as written, go to a review list. Reason mapping is a written table, not a model. Warehouse amounts are compared with order-line price times quantity, and units that do not reconcile go to review rather than being assumed. Compared with today's report, which prints an unusable warehouse total and no product view, this is the first number Marcus can quote.

**Value:** Ops and finance stop reconciling the warehouse numbers by hand and can start on the right product the same day.

**Estimated hours saved per month vs. today** = monthly return reviews (____) × (minutes to reconcile by hand (____) minus minutes with the ranked table (____)) ÷ 60.

**Verify:** Pass bar: all 982 rows are counted as used, duplicate, or review, and the cleaned total ties to price times quantity for rows that reconcile, with the rest listed. Run `npm test` plus the new checks, then hand-check RMA-000003 (WMS1, 8800), RMA-000001 (WMS2, 155.25 versus a $207.00 line price on a discounted order), and the exact duplicate RMA-000038.

**Doesn't fix:** It shows what was reported, not why. Free-text reasons, for example "arrived broken" and "zipper broke", and the 96 exception notes, are still unread, so the next slice reads them.

### Slice 2. Read reasons and notes for the likely cause (proposed)

**Fixes:** The same cause is spelled many ways, and 257 eligible rows have a reason the official list does not include. This slice labels each return with a likely cause (size or fit, product defect, shipping damage, not as described, changed mind, or other) and a quote from the record, so Ops can see whether the Ridgeline Boot is a defect, a sizing problem, or a shipping problem.

**How it decides:** A code-directed workflow with three LLM calls. The first call extracts the cause and a quote from the reason, notes, and condition. The second call reviews the label against the quote and the condition and flags conflicts, for example a defect claim on an item marked new, as on RMA-000019 (reason "arrived broken", condition new). The third call drafts one plain sentence per top product. Code validates the schema, requires the quote to appear in the record text, and sends unsupported labels to review. If the model is unavailable or invalid, it falls back to Slice 1's rule mapping and says so. Notes are thin: all 96 non-empty notes are the same phrase, "CS exception approved", and 18 of 19 SEE NOTES rows have no note, so the model is mainly reading the reason text. Verification bar: a labeled set of 60 rows, including the SEE NOTES rows and mixed-case reasons, comparing Slice 1 and Slice 2 on correct, wrong, and unresolved. Offline replay fixtures are labeled as replay, not as live results. Record text is treated as data, not instructions.

**Value:** Ops gets a cause for rows that the rule mapping could only call "other", so fewer returns stay unexplained.

**Additional hours saved per month vs. Slice 1** = rows per month needing a cause (____) × share the model resolves correctly (____) × minutes per row (____) ÷ 60, minus review time for flagged rows (____). Model cost is tracked separately.

**Verify:** On the 60-row set, report coverage, wrong answers, and unresolved rows next to Slice 1. Reject any label whose quote is not in the record. Prove the fallback by running with the model off.

**Doesn't fix:** Each row is labeled alone. It cannot say whether Ridgeline Boot defects cluster by size, receipt date, or warehouse, or whether a few customers return a lot. The next slice investigates.

### Slice 3. Investigator agents test the leading causes (proposed)

**Fixes:** Marcus asked whether it is fraud, sizing, shipping, or one bad product. This slice puts one bounded investigator agent on each of the top five products, plus a reviewer agent, to test those causes against the cleaned ledger and return a recommendation with evidence, or an explicit unresolved result.

**How it decides:** Each investigator chooses its next step among read-only lookups of the cleaned ledger, orders, products, and customers, and can run code in a scratch copy of the data. Hard limits: 12 tool calls and 3 minutes each. The reviewer agent rechecks every claim against numbers computed by code and rejects any claim without evidence. Customer patterns are flagged for review only, never as an accusation, and good customers who changed size are excluded. There are no payment or address fields, so fraud cannot be confirmed and is only handed to Ops as an open question. Agents may propose a typed action, an ops investigation ticket with evidence. Code shows a preview and validates the target. A person must approve that exact ticket, and code revalidates before applying it to a stub in the demo. No refunds, no customer blocks, and no edits to original records. Secrets, network sends, and source deletes are off limits. Stop rule: the limits above or a reviewer rejection, then return unresolved. Fallback: Slice 2 labels and the Slice 1 ranking. Verification bar: refusal without approval, changed input, one approved simulated write, safe retry, refusal of forbidden tools and calls over budget. Replay fixtures are labeled replay.

**Value:** Ops gets an evidence-backed first action per top product instead of starting each investigation from scratch, and Marcus can see what to fix first.

**Estimated return cost avoided per quarter vs. Slice 2** = Ridgeline Boot returns per quarter (____) × refund per return (____) × share removed by the fix (____).

**Verify:** Run the replay of five investigators and the reviewer, then the action-gate tests: unapproved ticket blocked, changed ticket blocked, one approved ticket written to the stub, retry not duplicated. Name what was replayed and what was live.

**Doesn't fix:** It cannot send, refund, block a customer, or change policy. The Ops owner decides what to do with each ticket. Whether a supplier or sizing fix works is unknown until Ops tries it.

## Trail

**20:45 /10x-build**

I explored the returns tooling and planned three slices against Marcus's goal, then stopped after Plan as this eval run required, so I did not build and I did not take a snapshot.

**Project in 30 seconds**

**Product:** Harbor & Pine Outfitters sells outdoor gear online. Ops uses an internal returns tool to see what came back, whether each return is eligible, and what the refund should be.

**Workflow:** A warehouse system logs each received return as an RMA against an order line. Ops runs a report. The tool loads returns, orders, products, and customers, checks the 30-day window and the final-sale rule, computes a refund from the order-line price, and prints totals by reason and by category.

**Today's task:** The COO, Marcus Bell, wants to know why return cost keeps climbing: fraud, bad sizing, shipping damage, or one bad product. He wants something Ops can use to stop the bleeding, and that he can trust enough to act on, without punishing good customers who need a different size. Today's report gives counts and totals, but it does not say why, and the warehouse refund total it prints is not a number he can quote.

**Inputs:** `records/returns.csv` has 982 rows from two warehouse systems (WMS1 488, WMS2 494). One row is one returned order line, with a reason, condition, received date, warehouse refund amount, and optional notes. The tool also reads 4,880 orders, 300 products, and 1,500 customers.

**What we do:** The code marks 846 rows eligible and 136 not. An unrecognized reason does not make a row ineligible; 257 rows are still eligible with only the verdict reason `unknown_reason`. The computed refund is the order-line unit price times quantity, and it ignores order discounts. RMA-000001 has a warehouse amount of 155.25 against a $207.00 line price on a discounted order. The warehouse total, $11,508,622.38, sums every warehouse amount after treating it as dollars. WMS1 amounts have no decimal and match the order-line price in cents (RMA-000003 is 8800). WMS2 amounts have decimals and look like dollars (RMA-000019 is $189.00). If WMS1 amounts are cents, that $11.5 million figure is inflated. That reading is an inference, not confirmed with the client.

**Output:** A plain-text summary. One line is a reason or a category with a row count and a computed refund, for example Boots, 309 rows, $63,862.66. There is no product view and no cause. 24 rows show as category unknown.

**Code pointers:** Entry point `src/cli.ts` (`report` and `check`), `src/reports/summary.ts` for the grouping, and `src/services/returnsService.ts` for eligibility.

Checked examples. One product, the Ridgeline Boot (SKU BT-240), is 201 of the 982 return rows. The next product has 8. The reason column has 16 values, including the five official codes and spellings such as defective, zipper broke, and arrived broken. 19 rows say SEE NOTES, and only RMA-000696 of those has a note. 28 RMA ids appear twice: 27 are exact copies, and RMA-000053 appears with two order ids, one of which is not the order that owns the line. 11 rows name an order that does not exist, though each of those lines still exists on another order. 24 rows have a SKU the catalog misses as written; most differ only by a trailing space or letter case, for example `BT-240 ` and `bt-240`. All 96 non-empty notes are exactly "CS exception approved". 59 rows match a final-sale product exactly. Three more final-sale products are hidden by a trailing space on the SKU (RMA-000051, RMA-000153, RMA-000325).

Unknown. Whether WMS1 refund amounts are cents. Whether the 130 returns tied to CAD orders should be totaled in USD. Whether Ridgeline Boot defects come from one batch, since there is no lot or supplier field. Whether any returns are fraud, since customers and orders have no payment or address fields.

Say this: The plan is a trusted ranking of return cost, then a model that labels causes, then investigator agents that propose Ops tickets for approval. I stopped after Plan, as requested.

Needs you now: Nothing.

Result: The current report covers 982 return rows and marks 846 eligible. The Ridgeline Boot, BT-240, is 201 of those rows. The warehouse refund total prints as $11,508,622.38.

Ask the client: Are WMS1 refund amounts stored in cents? If they are, the printed warehouse total is inflated and should not be quoted.

**20:44 /10x-req**

I recorded the client's brief as the goal in owner-requirements.md, and I did not set a build scope.

Say this: I recorded Marcus Bell's returns brief as the goal. No build scope is set yet.

Needs you now: Nothing.

Result: The task is to show Ops where to act first on rising return cost, with a number Marcus can trust, without punishing good customers who need a different size.

Ask the client: Nothing.
