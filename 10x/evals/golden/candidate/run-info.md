# Candidate run info

Status: candidate, not approved.

Label: stand-in run, not Claude Code

Date: 2026-12-02, 8:45 PM PST (America/Los_Angeles)

Kit commit: 08a39d8404f471dbd8b20162a4e83ca701b838ef (branch trim-claude-md). The run used the commands and schema from this commit, installed into a temporary copy of the case.

Case: cases/returns (Harbor & Pine Outfitters, synthetic records). The brief is the quote in cases/returns/CUSTOMER.md, recorded with /10x-req as the Task.

How it was produced: The kit was installed with setup.sh into a temporary copy of cases/returns/repo. An assistant followed the installed /10x-req and /10x-build instructions, as Claude Code would, and stopped after Plan. No Build, no snapshot, and no edits to product code or to records/. Claude Code is installed on the machine but not logged in, so this is not a `claude -p` run.

This folder is a candidate baseline. It becomes the approved baseline only after review, by running `sh 10x/evals/approve-baseline.sh`.
