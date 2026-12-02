# Project in 30 seconds: practice examples

These are offline rehearsals based on the shipped code and synthetic records, not outputs from a live Claude Code run.

## Prior Auth

**Product:** A health plan's review desk uses this tool to check whether requests for medical services meet its authorization rules.

**Workflow:** The tool reads incoming requests, checks member, provider and policy rules, and reports which requests it approves, denies, or holds for review.

**Today's task:** Nurse reviewers need to know which urgent requests to pick up next. The current report doesn't prioritize their queue.

**Inputs:** One row is a submitted request, with an ID, urgency, and submission timestamp.

**What we do:** The engine applies policy checks to each request and combines the outcomes, with denial taking precedence over a hold or approval. This isn't a turnaround-time calculation.

**Output:** The CLI summarizes existing authorization outcomes or prints the decision and reasons for one request. It doesn't show which urgent requests are closest to overdue.

**Code pointers:** [`cli.py:build_engine`](prior-auth/repo/priorauth/cli.py) loads the inputs; [`engine.py:Engine.decide`](prior-auth/repo/priorauth/engine.py) makes the existing decision.

**Checked finding.** The extract includes urgent rows without explicit time zones, including PA-2026-006179. The extract alone does not establish the correct time zone.

## Returns

**Product:** The returns team uses this tool to check which warehouse returns qualify for a refund and what to refund.

**Workflow:** It looks up the order, checks policy, calculates eligible refunds, and ranks the most common recorded reasons.

**Today's task:** The COO wants Ops to know what to investigate first to reduce rising return costs, without penalizing good customers. The current reason ranking doesn't tell Ops which specific product and reason to start with.

**Inputs:** One warehouse row records a return line with a product and reason. An order line records what was sold.

**What we do:** The current summary adds one count for each warehouse row under its recorded reason, even if the row is duplicated or the order link is unclear. It doesn't check those links before counting.

**Output:** The existing report lists counts and computed refunds by reason and by product category. It doesn't show a product-and-reason shortlist backed by orders.

**Code pointers:** [`src/cli.ts:main`](returns/repo/src/cli.ts) starts the report; [`summary.ts:summarize`](returns/repo/src/reports/summary.ts) ranks reasons.

**Checked finding.** RMA-000038 appears twice with the same details; RMA-000053 appears under two order IDs. The existing reason report counts those rows as received.

## Ledger Recon

**Product:** Finance uses this tool to reconcile payments and help close the books.

**Workflow:** It imports ledger, processor and bank records into a working database, then reports payments the processor doesn't match.

**Today's task:** Finance also needs to know whether the processor's net settlements match what reached the bank, without mistaking differences for missing funds.

**Inputs:** A ledger row records an internal payment or other entry. A processor row records a sale or refund. Payment reference and amount are used by the current unmatched-payment check. The bank feed contains separate posted movements.

**What we do:** The current reconciliation query joins ledger entries to processor transactions by payment reference and amount, then finds ledger payments with no matching processor sale.

**Output:** The report flags ledger payments with no processor sale for the same reference and amount. It doesn't compare the net processor settlement with a corresponding bank entry.

**Code pointers:** [`recon/cli.py:build`](ledger-recon/repo/recon/cli.py) imports the files; [`unmatched_ledger.sql`](ledger-recon/repo/queries/unmatched_ledger.sql) is the current ledger-to-processor check.

**Checked finding.** Some bank entries include a specific settlement reference. Others, like BK10000686, lack one. A merchant hint does not establish a match.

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

The COO needs to know where Ops should investigate rising return costs. Compare a product-and-reason shortlist with a refund-dollar ranking. Start with the shortlist: we can trace counts back to orders, but have not tied the dollar totals out with Finance. Blanks are client inputs or measurements to collect.

### Slice 1. Give Ops a place to start investigating (proposed)

**Fixes:** Ops doesn't know which product and reported reason deserve a closer look. Show a short ranked list with example orders. One duplicated defect row illustrates why the existing reason report isn't enough; removing that risk is part of making the shortlist credible.

**How it decides:** Code matches order, line, and product, then ranks product-and-reason combinations by matched return-line count. List exceptions separately. No refund-dollar or frequency-per-unit-sold claims.

**Value:** Ops could spend less time deciding which product to investigate first.

**Estimated hours saved per month vs. today** = reports per month (____) × minutes saved per report (____) ÷ 60.

**Verify:** Each eligible return line contributes once; the shortlist includes traceable order IDs, and duplicate or unmatched rows are accounted for separately.

