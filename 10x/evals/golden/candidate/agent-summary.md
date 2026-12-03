_stand-in run, not Claude Code_

## Now

No slice is built yet, and nothing is running. I stopped after Plan, as this eval run required.

Say this: We build Slice 1 first because it gives the most value for the least risk, a trusted refund ranking that we can verify without a model.

## Needs you

**Blocker:** None

**Ask the client:**

- Does one of the warehouse systems store refunds in cents rather than dollars, so that the printed warehouse total should be treated as inflated and not quoted?
- Should the 130 returns tied to orders paid in Canadian dollars be totaled in US dollars?
- Should time checks use December 3, 2026, Pacific Time (the run night) as the as-of moment, or an extract date you name?
- One return id appears twice with two different order numbers, and only one of those orders owns the line: which row should count, if we hold both rows until you say?

**Assumptions to confirm:**

- For this first ranking, exact duplicate returns count once, so a copied row does not inflate the product total.
- Rows that do not match an order or the catalog are sent to a review list instead of being guessed, so the ranking only includes rows we can trace.

## Slice board

Slice 1 finds where return cost comes from, ranking refunds by product and reason with totals Ops can trust.
Slice 2 explains why, reading what customers wrote to label the likely cause of each return.
Slice 3 acts on it, with agents investigating the top products and proposing fixes to Ops for approval.
**Decision:** We build Slice 1 first because it gives the most value for the least risk, a trusted refund ranking that we can verify without a model.

### Slice 1. Trusted ranking of return cost by product and reason (proposed)

**Fixes:** The report's $11.5 million total is wrong, because one warehouse system's cents are read as dollars, and return reasons come in 16 spellings. This slice cleans that up and ranks refund cost by product and reason, so Ops knows where to look first.

**How it works:** Plain code, no model. Duplicates count once, and rows that don't match an order or the catalog are sent to a review list instead of being guessed. Later slices fall back to this one if they fail.

**Value:** Ops and finance stop reconciling the warehouse numbers by hand and can start on the right product the same day.

**Estimated hours saved per month vs. today** = monthly return reviews (____) × (minutes to reconcile by hand (____) minus minutes with the ranked table (____)) ÷ 60.

**Verify:** Run the tests. All 982 rows are counted as used, duplicate, or review. The cleaned total ties to price times quantity for rows that reconcile. Hand-check one cents amount, one dollar amount on a discounted order, and one exact duplicate. The Ridgeline Boot is 201 of 982 return rows as written, and 207 once messy product codes are folded.

**Doesn't fix:** It shows what was reported, not why. The next slice reads free-text reasons and notes.

### Slice 2. Read reasons and notes for the likely cause (proposed)

**Fixes:** The same cause is spelled many ways, so Ops cannot see whether the leading boot is a defect, a sizing problem, or a shipping problem. This slice labels each return with a likely cause and a quote from the record.

**How it works:** Three model calls. The first reads each return and picks the likely cause with a supporting quote. The second checks that cause against the item's condition and flags conflicts. The third writes one plain sentence per top product. Code then checks that every quote really appears in the record. If the model fails, it falls back to Slice 1. Record text is treated as data, not instructions.

**Value:** Ops gets a cause for rows that the rules could only call "other".

**Additional hours saved per month vs. Slice 1** = rows per month needing a cause (____) × share the model resolves correctly (____) × minutes per row (____) ÷ 60, minus review time for flagged rows (____). Model cost is tracked separately.

**Verify:** On a labeled set, report coverage, wrong answers, and unresolved rows next to Slice 1. Reject any label whose quote is not in the record. Prove the fallback with the model off. Replays are labeled as replays, not live results.

**Doesn't fix:** Each row is labeled alone, so patterns across returns are still unknown. The next slice investigates.

### Slice 3. Investigator agents test the leading causes (proposed)

**Fixes:** Slice 2 tells Ops what customers say went wrong, but not why or what to do about it. This slice has agents dig into the top products, for example checking whether boot defects cluster by size or warehouse, and come back with a recommended fix and the evidence, or say plainly that the cause is still unclear.

**How it works:** One investigator agent per top product, plus a reviewer, with hard limits on tool calls and time, working only in a scratch copy of the data. A proposed Ops ticket is previewed, approved by a person, and written only to a stub. No refunds, customer blocks, or edits to original records. Secrets, network sends, and source deletes are off limits. If the agents fail, fall back to Slices 1 and 2.

**Value:** Ops gets an evidence-backed first action per top product, and Marcus can see what to fix first.

**Estimated return cost avoided per quarter vs. Slice 2** = Ridgeline Boot returns per quarter (____) × refund per return (____) × share removed by the fix (____).

**Verify:** Replay the investigators and the reviewer. An unapproved or changed ticket is blocked. One approved ticket is written to the stub, and a retry does not duplicate it. Name what was replayed and what was live.

**Doesn't fix:** It cannot send, refund, block a customer, or change policy. The Ops owner decides what to do with each ticket.

## Trail

**11:25 /10x-build**

I explored the returns tooling, profiled the records against the refund action on Time, State, Consistency, Identity, and Completeness, and planned three slices against Marcus's goal, then stopped after Plan as this eval run required, so I did not build and I did not take a snapshot.

I compared two starting points. Out of scope: a customer fraud screen, because the extracts have no payment or address fields, and Marcus does not want to punish good customers who need a different size. A product-and-reason picture is traceable to every number through an order, and one boot already stands out (the Ridgeline Boot is 201 of 982 return rows as written, and 207 once messy product codes are folded). Slice 1 is the highest value for the least risk: a trusted refund ranking that we can verify without a model.

