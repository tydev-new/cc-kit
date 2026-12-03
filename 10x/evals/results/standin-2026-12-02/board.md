## Slice board

**Goal and decision:** Marcus needs to decide where Ops should act first to cut return cost, and he needs a number he can trust before he acts. I compared two starting points. A customer fraud screen is the more dramatic story, but the data has 46 merged customers, no payment or address fields, and a risk of punishing good customers who need a different size. A product-and-reason picture is traceable to orders and already points at one boot (BT-240 is 20% of all return rows). I start with the second, then read the free text, then investigate.

- Slice 1: a trusted, cleaned ranking of where return money goes (low effort, no LLM).
- Slice 2: a model reads the reasons and notes and labels the likely cause with quoted evidence (medium effort).
- Slice 3: investigator agents test the leading causes and propose Ops tickets for approval (highest payoff, highest risk).

### Slice 1. Trusted ranking of where return money goes (proposed)

**Fixes:** Marcus cannot act on a report whose refund total is $11.5 million because it adds cents to dollars, and whose reason table has about 16 spellings. This slice cleans the rows and gives Ops one ranked table of refunded dollars by product and standard reason, with BT-240 at the top and the doubtful rows listed separately.

**How it decides:** Plain code, runnable without an LLM, and it stays as the fallback for every later slice. It removes exact duplicate RMAs, flags rows whose order does not own the line, maps reason spellings to five standard reasons with a written table, and decides each row's refund unit by comparing it with product price times quantity instead of assuming cents. Anything that does not reconcile goes to a review list with its reason. Compared with today's report, which prints a wrong total and no product view, this is the first number Marcus can quote.

**Value:** Ops and finance stop reconciling the warehouse numbers by hand and can start on the right product the same day.

**Estimated hours saved per month vs. today** = monthly return reviews (____) × (minutes to reconcile by hand (____) minus minutes with the ranked table (____)) ÷ 60.

**Verify:** Pass bar: all 982 rows are counted as used, duplicate, or review, and the cleaned total ties to price times quantity within a stated tolerance. Run `npm test` plus the new ledger tests, then hand-check RMA-000003 (cents), RMA-000001 (dollars), and the duplicate RMA-000038.

**Doesn't fix:** It shows what was reported, not why. The 19 SEE NOTES rows and free-text notes are still unread, so the next slice reads them.

### Slice 2. Read reasons and notes for the likely cause (proposed)

**Fixes:** "Defect" can mean a bad zipper, a bad sole, or a bad fit, and the notes and the SEE NOTES rows hold the real story. This slice labels each return with a likely cause (size or fit, product defect, shipping damage, not as described, changed mind, or other) and a quoted phrase, so Ops can see whether BT-240 is a defect, a sizing, or a shipping problem.

**How it decides:** A code-directed workflow with three LLM calls per row set. First call extracts the cause and a quote from the reason, notes, and condition. A second call reviews the label against the quote and the item condition and flags conflicts, such as condition new with a defect claim. A third call drafts one plain sentence per top product. Code validates the schema, requires the quote to appear in the record text, and sends unsupported labels to review. If the model is unavailable or invalid, it falls back to Slice 1's rule mapping and says so. Verification bar: a labeled set of 60 rows, including all SEE NOTES rows, comparing Slice 1 and Slice 2 on correct, wrong, and unresolved. Offline replay fixtures are labeled as replay, not as live results.

**Value:** Ops gets a cause to chase for rows that the rule mapping could only call "other", so fewer returns stay unexplained.

**Additional hours saved per month vs. Slice 1** = rows per month needing a cause (____) × share the model resolves correctly (____) × minutes per row (____) ÷ 60, minus review time for flagged rows (____). Model cost is tracked separately.

**Verify:** On the 60-row set, report coverage, wrong answers, and unresolved rows next to Slice 1. Reject any label whose quote is not in the record. Prove the fallback by running with the model off.

**Doesn't fix:** Each row is labeled alone. It cannot say whether BT-240 defects cluster by size, receipt date, or warehouse, or whether a few customers return a lot. The next slice investigates.

### Slice 3. Investigator agents test the leading causes (proposed)

**Fixes:** Marcus asked whether it is fraud, sizing, shipping, or one bad product. This slice puts one bounded investigator agent on each of the top five products, plus a reviewer agent, to test those causes against the cleaned ledger and return a recommendation with evidence, such as "BT-240 defects cluster in one receiving window", or an explicit "unresolved".

**How it decides:** Each investigator chooses its next step among read-only lookups of the cleaned ledger, orders, products, and customers, and can run code in a scratch copy of the data. Hard limits: 12 tool calls and 3 minutes each. The reviewer agent rechecks every claim against numbers computed by code and rejects any claim without evidence. Customer patterns are flagged for review only, never as an accusation, and good customers who changed size are excluded. Agents propose a typed action, an ops investigation ticket with evidence. Code shows a preview and validates the target. A person must approve that exact ticket, and code revalidates before applying it to a stub in the demo. No refunds, no customer blocks, and no edits to original records. Secrets, network sends, and source deletes are off limits. Stop rule: the limits above or a reviewer rejection, then return unresolved. Fallback: Slice 2 labels and Slice 1 ranking. Verification bar: refusal without approval, changed input, one approved simulated write, safe retry, refusal of forbidden tools and calls over budget. Replay fixtures are labeled replay.

**Value:** Ops gets an evidence-backed first action per top product instead of starting each investigation from scratch, and Marcus can see what to fix first.

**Estimated return cost avoided per quarter vs. Slice 2** = BT-240 returns per quarter (____) × refund per return (____) × share removed by the fix (____).

**Verify:** Run the replay of five investigators and the reviewer, then the action-gate tests: unapproved ticket blocked, changed ticket blocked, one approved ticket written to the stub, retry not duplicated. Name what was replayed and what was live.

**Doesn't fix:** It cannot send, refund, block a customer, or change policy. The Ops owner decides what to do with each ticket. Whether a supplier or sizing fix works is unknown until Ops tries it.
