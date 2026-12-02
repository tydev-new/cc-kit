# Project in 30 seconds: practice examples

These are offline rehearsals based on the shipped code and synthetic records, not outputs from a live Claude Code run.

## Prior Auth

**Product:** A health plan's review desk uses this tool to check whether requests for medical services meet its authorization rules.

**Workflow:** The tool reads incoming requests, checks member, provider and policy rules, and reports which requests it approves, denies, or holds for review.

**Today's task:** The team needs to spot urgent requests that may be running late. Add a read-only list of candidate due times and requests that need a clock check; leave authorization decisions unchanged.

**Data:** Requests carry urgency and submission time. Missing time zones or duplicate request IDs make due times uncertain, so those records go to review.

**Code pointers:** [`cli.py:build_engine`](../../../cases/prior-auth/repo/priorauth/cli.py) loads the inputs; [`engine.py:Engine.decide`](../../../cases/prior-auth/repo/priorauth/engine.py) makes the existing decision.

## Returns

**Product:** The returns team uses this tool to check which warehouse returns qualify for a refund and what to refund.

**Workflow:** It looks up the order, checks policy, calculates eligible refunds, and ranks the most common recorded reasons.

**Today's task:** Ops wants to know which reasons it can trust enough to investigate. The existing report counts rows as received; Slice 1 counts only reliably matched returns and lists the exceptions without touching refunds.

**Data:** Warehouse records tell us what came back and why. Order records tell us what was bought. Match by order, line and SKU; set duplicate or uncertain matches aside.

**Code pointers:** [`src/cli.ts:main`](../../../cases/returns/repo/src/cli.ts) starts the report; [`summary.ts:summarize`](../../../cases/returns/repo/src/reports/summary.ts) ranks reasons.

## Ledger Recon

**Product:** Finance uses this tool to reconcile payments and help close the books.

**Workflow:** It imports ledger, processor and bank records into a working database, then reports payments the processor doesn't match.

**Today's task:** Finance also needs to know whether the processor's net settlements match what reached the bank. Start by reporting differences on clear USD matches, without calling them missing funds.

**Data:** Processor transactions group under a settlement ID. Bank descriptions sometimes contain that ID. Compare only when the reference is exact, the bank link is unique, and the amounts are clear.

**Code pointers:** [`recon/cli.py:build`](../../../cases/ledger-recon/repo/recon/cli.py) imports the files; [`unmatched_ledger.sql`](../../../cases/ledger-recon/repo/queries/unmatched_ledger.sql) is the current ledger-to-processor check.
