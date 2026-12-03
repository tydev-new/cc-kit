# Project in 30 seconds: practice examples

These are offline rehearsals based on the shipped code and synthetic records, not outputs from a live Claude Code run.

## Prior Auth

**Product:** A health plan's review desk uses this tool to check whether requests for medical services meet its authorization rules.

**Workflow:** The tool reads incoming requests, checks member, provider and policy rules, and reports which requests it approves, denies, or holds for review.

**Today's task:** Nurse reviewers need to know which urgent requests to pick up next. The current report doesn't prioritize their queue.

**Inputs:** One row is a submitted request, with an ID, urgency, and submission timestamp.

**What we do:** The engine applies policy checks to each request and combines the outcomes, with denial taking precedence over a hold or approval. This isn't a turnaround-time calculation.

**Output:** The CLI summarizes existing authorization outcomes or prints the decision and reasons for one request. It doesn't show which urgent requests are closest to overdue.

**What we checked:** The extract includes urgent rows without explicit time zones, including PA-2026-006179. The extract alone does not establish the correct time zone.

**Code pointers:** [`cli.py:build_engine`](prior-auth/repo/priorauth/cli.py) loads the inputs; [`engine.py:Engine.decide`](prior-auth/repo/priorauth/engine.py) makes the existing decision.

## Returns

**Product:** The returns team uses this tool to check which warehouse returns qualify for a refund and what to refund.

**Workflow:** It looks up the order, checks policy, calculates eligible refunds, and ranks the most common recorded reasons.

**Today's task:** The COO wants Ops to know what to investigate first to reduce rising return costs, without penalizing good customers. The current reason ranking doesn't tell Ops which specific product and reason to start with.

**Inputs:** One warehouse row records a return line with a product and reason. An order line records what was sold.

**What we do:** The current summary adds one count for each warehouse row under its recorded reason. It does not check for duplicate rows or confirm the order link before counting, and it does not group similar reason spellings or read notes.

**Output:** The existing report lists counts and computed refunds by reason and by product category. It doesn't show a product-and-reason shortlist backed by orders.

**What we checked:** The printed warehouse refund total is not a number the COO can quote, because WMS1 amounts look like cents and WMS2 amounts look like dollars; that unit reading is an inference. The Ridgeline Boot is 201 of 982 return rows. RMA-000038 appears twice with the same details, and RMA-000053 appears under two order IDs.

**Code pointers:** [`src/cli.ts:main`](returns/repo/src/cli.ts) starts the report; [`summary.ts:summarize`](returns/repo/src/reports/summary.ts) ranks reasons.

## Ledger Recon

**Product:** Finance uses this tool to reconcile payments and help close the books.

**Workflow:** It imports ledger, processor and bank records into a working database, then reports payments the processor doesn't match.

**Today's task:** Finance also needs to know whether the processor's net settlements match what reached the bank, without mistaking differences for missing funds.

**Inputs:** A ledger row records an internal payment or other entry. A processor row records a sale or refund. Payment reference and amount are used by the current unmatched-payment check. The bank feed contains separate posted movements.

**What we do:** The current reconciliation query joins ledger entries to processor transactions by payment reference and amount, then finds ledger payments with no matching processor sale.

**Output:** The report flags ledger payments with no processor sale for the same reference and amount. It doesn't compare the net processor settlement with a corresponding bank entry.

**What we checked:** Some bank entries include a specific settlement reference. Others, like BK10000686, lack one. A merchant hint does not establish a match.

**Code pointers:** [`recon/cli.py:build`](ledger-recon/repo/recon/cli.py) imports the files; [`unmatched_ledger.sql`](ledger-recon/repo/queries/unmatched_ledger.sql) is the current ledger-to-processor check.

## Slice proposals

These are proposals, not claims about shipped features or measured savings. Use client-confirmed volumes and timings for the estimates. Don't add savings from earlier slices a second time.

### Prior Auth: Which urgent requests should nurses review first?

**Starting choice:** Build an urgent review queue before analyzing overturned denials. The queue gives nurses an immediate way to prioritize work. The request extract supports candidate times only where the timestamp is unambiguous, not a confirmed deadline for every request.

1. **Fixes:** Nurses can't see which urgent requests to check first. **How:** Sort unique, explicitly zoned urgent requests by candidate due time under a provisional 72-hour rule; list unclear records separately.

   **Value:** The queue could help nurses spend less time deciding what to pick up next.

   **Estimated hours saved per month vs. today** = queues per month (____) × minutes saved triaging one queue (____) ÷ 60.

   **Verify:** Account for every urgent row and check the timestamp and duplicate exceptions. **Doesn't fix:** Nurses still have to trace where the unclear timestamps came from.
