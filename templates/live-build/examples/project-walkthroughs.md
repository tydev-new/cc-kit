# Project in 30 seconds: practice examples

These are offline rehearsals based on the shipped code and synthetic records, not outputs from a live Claude Code run.

## Prior Auth

**Product:** A health plan's review desk uses this tool to check whether requests for medical services meet its authorization rules.

**Workflow:** The tool reads incoming requests, checks member, provider and policy rules, and reports which requests it approves, denies, or holds for review.

**Today's task:** The team needs to spot urgent requests that may be running late, without changing how requests are decided.

**Inputs:** One row is a submitted request, with an ID, urgency, and submission timestamp.

**What we do:** For urgent requests with unique IDs and explicit time zones, apply the provisional 72-hour clock. Route unclear timestamps or duplicate IDs to review.

**Output:** A read-only review list showing the request ID and either a candidate due time or a reason to check it manually. No approval or denial.

**Code pointers:** [`cli.py:build_engine`](../../../cases/prior-auth/repo/priorauth/cli.py) loads the inputs; [`engine.py:Engine.decide`](../../../cases/prior-auth/repo/priorauth/engine.py) makes the existing decision.

## Returns

**Product:** The returns team uses this tool to check which warehouse returns qualify for a refund and what to refund.

**Workflow:** It looks up the order, checks policy, calculates eligible refunds, and ranks the most common recorded reasons.

**Today's task:** Ops wants to know which reasons it can trust enough to investigate. The existing report counts warehouse rows as received, even when a link is uncertain.

**Inputs:** One warehouse row records a return line with a product and reason. An order line records what was sold.

**What we do:** Match on order, line, and product. Count only nonduplicate return lines that match one order line.

**Output:** One row per reason with a count of matched lines, plus a separate list of duplicates and uncertain matches. No refund totals.

**Code pointers:** [`src/cli.ts:main`](../../../cases/returns/repo/src/cli.ts) starts the report; [`summary.ts:summarize`](../../../cases/returns/repo/src/reports/summary.ts) ranks reasons.

## Ledger Recon

**Product:** Finance uses this tool to reconcile payments and help close the books.

**Workflow:** It imports ledger, processor and bank records into a working database, then reports payments the processor doesn't match.

**Today's task:** Finance also needs to know whether the processor's net settlements match what reached the bank, without mistaking differences for missing funds.

**Inputs:** One processor row is a sale or refund; one bank row is a posted movement. Several processor rows can belong to one settlement.

**What we do:** Add up processor activity net of fees and match it to a single bank entry by exact settlement reference.

**Output:** One row per comparable USD settlement with the processor net, bank amount, and difference. For example, STL-20260101-M006: $785.05 vs. $785.05, difference $0.00. List uncertain matches separately.

**Code pointers:** [`recon/cli.py:build`](../../../cases/ledger-recon/repo/recon/cli.py) imports the files; [`unmatched_ledger.sql`](../../../cases/ledger-recon/repo/queries/unmatched_ledger.sql) is the current ledger-to-processor check.