**Project in 30 seconds**

**Product:** Harbor & Pine sells outdoor gear. Ops uses this tool to check return eligibility and refunds.

**Workflow:** Ops runs a report that checks policy, computes refunds, and prints totals by reason and category.

**Today's task:** Marcus Bell needs to know why return cost is rising and where Ops should act. Today's report does not answer that.

**Inputs:** One return is an order line with a reason, amount, and notes, plus orders, products, and customers.

**What the code does:** The code checks the 30-day and final-sale rules and computes a refund from the order-line price. It skips reason cleanup and notes.

**Output:** A summary by reason and category, with no product view or cause.

**What we found:** As of December 3, 2026, Pacific Time, the files have received and order dates but no due, expiry, or good-through fields, so nothing is stale against the run night. Dollar totals below use the order-line price except the printed warehouse total. Time: 71 returns arrived more than 30 days after the order ($14,463.63), and 2 have a received date before the order ($550.00) but are still marked eligible. State: every matched order is delivered; 64 returns are for discontinued products ($17,773.76); 62 are final sale, including 3 hidden by a trailing space; 31 sit on closed accounts ($5,039.85); 20 sit on merged accounts ($5,122.88). Consistency: one warehouse system records refunds in cents and the report reads them as dollars, so the printed $11,508,622.38 total is inferred and needs confirmation; 130 returns sit on Canadian-dollar orders ($41,646.00); 68 of 971 matched amounts do not agree with the order line as dollars or as cents. Identity: 28 return ids appear twice (56 rows, $17,302.68 on 55 lines); 11 name a missing order; 24 product codes miss the catalog as written and all match after trim and case. Completeness: 11 returns have a blank reason ($2,219.96 on 10 lines); other required fields are filled and readable. The Ridgeline Boot is 201 of 982 as written, and 207 once messy codes are folded.

**Code pointers:** See `src/cli.ts`, `src/reports/summary.ts`, and `src/services/returnsService.ts`.

Full data audit, checked on the records with a script for Time, State, Consistency, Identity, and Completeness. There are 982 return rows from two warehouse systems (488 and 494), plus 4,880 orders, 300 products, and 1,500 customers, 46 of them merged. The report marks 846 rows eligible and 136 not. An unrecognized reason does not make a row ineligible; 257 eligible rows still have a reason the official list does not include. The computed refund is the order-line unit price times quantity, and it ignores order discounts. One discounted order shows a warehouse amount of 155.25 against a $207.00 line price. The warehouse total prints as $11,508,622.38 because the money parser treats every warehouse amount as dollars. One warehouse system's amounts have no decimal and match the order-line price in cents (for example 8800). The other system's amounts have decimals and look like dollars (for example $189.00). Of 971 returns that match an order line, 458 warehouse amounts match as dollars, 445 match as integer cents, and 68 match neither; those 68 sit at 75, 80, 85, or 90 percent of the line price (16, 17, 19, and 16 rows). The reason column has 16 values. 19 rows say to see the notes, and only one of those has a note. 28 return ids appear twice: 27 are exact copies, and one id appears with two order ids, one of which is not the order that owns the line. Those 56 rows total $17,302.68 at the order-line price on the 55 that match a line. 11 rows name an order that does not exist, though each of those lines still exists on another order. 24 rows have a product code the catalog misses as written; all 24 match a catalog code after trimming and folding case. All 96 non-empty notes are exactly the same customer-service exception phrase. 59 rows match a final-sale product exactly, $13,537.72 at the order-line price on the 57 that match an order. Three more final-sale products are hidden by a trailing space on the product code, $525.99. 130 returns are tied to orders paid in Canadian dollars, $41,646.00 at the order-line price.

Time: the records have a received date on every return and a placed date on every order. Products and customers have no date or time fields. There is no due, expiry, or good-through field, so there is no overdue or expired staleness to measure against the run night. As of December 3, 2026, Pacific Time, no received date and no order date is after that moment (received dates run from January 15, 2025, to March 31, 2026; order dates run from October 1, 2025, to March 28, 2026). The only time rule in the current code is the 30-day window from the order date to the received date: 71 returns fall outside that window, $14,463.63 at the order-line price. Two returns have a received date before the order was placed, $550.00, and the 30-day check still marks both eligible because a negative day count is treated as within the window.

State: every one of the 971 returns that match an order sits on a delivered order; none sit on a cancelled or closed order. 64 returns are for discontinued products, $17,773.76. 31 returns sit on closed customer accounts, $5,039.85. 20 returns sit on merged customer accounts, $5,122.88. 62 returns are final-sale items, including the 3 hidden by a messy product code.

Identity and Completeness are in the counts above. Completeness: 11 returns have a blank reason, $2,219.96 at the order-line price on the 10 that match an order line. No other required field is empty. Every warehouse amount is readable once dollar signs and commas are stripped. The Ridgeline Boot is 201 of 982 rows as written, and 207 once the 6 messy product codes for that boot are folded.

Result: The current report covers 982 return rows and marks 846 eligible. The Ridgeline Boot is 201 of those rows as written, and 207 once messy product codes are folded. The warehouse refund total prints as $11,508,622.38.

**21:26 /10x-req**

I recorded the client's brief as the goal in owner-requirements.md, and I did not set a build scope.

Result: The task is to show Ops where to act first on rising return cost, with a number Marcus can trust, without punishing good customers who need a different size.