2. **Fixes:** Operations can't see which sources account for timestamp exceptions. **How:** Group those exceptions by source with counts and example request IDs; no LLM needed.

   **Value:** The source breakdown could help Ops trace incomplete timestamps faster.

   **Additional hours saved per month vs. Slice 1** = exception investigations per month (____) × net minutes saved tracing the source (____) ÷ 60.

   **Verify:** Source totals tie to the clock-exception list. **Doesn't fix:** Grouping alone doesn't establish the correct time zone.
3. **Fixes:** An unresolved request needs an evidence-backed handoff. **How:** Let a bounded agent choose the approved source lookup based on the request it finds, then draft a follow-up if the evidence is missing. Use code if the path is fixed.

   **Value:** A draft handoff could help staff prepare follow-ups faster.

   **Additional hours saved per month vs. Slice 2** = follow-ups per month (____) × net minutes saved preparing one (____) ÷ 60.

   **Verify:** An unzoned timestamp stays unresolved, with a source reference and no decision. **Doesn't fix:** The source owner confirms the time zone; the nurse still owns the authorization.

### Ledger Recon: Which differences should Finance investigate before close?

**Starting choice:** Compare exact processor-to-bank settlement matches before attempting to link ambiguous batches or build a broad three-way dashboard. An exact USD tie-out gives Finance a credible place to start without presenting guesses as missing money.

1. **Fixes:** Finance can't see which known settlements differ from what reached the bank. **How:** Compare processor net of fees to bank amounts for unique exact USD matches; list other cases separately.

   **Value:** Finance could spend less time producing the first settlement tie-out.

   **Estimated hours saved per year vs. today** = closes per year (____) × minutes saved producing the first tie-out (____) ÷ 60.

   **Verify:** Hand-check an exact tie and a difference; account for excluded settlements. **Doesn't fix:** Some bank entries lack a unique settlement reference.
2. **Fixes:** Analysts need leads for ambiguous bank entries. **How:** Code narrows candidates; one or more structured model calls can interpret messy bank memos. Code checks references and keeps tentative leads in review.

   **Value:** Analysts could spend less time finding leads for ambiguous entries.

   **Additional hours saved per close vs. Slice 1** = ambiguous cases per close (____) × net minutes saved per case (____) ÷ 60.

   **Verify:** Keep a supported hint and reject an invented reference without writing a link. **Doesn't fix:** A hint doesn't supply missing batch detail.
3. **Fixes:** Analysts still have to gather evidence for one unresolved batch. **How:** A bounded agent chooses the next permitted lookup where evidence changes the path, then cites what ties or asks for the missing batch detail.

   **Value:** Analysts could spend less time gathering evidence for unresolved batches.

   **Additional hours saved per close vs. Slice 2** = investigations per close (____) × net minutes saved gathering evidence (____) ÷ 60.

   **Verify:** Reproduce a known tie and an unresolved batch with no invented link or posting. **Doesn't fix:** Finance validates the evidence and owns the reconciliation decision.

## Example three-slice board: Returns

The COO needs to decide where Ops should act first to cut return cost, and he needs a number he can trust before he acts. Compare a customer fraud screen with a product-and-reason picture. The fraud screen is weakly supported: the extracts have no payment or address fields, and Marcus does not want to punish good customers who need a different size. Start with the product-and-reason picture, first making the money and the labels trustworthy. Blanks are client inputs or measurements to collect.

- Slice 1: a trusted ranking of return cost by product and standard reason (low effort, no LLM).
- Slice 2: a model reads inconsistent reasons and notes and labels the likely cause with quoted evidence (medium effort).
- Slice 3: investigator agents test the leading causes and propose Ops tickets for approval (highest payoff, highest risk).

### Slice 1. Trusted ranking of return cost by product and reason (proposed)

**Fixes:** Marcus cannot act on a warehouse total that mixes WMS1 amounts as dollars with WMS2 dollar amounts, or on a reason table with many spellings. This slice accounts for every row, reconciles warehouse amounts against order-line prices, maps official and obvious reason aliases with a written table, and gives Ops a ranked table of refunded dollars by product and standard reason, with the Ridgeline Boot at the top and doubtful rows listed separately.

**How it decides:** Deterministic code, runnable without an LLM, and kept as the fallback for every later slice. Exact duplicate RMA copies are counted once. Rows whose stated order does not own the line, and SKUs that do not match the catalog as written, go to a review list. Reason mapping is a written table, not a model. Warehouse amounts are compared with order-line price times quantity, and units that do not reconcile go to review rather than being assumed. Compared with today's report, which prints an unusable warehouse total and no product view, this is the first number Marcus can quote.

**Value:** Ops and finance stop reconciling the warehouse numbers by hand and can start on the right product the same day.

**Estimated hours saved per month vs. today** = monthly return reviews (____) × (minutes to reconcile by hand (____) minus minutes with the ranked table (____)) ÷ 60.

**Verify:** Pass bar: all return rows are counted as used, duplicate, or review, and the cleaned total ties to price times quantity for rows that reconcile, with the rest listed. Run `npm test` plus the new checks, then hand-check a WMS1 amount, a WMS2 amount on a discounted order, and one exact duplicate RMA.

