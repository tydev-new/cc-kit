-- Ledger payments that have no processor sale with the same reference and amount.
-- This is the existing reconciliation check. One ledger payment should match one processor sale.
SELECT l.entry_id,
       l.merchant_id,
       l.reference,
       l.amount_cents,
       l.created_at
FROM ledger_entries l
LEFT JOIN processor_txns p
       ON p.reference = l.reference
      AND p.amount_cents = l.amount_cents
      AND p.txn_type = 'sale'
WHERE l.entry_type = 'payment'
  AND p.row_id IS NULL
ORDER BY l.created_at;
