-- Ledger payments, refunds and fees per merchant.
SELECT m.merchant_id,
       m.name,
       m.currency,
       SUM(CASE WHEN l.entry_type = 'payment' THEN l.amount_cents ELSE 0 END) AS payments_cents,
       SUM(CASE WHEN l.entry_type = 'refund'  THEN l.amount_cents ELSE 0 END) AS refunds_cents,
       SUM(CASE WHEN l.entry_type = 'fee'     THEN l.amount_cents ELSE 0 END) AS fees_cents
FROM merchants m
LEFT JOIN ledger_entries l ON l.merchant_id = m.merchant_id
GROUP BY m.merchant_id
ORDER BY m.merchant_id;