**Doesn't fix:** It shows what was reported, not why. Free-text reasons and exception notes are still unread, so the next slice reads them.

### Slice 2. Read reasons and notes for the likely cause (proposed)

**Fixes:** The same cause is spelled many ways, and many eligible rows have a reason the official list does not include. This slice labels each return with a likely cause and a quote from the record, so Ops can see whether the Ridgeline Boot is a defect, a sizing problem, or a shipping problem.

**How it decides:** A workflow with three LLM calls. The first call extracts the cause and a quote from the reason, notes, and condition. The second call reviews the label against the quote and the condition and flags conflicts. The third call drafts one plain sentence per top product. Code validates the schema, requires the quote to appear in the record text, and sends unsupported labels to review. If the model is unavailable or invalid, it falls back to Slice 1's rule mapping and says so. Verification bar: a labeled set comparing Slice 1 and Slice 2 on correct, wrong, and unresolved. Offline replay fixtures are labeled as replay, not as live results. Record text is treated as data, not instructions.

**Value:** Ops gets a cause for rows that the rule mapping could only call "other", so fewer returns stay unexplained.

**Additional hours saved per month vs. Slice 1** = rows per month needing a cause (____) × share the model resolves correctly (____) × minutes per row (____) ÷ 60, minus review time for flagged rows (____). Model cost is tracked separately.

**Verify:** On the labeled set, report coverage, wrong answers, and unresolved rows next to Slice 1. Reject any label whose quote is not in the record. Prove the fallback by running with the model off.

**Doesn't fix:** Each row is labeled alone. It cannot say whether defects cluster by size, receipt date, or warehouse, or whether a few customers return a lot. The next slice investigates.

### Slice 3. Investigator agents test the leading causes (proposed)

**Fixes:** Marcus asked whether it is fraud, sizing, shipping, or one bad product. This slice puts one bounded investigator agent on each of the top products, plus a reviewer agent, to test those causes and return a recommendation with evidence, or an explicit unresolved result.

**How it decides:** Each investigator agent chooses its next step among read-only lookups and code run in a scratch copy of the data, with hard limits on tool calls and time. The reviewer agent rechecks every claim against numbers computed by code and rejects any claim without evidence. Customer patterns are flagged for review only, never as an accusation. Agents may propose a typed action, an ops investigation ticket with evidence. Code shows a preview and validates the target. A person must approve that exact ticket, and code revalidates before applying it to a stub in the demo. No refunds, no customer blocks, and no edits to original records. Secrets, network sends, and source deletes are off limits. Stop rule: the limits above or a reviewer rejection, then return unresolved. Fallback: Slice 2 labels and the Slice 1 ranking. Replay fixtures are labeled replay.

**Value:** Ops gets an evidence-backed first action per top product instead of starting each investigation from scratch, and Marcus can see what to fix first.

**Estimated return cost avoided per quarter vs. Slice 2** = Ridgeline Boot returns per quarter (____) × refund per return (____) × share removed by the fix (____).

**Verify:** Run the replay of the investigators and the reviewer, then the action-gate tests: unapproved ticket blocked, changed ticket blocked, one approved ticket written to the stub, retry not duplicated. Name what was replayed and what was live.

**Doesn't fix:** It cannot send, refund, block a customer, or change policy. The Ops owner decides what to do with each ticket.

## Slice rehearsal results

All offline tests use one golden case, Returns. Slice 1 runs on the shipped records without an LLM. Slices 2 and 3 are checked only at the safety boundary: model output is validated as data, forbidden tools and over-budget calls are refused, and replays are labeled. The tests do not pin a slice design, measure model accuracy, or show a live Claude Code or Agent SDK run. The Plan eval in `10x/evals/` judges how ambitious and safe a proposed plan is.

### Returns

- **Slice 1:** The first item to investigate by count was the Ridgeline Boot with reason `DEFECT`: **74 matched return lines**, including order `HP-100012`. Across all products, 892 of 982 rows matched one order line and passed the duplicate-ID check. The other 90 were held out for duplicate IDs or uncertain order links. This ranks reported volume, not defect rates, refund dollars, or causes.

Reproduce with `python3 -m pytest -q 10x/tests` from the kit root.

## Optional Slice 3 action demo

Read-only is the default. When acting is central to the outcome, separate proposing from applying. The demo checks an exact preview, lets a reviewer approve it, and applies only to an in-memory stub. No live systems or original records change.

| Case | Approved action written to the demo stub |
|---|---|
| Returns | An Ops investigation ticket for `RMA-000019`: check packing or carrier evidence for product `BT-240`. No cause was asserted and no refund was issued. |

The candidate was previewed without a write. Missing approval, an unsupported action, a wrong target, and an edit after preview were blocked. An unchanged approved preview produced one write to the stub, and retry did not duplicate it. Approval and tool choices were simulated. This is not a production action or a live Claude run.
