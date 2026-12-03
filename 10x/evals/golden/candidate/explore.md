_stand-in run, not Claude Code_

Cap: about 5 minutes. This is the first /10x-build.

**Project in 30 seconds**

**Product:** Harbor & Pine Outfitters sells outdoor gear online. Ops uses an internal returns tool to see what came back, whether each return is eligible, and what the refund should be.

**Workflow:** A warehouse system logs each received return as an RMA against an order line. Ops runs a report. The tool loads returns, orders, products, and customers, checks the 30-day window and the final-sale rule, computes a refund from the order-line price, and prints totals by reason and by category.

**Today's task:** The COO, Marcus Bell, wants to know why return cost keeps climbing: fraud, bad sizing, shipping damage, or one bad product. He wants something Ops can use to stop the bleeding, and that he can trust enough to act on, without punishing good customers who need a different size. Today's report gives counts and totals, but it does not say why, and the warehouse refund total it prints is not a number he can quote.

**Inputs:** `records/returns.csv` has 982 rows from two warehouse systems (WMS1 488, WMS2 494). One row is one returned order line, with a reason, condition, received date, warehouse refund amount, and optional notes. The tool also reads 4,880 orders, 300 products, and 1,500 customers.

**What we do:** The code marks 846 rows eligible and 136 not. An unrecognized reason does not make a row ineligible; 257 rows are still eligible with only the verdict reason `unknown_reason`. The computed refund is the order-line unit price times quantity, and it ignores order discounts. RMA-000001 has a warehouse amount of 155.25 against a $207.00 line price on a discounted order. The warehouse total, $11,508,622.38, sums every warehouse amount after treating it as dollars. WMS1 amounts have no decimal and match the order-line price in cents (RMA-000003 is 8800). WMS2 amounts have decimals and look like dollars (RMA-000019 is $189.00). If WMS1 amounts are cents, that $11.5 million figure is inflated. That reading is an inference, not confirmed with the client.

**Output:** A plain-text summary. One line is a reason or a category with a row count and a computed refund, for example Boots, 309 rows, $63,862.66. There is no product view and no cause. 24 rows show as category unknown.

**Code pointers:** Entry point `src/cli.ts` (`report` and `check`), `src/reports/summary.ts` for the grouping, and `src/services/returnsService.ts` for eligibility.

Checked examples. One product, the Ridgeline Boot (SKU BT-240), is 201 of the 982 return rows. The next product has 8. The reason column has 16 values, including the five official codes and spellings such as defective, zipper broke, and arrived broken. 19 rows say SEE NOTES, and only RMA-000696 of those has a note. 28 RMA ids appear twice: 27 are exact copies, and RMA-000053 appears with two order ids, one of which is not the order that owns the line. 11 rows name an order that does not exist, though each of those lines still exists on another order. 24 rows have a SKU the catalog misses as written; most differ only by a trailing space or letter case, for example `BT-240 ` and `bt-240`. All 96 non-empty notes are exactly "CS exception approved". 59 rows match a final-sale product exactly. Three more final-sale products are hidden by a trailing space on the SKU (RMA-000051, RMA-000153, RMA-000325).

Unknown. Whether WMS1 refund amounts are cents. Whether the 130 returns tied to CAD orders should be totaled in USD. Whether Ridgeline Boot defects come from one batch, since there is no lot or supplier field. Whether any returns are fraud, since customers and orders have no payment or address fields.
