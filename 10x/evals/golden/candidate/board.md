_stand-in run, not Claude Code_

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
