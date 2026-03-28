-- ============================================================
-- INSIDER RANKING — Open market buys ≥ $10k, ≥5 trades
-- Ranks all insiders by 365-day win rate and average return
-- ============================================================

SELECT
    insider_name,
    COUNT(*)                                                          AS nb_trades,
    COUNT(DISTINCT ticker)                                            AS nb_tickers,
    ROUND(AVG(ret_365d), 1)                                          AS avg_ret_365d,
    ROUND(AVG(ret_30d),  1)                                          AS avg_ret_30d,
    ROUND(100.0 * SUM(CASE WHEN ret_365d > 0 THEN 1 ELSE 0 END)
          / COUNT(*), 1)                                             AS win_pct_365d,
    ROUND(SUM(tx_value) / 1000)                                      AS total_invested_k,
    GROUP_CONCAT(DISTINCT ticker)                                     AS ticker_list,
    MIN(date_tx)                                                      AS first_trade,
    MAX(date_tx)                                                      AS last_trade
FROM transaction_returns
WHERE tx_value      >= 10000
  AND ret_365d      IS NOT NULL
  AND nature_of_tx  LIKE '10%'        -- open market buys only
GROUP BY insider_name
HAVING nb_trades >= 5
ORDER BY win_pct_365d DESC, avg_ret_365d DESC
LIMIT 50;


-- ── Variant: include private placements (11) and prospectus exemptions (16) ──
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
WHERE tx_value >= 10000
  AND ret_365d IS NOT NULL
  AND (nature_of_tx LIKE '10%' OR nature_of_tx LIKE '11%' OR nature_of_tx LIKE '16%')
GROUP BY insider_name
HAVING nb_trades >= 5
ORDER BY win_pct_365d DESC, avg_ret_365d DESC
LIMIT 50;
