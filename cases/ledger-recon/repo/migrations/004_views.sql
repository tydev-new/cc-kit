-- Daily ledger balance by merchant (UTC date).
CREATE VIEW v_daily_balance AS
SELECT merchant_id,
       date(created_at) AS day,
       SUM(amount_cents) AS net_cents,
       COUNT(*) AS entries
FROM ledger_entries
GROUP BY merchant_id, date(created_at);
