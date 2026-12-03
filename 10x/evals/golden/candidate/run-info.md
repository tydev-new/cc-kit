# Candidate run info

Status: candidate, not approved.

Label: stand-in run, not Claude Code

Date: 2026-12-03, 11:25 AM PST (America/Los_Angeles)

Kit: recorded with the /10x-build Explore rules and schema as updated on branch explore-data-validity, parent commit c68a3e344b91962909d1d07b41e01b273fcd2bbe.

Case: cases/returns (Harbor & Pine Outfitters, synthetic records). The brief is the quote in cases/returns/CUSTOMER.md, recorded with /10x-req as the Task.

How it was produced: Claude Code is installed on the machine but not logged in, so this is not a `claude -p` run. The records in cases/returns/repo/records were profiled with a script on Time, State, Consistency, Identity, and Completeness, using the case loaders for eligibility and the 30-day window. What we found reports those checked counts. The walkthrough and board follow the updated installed /10x-req and /10x-build instructions, as Claude Code would, and stop after Plan. No Build, no snapshot, and no edits to product code or to records/.

This folder is a candidate baseline. It becomes the approved baseline only after review, by running `sh 10x/evals/approve-baseline.sh`.
