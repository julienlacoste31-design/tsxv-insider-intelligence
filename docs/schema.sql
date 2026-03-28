-- ============================================================
-- TSXV Insider Trading DB — Schema
-- ============================================================

-- Core stock universe
CREATE TABLE stocks (
    id       INTEGER PRIMARY KEY AUTOINCREMENT,
    ticker   TEXT NOT NULL UNIQUE,
    company  TEXT,
    exchange TEXT
);

-- 5-year daily OHLCV prices (sourced via yfinance)
CREATE TABLE stock_prices (
    id       INTEGER PRIMARY KEY AUTOINCREMENT,
    stock_id INTEGER NOT NULL REFERENCES stocks(id),
    date     TEXT NOT NULL,
    open     REAL,
    high     REAL,
    low      REAL,
    close    REAL,
    volume   INTEGER,
    UNIQUE (stock_id, date)
);

-- Unique insider registry (SEDI insider codes)
CREATE TABLE insiders (
    id           INTEGER PRIMARY KEY AUTOINCREMENT,
    insider_code TEXT UNIQUE,
    full_name    TEXT
);

-- Raw SEDI insider transactions (all types, all securities)
CREATE TABLE insider_transactions (
    id                          INTEGER PRIMARY KEY AUTOINCREMENT,
    insider_id                  INTEGER REFERENCES insiders(id),
    insider_name                TEXT,
    issuer_name                 TEXT,
    relationship                TEXT,
    ceased_to_be_insider        TEXT,
    security_designation        TEXT,
    transaction_type            TEXT,
    transaction_id              TEXT,
    date_of_transaction         TEXT,
    date_of_filing              TEXT,
    ownership_type              TEXT,
    nature_of_transaction       TEXT,
    qty_acquired_disposed       TEXT,
    unit_price                  TEXT,
    unit_currency               TEXT,
    closing_balance             TEXT,
    insider_calc_balance        TEXT,
    conversion_price            TEXT,
    date_of_expiry              TEXT,
    underlying_security         TEXT,
    underlying_qty              TEXT,
    underlying_closing_balance  TEXT,
    source_file                 TEXT
);

-- Mapping from SEDI issuer names → Yahoo Finance tickers
-- Multi-strategy matching: exact, formerly_new, formerly_old, known, priority_list
CREATE TABLE issuer_ticker_map (
    id           INTEGER PRIMARY KEY AUTOINCREMENT,
    issuer_name  TEXT,
    ticker       TEXT,
    stock_id     INTEGER REFERENCES stocks(id),
    match_method TEXT
);

-- Pre-computed transaction returns at multiple horizons
-- Core analysis table — filtered to Common Share buys with price data
CREATE TABLE transaction_returns (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    transaction_id      TEXT,
    insider_name        TEXT,
    issuer_name         TEXT,
    ticker              TEXT,
    date_tx             TEXT,
    price_declared      REAL,
    price_close_day0    REAL,     -- Yahoo Finance close on transaction date
    price_close_5d      REAL,
    price_close_10d     REAL,
    price_close_30d     REAL,
    price_close_60d     REAL,
    price_close_90d     REAL,
    price_close_180d    REAL,
    price_close_365d    REAL,
    ret_5d              REAL,     -- (price_close_5d   / price_close_day0 - 1) * 100
    ret_10d             REAL,
    ret_30d             REAL,
    ret_60d             REAL,
    ret_90d             REAL,
    ret_180d            REAL,
    ret_365d            REAL,
    qty                 REAL,
    relationship        TEXT,
    nature_of_tx        TEXT,     -- SEDI nature of transaction code
    tx_value            REAL      -- qty * price_close_day0  (not declared price)
);

-- Priority/metadata for tickers from the TSX/TSXV universe
CREATE TABLE ticker_priority (
    ticker                   TEXT PRIMARY KEY,
    total_acquisitions       INTEGER,
    top30_acquisitions       INTEGER,
    good_insiders_acquisitions INTEGER,
    recent_acquisitions      INTEGER,
    num_insiders             INTEGER,
    num_top_insiders         INTEGER,
    num_good_insiders        INTEGER,
    num_companies            INTEGER,
    companies                TEXT,
    top_insiders             TEXT,
    good_insiders            TEXT,
    earliest_date            TEXT,
    latest_date              TEXT,
    priority_score           REAL
);

-- ── SEDI Nature of Transaction codes (key subset) ──────────────────────────
-- 10  Open market buy
-- 11  Private placement
-- 16  Prospectus exemption
-- 22  Take-over bid / M&A acquisition
-- 36  Conversion of securities
-- 50  Options grant
-- 51  Options exercise
-- 57  Disposition (sale)
