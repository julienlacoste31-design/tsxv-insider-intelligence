# TSXV Insider Trading Database

A SQLite database and SQL analytics suite for detecting alpha signals in Canadian mining sector insider transactions (TSX Venture Exchange).

Built from two data sources:
- **1,971 SEDI CSV exports** — System for Electronic Disclosure by Insiders (Canadian regulatory filings)
- **717 historical price CSVs** — 5-year daily OHLCV for TSXV/TSX mining stocks (supplemented via yfinance)

---

## Database Stats

| Table | Rows |
|-------|------|
| stocks | 1,782 |
| stock_prices | 2,044,882 |
| insiders | 1,552 |
| insider_transactions | ~311,000 (deduplicated) |
| issuer_ticker_map | 2,139 |
| transaction_returns | ~26,000 (type-10 buys with full price data) |
| ticker_priority | 1,747 |

---

## What it can do

**Insider Ranking** — Score every insider by win rate and average 365-day return on open market buys ≥ $10k. Identify the top performers with statistically significant trade counts.

**Stock Picker Detection** — Filter for insiders who trade 3+ different tickers, separating genuine cross-sector alpha from executives simply buying their own company stock.

**Co-Buy Cluster Analysis** — Self-join the transaction table to find pairs (or groups) of insiders buying the same stock within 30-day windows repeatedly. These coordinated buying patterns often precede major announcements.

**Pre-Announcement Signal Detection** — Identify stocks where 3+ insiders accumulated before significant price moves, a proxy for privileged information usage or strong conviction.

**Return Attribution** — All transactions are linked to Yahoo Finance prices at 5d, 10d, 30d, 60d, 90d, 180d, and 365d horizons. `tx_value` uses actual market close price (not declared price) for dollar-weighted analysis.

---

## Schema

See [`docs/schema.sql`](docs/schema.sql) for the full table definitions and column descriptions.

### Key design decisions

- **Issuer → Ticker mapping** uses a multi-strategy approach: exact name match, `(formerly X)` pattern parsing, hardcoded known aliases, and a priority ticker list. Result: 2,139 mappings covering ~35% of all type-10 transactions with historical price data.
- **Duplicate filtering**: SEDI files sometimes report the same transaction across multiple filing periods. Deduplication is applied on `(insider_name, issuer_name, date, qty, nature, price)`.
- **tx_value** is calculated as `qty × price_close_day0` (Yahoo Finance close on transaction date), not the declared unit price, to reflect real market cost basis.

---

## SQL Queries

| File | Description |
|------|-------------|
| `queries/01_insider_ranking.sql` | Rank all insiders by win rate and avg return |
| `queries/02_stock_pickers.sql` | Cross-ticker stock pickers (tickers ≥ 3) |
| `queries/03_cobuy_clusters.sql` | Coordinated buying cluster detection |
| `queries/04_pre_announcement_signals.sql` | Pre-event accumulation patterns |
| `queries/05_watchlist_and_monitoring.sql` | Live watchlist + composite alpha score |

---

## Views

The database ships with 7 pre-built views:

| View | Purpose |
|------|---------|
| `v_insider_ranking` | Top insiders by win rate (type 10 only) |
| `v_insider_ranking_all_types` | Same + private placements (11, 16) |
| `v_stock_pickers` | Multi-ticker insiders only |
| `v_cobuy_clusters` | Coordinated buying pairs |
| `v_pre_announcement_signals` | Multi-insider accumulation by ticker |
| `v_ticker_activity` | Insider conviction summary per stock |
| `v_recent_signals` | Last 90 days of insider buys |

---

## Key Findings (Sample)

**Best stock pickers identified:**

| Insider | Win% | Avg 365d | Trades | Tickers |
|---------|------|----------|--------|---------|
| Hochstein, Ronald F. | 100% | +56% | 20 | DNN, EFR.TO, LUG.TO, MAU.TO |
| Gosselin, Chantal | 100% | +48% | 15 | WPM.TO, PAAS.TO, LUG.TO, ERO.TO |
| Patricio, Richard J | 93% | +58% | 29 | MGA.TO, NXE.TO, TNO-H.V |

**Strongest co-buy cluster:**
La Mancha Capital Management + Loza, Yousriya → BSX.TO — 7 months of coordinated buying, +316% avg 365d return.

**Uranium sector signal:**
Amir Adnani (CEO, Uranium Energy Corp) + Scott Melbye co-bought UEC across 8 calendar months — +128% avg return.

---

## Usage

Open `insider_analysis.db` directly in [DB Browser for SQLite](https://sqlitebrowser.org/) or any SQLite-compatible tool.

```bash
# Command line
sqlite3 insider_analysis.db

# Quick check
sqlite3 insider_analysis.db "SELECT * FROM v_insider_ranking LIMIT 10;"
```

> Note: `insider_analysis.db` excludes the `stock_prices` table (2M rows) for portability. The full database including price history is `tsxv_insiders.db` (~400MB).

---

## Data Sources

- [SEDI — System for Electronic Disclosure by Insiders](https://www.sedi.ca) (Canadian Securities Administrators)
- [Yahoo Finance](https://finance.yahoo.com) via `yfinance` Python library
- TSX Venture Exchange company listings

---

## Tech Stack

`Python` · `SQLite` · `yfinance` · `pandas` · `DB Browser for SQLite`
