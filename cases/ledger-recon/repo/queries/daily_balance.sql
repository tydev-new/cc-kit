-- Net ledger movement per day, all merchants.
SELECT day, SUM(net_cents) AS net_cents, SUM(entries) AS entries
FROM v_daily_balance
GROUP BY day
ORDER BY day;
