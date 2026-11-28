-- Core tables. Amounts are integer minor units (cents; yen for JPY).
CREATE TABLE merchants (
  merchant_id TEXT PRIMARY KEY,
  name        TEXT NOT NULL,
  country     TEXT NOT NULL,
  currency    TEXT NOT NULL,
  status      TEXT NOT NULL,          -- active | closed
  is_test     INTEGER NOT NULL DEFAULT 0,
  opened_at   TEXT,
  closed_at   TEXT
);

CREATE TABLE ledger_entries (
  entry_id        INTEGER PRIMARY KEY,
  merchant_id     TEXT,
  reference       TEXT NOT NULL,
  entry_type      TEXT NOT NULL,      -- payment | refund | fee | payout
  amount_cents    INTEGER NOT NULL,   -- payments positive, refunds and fees negative
  currency        TEXT NOT NULL,
  created_at      TEXT NOT NULL,      -- UTC, ISO 8601
  idempotency_key TEXT
);
CREATE INDEX idx_ledger_ref ON ledger_entries(reference);
CREATE INDEX idx_ledger_merchant ON ledger_entries(merchant_id);
