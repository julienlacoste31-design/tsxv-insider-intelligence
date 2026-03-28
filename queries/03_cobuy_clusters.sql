-- ============================================================
-- CO-BUY CLUSTER ANALYSIS — Power circles detection
-- Finds pairs of insiders who bought the same ticker
-- in the same 30-day window across multiple months.
-- months_together = true coordinated buying events (not inflated pairs)
-- ============================================================

SELECT
    a.insider_name                                                    AS insider_a,
    b.insider_name                                                    AS insider_b,
    a.ticker,
    COUNT(DISTINCT strftime('%Y-%m', a.date_tx))                     AS months_together,
    COUNT(DISTINCT a.date_tx)                                         AS days_a_active,
    COUNT(DISTINCT b.date_tx)                                         AS days_b_active,
    ROUND(AVG(a.ret_365d), 1)                                        AS avg_ret_365d,
    ROUND(AVG(a.tx_value + b.tx_value) / 1000, 1)                   AS avg_combined_k
FROM transaction_returns a
JOIN transaction_returns b
    ON  a.ticker          = b.ticker
    AND a.insider_name    < b.insider_name           -- avoid A-B / B-A duplicates
    AND ABS(JULIANDAY(a.date_tx) - JULIANDAY(b.date_tx)) <= 30
WHERE a.tx_value >= 10000 AND b.tx_value >= 10000
  AND a.nature_of_tx LIKE '10%'
  AND b.nature_of_tx LIKE '10%'
GROUP BY a.insider_name, b.insider_name, a.ticker
HAVING months_together >= 2
ORDER BY months_together DESC, avg_ret_365d DESC;


-- ── All trades for a specific ticker to see the full buying timeline ────────

SELECT
    date_tx,
    insider_name,
    relationship,
    ROUND(tx_value / 1000, 1)   AS value_k,
    qty,
    ROUND(ret_365d, 1)          AS ret_365d
FROM transaction_returns
WHERE ticker = 'UEC'               -- replace with target ticker
  AND tx_value >= 10000
  AND nature_of_tx LIKE '10%'
ORDER BY date_tx;
