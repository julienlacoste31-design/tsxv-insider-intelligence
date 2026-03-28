-- ============================================================
-- STOCK PICKERS — Insiders trading 3+ different tickers
-- These are the most valuable signals: not just own-company
-- buyers, but insiders with demonstrated cross-sector alpha
-- ============================================================

SELECT
    insider_name,
    COUNT(*)                                                          AS nb_trades,
    COUNT(DISTINCT ticker)                                            AS nb_tickers,
    ROUND(AVG(ret_365d), 1)                                          AS avg_ret_365d,
    ROUND(100.0 * SUM(CASE WHEN ret_365d > 0 THEN 1 ELSE 0 END)
          / COUNT(*), 1)                                             AS win_pct_365d,
    ROUND(SUM(tx_value) / 1000)                                      AS total_invested_k,
    GROUP_CONCAT(DISTINCT ticker)                                     AS ticker_list
FROM transaction_returns
WHERE tx_value      >= 10000
  AND ret_365d      IS NOT NULL
  AND nature_of_tx  LIKE '10%'
GROUP BY insider_name
HAVING nb_trades   >= 5
   AND nb_tickers  >= 3
ORDER BY win_pct_365d DESC, avg_ret_365d DESC;


-- ── Deep dive: all trades for a specific stock picker ──────────────────────
-- Replace 'Hochstein, Ronald F.' with your target insider

SELECT
    date_tx,
    ticker,
    issuer_name,
    relationship,
    ROUND(tx_value / 1000, 1)   AS value_k,
    qty,
    ROUND(price_close_day0, 3)  AS price_entry,
    ROUND(ret_30d,  1)          AS ret_30d,
    ROUND(ret_90d,  1)          AS ret_90d,
    ROUND(ret_365d, 1)          AS ret_365d
FROM transaction_returns
WHERE insider_name = 'Hochstein, Ronald F.'
  AND tx_value >= 10000
ORDER BY date_tx;
