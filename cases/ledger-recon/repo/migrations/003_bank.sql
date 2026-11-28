-- Rows imported from the bank statement feed.
CREATE TABLE bank_deposits (
  row_id       INTEGER PRIMARY KEY,
  bank_ref     TEXT,
  posted_date  TEXT NOT NULL,         -- YYYY-MM-DD
  value_date   TEXT,
  amount_cents INTEGER NOT NULL,
  description  TEXT
);
CREATE INDEX idx_bank_posted ON bank_deposits(posted_date);
