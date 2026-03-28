-- ============================================================
-- PRE-ANNOUNCEMENT SIGNALS
-- Stocks where 3+ insiders bought before a large price move.
-- High avg_ret_180d with multiple insiders = strong signal
-- of coordinated buying ahead of news (M&A, discovery, etc.)
-- ============================================================

SELECT
    tr.ticker,
    s.company,
    COUNT(DISTINCT tr.insider_name)           AS num_insiders,
    COUNT(*)                                  AS nb_buys,
    ROUND(SUM(tr.tx_value) / 1000)            AS total_k,
    MIN(tr.date_tx)                           AS first_buy,
    MAX(tr.date_tx)                           AS last_buy,
    ROUND(AVG(tr.ret_30d),  1)               AS avg_ret_30d,
    ROUND(AVG(tr.ret_60d),  1)               AS avg_ret_60d,
    ROUND(AVG(tr.ret_180d), 1)               AS avg_ret_180d,
    ROUND(AVG(tr.ret_365d), 1)               AS avg_ret_365d,
    GROUP_CONCAT(DISTINCT tr.insider_name)    AS insiders
FROM transaction_returns tr
LEFT JOIN stocks s ON s.ticker = tr.ticker
WHERE tr.tx_value >= 10000
  AND (tr.nature_of_tx LIKE '10%'
    OR tr.nature_of_tx LIKE '11%'
    OR tr.nature_of_tx LIKE '16%')
GROUP BY tr.ticker
HAVING num_insiders >= 3
ORDER BY avg_ret_180d DESC;


-- ── Detect M&A pre-buying: type 22 transactions on a target ticker ──────────
-- Type 22 = normal course issuer bid / take-over bid

SELECT
    it.issuer_name,
    it.insider_name,
    it.date_of_transaction,
    it.nature_of_transaction,
    it.qty_acquired_disposed,
    it.unit_price,
    it.relationship
FROM insider_transactions it
WHERE it.nature_of_transaction LIKE '22%'
ORDER BY it.date_of_transaction DESC
LIMIT 100;
