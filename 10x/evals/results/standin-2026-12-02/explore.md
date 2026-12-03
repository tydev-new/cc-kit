**Project in 30 seconds**

**Product:** Harbor & Pine Outfitters sells outdoor gear online: boots, tents, jackets, packs, base layers, and accessories. The ops team uses a small returns tool to see what comes back and what the refunds cost.

**Workflow:** A warehouse system logs each return as an RMA against one order line. Ops runs `report`. The tool loads the returns, orders, products, and customers, decides which returns are eligible under the return policy, works out each refund, and prints totals by reason and by category.

**Today's task:** Marcus Bell, the COO, wants to know why return cost keeps climbing: fraud, bad sizing, shipping damage, or one bad product. He wants something ops can use to stop the bleeding and that he can trust enough to act on. Today's report gives totals, but it does not say why, and one of its totals does not hold up.

**Inputs:** `records/returns.csv` has 982 rows from two warehouse systems (WMS1 488 rows, WMS2 494 rows). One row is one returned order line, with a reason, condition, received date, refund amount, and optional notes. The tool also reads orders, products (price, category, final-sale flag), and customers (1,500 customers, 46 of them merged into another).

**What the code does:** The code loads the four files, checks eligibility (846 eligible, 136 not), computes a refund per row from product price and quantity, and groups by reason and category. It does not clean reason text, remove duplicate RMAs, or look at notes. The warehouse refund total it prints, $11,508,622.38, adds WMS1 amounts to WMS2 amounts. WMS1 values look like cents (RMA-000003 is 8800, the median is 18,900) and WMS2 values look like dollars (RMA-000001 is 155.25, the median is 189), and 233 WMS2 amounts carry a dollar sign. That is an inference from the values, not confirmed with the client.

**Output:** A plain-text summary. One line is a reason or a category with a row count and a computed refund, for example Boots 309 rows. It has no product view, no cause, and no record of which rows it could not trust.

**What the records show (checked):** One boot, BT-240, is 201 of the 982 rows (20%); the next product has 8. The reason column has about 16 spellings for a handful of meanings (DEFECT 171, defective 48, zipper broke 19, arrived broken 30, SIZE 171, wrong_size 46, too small 18, and 19 rows that say SEE NOTES with empty notes). 28 RMA ids appear twice, for example RMA-000038 is an exact duplicate and RMA-000053 appears with two different order ids. 11 rows link an order id that does not own the line. 24 rows have a SKU missing from the product list (shown as category unknown). 59 returned items are flagged final sale. 96 rows have notes, such as "CS exception approved".

**Unknown:** Whether the BT-240 defects come from one bad batch, since no lot or supplier field exists. Whether WMS1 amounts are cents. Whether the final-sale returns were approved exceptions. Whether any customer returns look like fraud, since no check has been run.

**Code pointers:** Entry point `src/cli.ts` (the `report` command), then `src/summary.ts` for the grouping and `src/refund.ts` for the refund rule.
