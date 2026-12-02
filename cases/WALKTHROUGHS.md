# Project in 30 seconds: practice examples

These are offline rehearsals based on the shipped code and synthetic records, not outputs from a live Claude Code run.

## Prior Auth

**Product:** A health plan's review desk uses this tool to check whether requests for medical services meet its authorization rules.

**Workflow:** The tool reads incoming requests, checks member, provider and policy rules, and reports which requests it approves, denies, or holds for review.

**Today's task:** The team needs to spot urgent requests that may be running late, without changing how requests are decided.

**Inputs:** One row is a submitted request, with an ID, urgency, and submission timestamp.

**What we do:** For urgent requests with unique IDs and explicit time zones, apply the provisional 72-hour clock. Route unclear timestamps or duplicate IDs to review.

**Output:** A read-only review list showing the request ID and either a candidate due time or a reason to check it manually. No approval or denial.

**Code pointers:** [`cli.py:build_engine`](prior-auth/repo/priorauth/cli.py) loads the inputs; [`engine.py:Engine.decide`](prior-auth/repo/priorauth/engine.py) makes the existing decision.

## Returns

**Product:** The returns team uses this tool to check which warehouse returns qualify for a refund and what to refund.

**Workflow:** It looks up the order, checks policy, calculates eligible refunds, and ranks the most common recorded reasons.

**Today's task:** Ops wants to know which reasons it can trust enough to investigate. The existing report counts warehouse rows as received, even when a link is uncertain.

**Inputs:** One warehouse row records a return line with a product and reason. An order line records what was sold.

**What we do:** Match on order, line, and product. Count only nonduplicate return lines that match one order line.

**Output:** One row per reason with a count of matched lines, plus a separate list of duplicates and uncertain matches. No refund totals.

**Code pointers:** [`src/cli.ts:main`](returns/repo/src/cli.ts) starts the report; [`summary.ts:summarize`](returns/repo/src/reports/summary.ts) ranks reasons.

## Ledger Recon

**Product:** Finance uses this tool to reconcile payments and help close the books.

**Workflow:** It imports ledger, processor and bank records into a working database, then reports payments the processor doesn't match.

**Today's task:** Finance also needs to know whether the processor's net settlements match what reached the bank, without mistaking differences for missing funds.

**Inputs:** One processor row is a sale or refund; one bank row is a posted movement. Several processor rows can belong to one settlement.

**What we do:** Add up processor activity net of fees and match it to a single bank entry by exact settlement reference.

**Output:** One row per comparable USD settlement with the processor net, bank amount, and difference. For example, STL-20260101-M006: $785.05 vs. $785.05, difference $0.00. List uncertain matches separately.

**Code pointers:** [`recon/cli.py:build`](ledger-recon/repo/recon/cli.py) imports the files; [`unmatched_ledger.sql`](ledger-recon/repo/queries/unmatched_ledger.sql) is the current ledger-to-processor check.

## Slice rehearsal results

These are scoped offline rehearsals. Slice 1 runs across the eligible sample records. Slice 2 and 3 check selected real rows with scripted model replies or tool selections when used. They do not measure model accuracy or show a live Claude Code or Agent SDK run.

| Case | Slice 1: baseline | Slice 2: fixed workflow | Slice 3: read-only investigation |
|---|---|---|---|
| Prior Auth | 417 candidate due times; 310 clock reviews and 16 duplicate-ID rows, out of 743 urgent rows. | **No model needed.** Of the 310 clock reviews, 232 came from source B and 78 from source C. | Checked request `PA-2026-006179` and its source. Source B's timestamps lacked an explicit zone; confirm it upstream rather than assigning a deadline. |
| Returns | 892 return lines counted by reason; 90 excluded for duplicate IDs or uncertain linkage. | Four simulated calls across three rows: accepted `wrong_size` as sizing; sent two rows to review. A second pass proposed shipping damage, but the source only said `arrived broken`, so the inference was rejected. | Looked up `RMA-000019` and product `BT-240`. Broken on arrival is supported; a carrier or packing cause is not. Ask for evidence; no refund action. |
| Ledger Recon | Compared 1,524 exact USD settlement matches. Flagged 161 differences for review, not as missing funds. | Two simulated replies. Flagged a possible merchant batch for `BK10000686`, rejected a made-up settlement reference for `BK10006790`, and created no links. | A specific reference tied at `$785.05` on both sides; a separate multi-settlement bank entry had no exact link, so the handoff asked for batch detail. No money moved. |