**Doesn't fix:** Similar reasons may still have different labels. Slice 2 groups them without hiding uncertainty.

### Slice 2. Group inconsistent reasons (proposed)

**Fixes:** Different wording for the same return reason makes it hard for Ops to see which category deserves attention.

**How it decides:** Code maps obvious aliases and calls the LLM for ambiguous records. Use one or several structured calls in a code-directed sequence. Check the cited evidence and keep unsupported labels in review.

**Value:** Ops could spend less time sorting unclear return reasons by hand.

**Additional hours saved per month vs. Slice 1** = ambiguous return lines per month (____) × net minutes saved per line after review (____) ÷ 60. Track model cost separately.

**Verify:** On a labeled set, compare correctly resolved, wrong, and unresolved labels with Slice 1; reject a label that lacks source evidence.

**Doesn't fix:** A reason label says what was reported, not what caused it. Slice 3 can investigate one recurring pattern.

### Slice 3. Investigate one recurring pattern (proposed)

**Fixes:** Ops has a flagged pattern but still has to gather evidence before deciding what to do.

**How it decides:** A bounded agent chooses among return notes, product details, and available shipping records. It returns cited findings or an unresolved handoff and stops at the lookup or time limit.

**Value:** Ops could spend less time gathering evidence and preparing each follow-up.

**Additional hours saved per month vs. Slice 2** = investigations per month (____) × net minutes saved per investigation after human review (____) ÷ 60. Track agent cost separately.

**Verify:** For one known pattern and one missing-evidence case, verify citations and stopping behavior. The agent must not change refunds or policy.

**Doesn't fix:** The agent cannot prove a cause without evidence or make an operational change. An Ops owner decides what to investigate or change.

## Slice rehearsal results

These are scoped offline rehearsals. Slice 1 runs across the eligible sample records. Slice 2 and 3 check selected real rows with scripted model replies or tool selections when used. They do not measure model accuracy or show a live Claude Code or Agent SDK run.

### Prior Auth

- **Slice 1:** Of 743 urgent rows, 417 got candidate due times. 310 lacked explicit zones and 16 had duplicate IDs, so those went to review.
- **Slice 2:** Code alone traced all 310 clock exceptions to their sources: 232 to source B and 78 to source C.
- **Slice 3:** A replayed lookup confirmed that source B didn't specify a zone for the sample request. It produced a follow-up for the source owner, not a deadline or decision.

### Returns

- **Slice 1:** The first item to investigate by count was the Ridgeline Boot with reason `DEFECT`: **74 matched return lines**, including order `HP-100012`. Across all products, 892 of 982 rows matched one order line and passed the duplicate-ID check. The other 90 were held out for duplicate IDs or uncertain order links. This ranks reported volume, not defect rates, refund dollars, or causes.
- **Slice 2:** Simulated model replies supported “wrong size” on one of three examples. Two stayed in review. “Arrived broken” did not prove shipping damage.
- **Slice 3:** Replayed return and product lookups supported “broken on arrival,” but not which part of the process caused it. The handoff asked Ops to check packing and carrier evidence. No refund action.

### Ledger Recon

- **Slice 1:** Compared 1,524 exact USD settlement matches and flagged 161 differences for review. These were differences, not evidence of lost money.
- **Slice 2:** A simulated reply supported a possible merchant batch, and another reply invented a settlement reference that the check rejected. No links were created.
- **Slice 3:** A replayed lookup tied one settlement at $785.05 on each side. A separate bank entry needed processor batch details. No money moved.

Reproduce with `python3 -m unittest discover -s 10x/tests -v` from the kit root.

## Optional Slice 3 action demo

Read-only is the default. When acting is central to the outcome, separate proposing from applying. The demo checks an exact preview, lets a reviewer approve it, and applies only to an in-memory stub. No live systems or original records change.

| Case | Approved action written to the demo stub |
|---|---|
| Prior Auth | A review task for `PA-2026-006179`: verify the upstream time zone for source B. No authorization or deadline was issued. |
| Returns | An Ops investigation ticket for `RMA-000019`: check packing or carrier evidence for product `BT-240`. No cause was asserted and no refund was issued. |
| Ledger Recon | A follow-up for `BK10000686`: request processor batch details for merchant `M003`. No settlement was linked and nothing was posted. |

For each case, the candidate was previewed without a write. Missing approval, an unsupported action, a wrong target, and an edit after preview were blocked. An unchanged approved preview produced one write to the stub, and retry did not duplicate it. Approval and tool choices were simulated. This is not a production action or a live Claude run.
