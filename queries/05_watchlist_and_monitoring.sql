-- ============================================================
-- WATCHLIST & MONITORING QUERIES
-- Ready-to-use queries for tracking the best-performing
-- insiders and their most recent activity
-- ============================================================


-- ── 1. Live watchlist: most recent buys from top insiders ──────────────────

WITH top_insiders AS (
    SELECT insider_name
    FROM transaction_returns
    WHERE tx_value >= 10000
      AND ret_365d IS NOT NULL
      AND nature_of_tx LIKE '10%'
    GROUP BY insider_name
    HAVING COUNT(*) >= 5
       AND 100.0 * SUM(CASE WHEN ret_365d > 0 THEN 1 ELSE 0 END) / COUNT(*) >= 70
       AND AVG(ret_365d) >= 30
)
SELECT
    tr.date_tx,
    tr.insider_name,
    tr.ticker,
    tr.issuer_name,
    tr.relationship,
    ROUND(tr.tx_value / 1000, 1)    AS value_k,
    tr.qty,
    ROUND(tr.price_close_day0, 3)   AS price_entry,
    ROUND(tr.ret_30d,  1)           AS ret_30d,
    ROUND(tr.ret_90d,  1)           AS ret_90d,
    ROUND(tr.ret_365d, 1)           AS ret_365d
FROM transaction_returns tr
JOIN top_insiders ti ON ti.insider_name = tr.insider_name
WHERE tr.tx_value >= 10000
  AND tr.date_tx >= DATE('now', '-180 days')
ORDER BY tr.date_tx DESC;


-- ── 2. Score card: best insiders of all time (composite score) ──────────────

SELECT
    insider_name,
    nb_trades,
    nb_tickers,
    avg_ret_365d,
    win_pct_365d,
    total_invested_k,
    -- composite score: win rate × avg return × log(nb_trades)
    ROUND(win_pct_365d * avg_ret_365d * LOG(nb_trades) / 1000, 1) AS alpha_score,
    ticker_list
FROM v_insider_ranking
WHERE avg_ret_365d > 0
ORDER BY alpha_score DESC
LIMIT 25;


-- ── 3. Best tickers by total insider conviction ($ invested) ───────────────

SELECT
    ticker,
    company,
    total_buys,
    num_insiders,
    total_invested_k,
    avg_ret_365d,
    avg_ret_30d,
    first_buy,
    last_buy
FROM v_ticker_activity
WHERE num_insiders >= 2
ORDER BY total_invested_k DESC
LIMIT 30;


-- ── 4. Insider activity per relationship type ──────────────────────────────

SELECT
    relationship,
    COUNT(DISTINCT insider_name)  AS num_insiders,
    COUNT(*)                      AS nb_trades,
    ROUND(AVG(ret_365d), 1)      AS avg_ret_365d,
    ROUND(AVG(ret_30d),  1)      AS avg_ret_30d,
    ROUND(100.0 * SUM(CASE WHEN ret_365d > 0 THEN 1 ELSE 0 END)
          / COUNT(*), 1)         AS win_pct
FROM transaction_returns
WHERE tx_value >= 10000
  AND ret_365d IS NOT NULL
  AND nature_of_tx LIKE '10%'
GROUP BY relationship
ORDER BY win_pct DESC;