Reproduce with `python3 -m unittest discover -s 10x/tests -v` from the kit root.

## Example three-slice board: Returns

This is a proposal, not a claim of measured savings. Blanks are client inputs or measurements to collect.

### Slice 1. Trust the return counts (proposed)

**Fixes:** Ops can't trust totals that include duplicates and uncertain matches. Give them a reason count they can trace back to reliably matched return lines.

**How it decides:** Code matches order, line, and product and lists exceptions separately.

**Value:** The report could shorten the time it takes to prepare a trustworthy count. Monthly hours saved = reports per month (____) × minutes saved per report versus today's process (____) ÷ 60.

**Verify:** Each eligible return contributes one count; duplicates and unmatched rows are excluded and accounted for.

**Doesn't fix:** Similar reasons may still have different labels. Slice 2 groups them without hiding uncertainty.

### Slice 2. Group inconsistent reasons (proposed)

**Fixes:** Different wording for the same return reason makes it hard for Ops to see which category deserves attention.

**How it decides:** Code maps obvious aliases and calls the LLM for ambiguous records. Use one or several structured calls in a code-directed sequence. Check the cited evidence and keep unsupported labels in review.

**Value:** Better reason labels could cut manual classification time. Additional monthly hours saved versus Slice 1 = ambiguous return lines per month (____) × minutes saved per line, including any remaining review (____) ÷ 60. Track model cost separately.

**Verify:** On a labeled set, compare correctly resolved, wrong, and unresolved labels with Slice 1; reject a label that lacks source evidence.

**Doesn't fix:** A reason label says what was reported, not what caused it. Slice 3 can investigate one recurring pattern.

### Slice 3. Investigate one recurring pattern (proposed)

**Fixes:** Ops has a flagged pattern but still has to gather evidence before deciding what to do.

**How it decides:** A bounded agent chooses among return notes, product details, and available shipping records. It returns cited findings or an unresolved handoff and stops at the lookup or time limit.

**Value:** An evidence packet could shorten investigations. Additional monthly hours saved versus Slice 2 = patterns investigated per month (____) × minutes saved per investigation, including human review (____) ÷ 60. Track agent cost separately.

**Verify:** For one known pattern and one missing-evidence case, verify citations and stopping behavior. The agent must not change refunds or policy.

**Doesn't fix:** The agent cannot prove a cause without evidence or make an operational change. An Ops owner decides what to investigate or change.

## Optional Slice 3 action demo

Read-only is the default. When acting is central to the outcome, separate proposing from applying. The demo checks an exact preview, lets a reviewer approve it, and applies only to an in-memory stub. No live systems or original records change.

| Case | Approved action written to the demo stub |
|---|---|
| Prior Auth | A review task for `PA-2026-006179`: verify the upstream time zone for source B. No authorization or deadline was issued. |
| Returns | An Ops investigation ticket for `RMA-000019`: check packing or carrier evidence for product `BT-240`. No cause was asserted and no refund was issued. |
| Ledger Recon | A follow-up for `BK10000686`: request processor batch details for merchant `M003`. No settlement was linked and nothing was posted. |

For each case, the candidate was previewed without a write. Missing approval, an unsupported action, a wrong target, and an edit after preview were blocked. An unchanged approved preview produced one write to the stub, and retry did not duplicate it. Approval and tool choices were simulated. This is not a production action or a live Claude run.
