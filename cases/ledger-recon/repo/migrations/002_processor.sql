-- Rows imported from the payment processor's transaction export.
CREATE TABLE processor_txns (
  row_id         INTEGER PRIMARY KEY,
  txn_id         TEXT NOT NULL,
  merchant_id    TEXT,
  reference      TEXT NOT NULL,
  txn_type       TEXT NOT NULL,       -- sale | refund
  amount_cents   INTEGER NOT NULL,
  fee_cents      INTEGER NOT NULL,
  currency       TEXT NOT NULL,
  processed_at   TEXT NOT NULL,       -- as exported by the processor
  processed_date TEXT NOT NULL,       -- derived by the importer, YYYY-MM-DD
  settlement_id  TEXT
);
CREATE INDEX idx_proc_ref ON processor_txns(reference);
CREATE INDEX idx_proc_settlement ON processor_txns(settlement_id);
