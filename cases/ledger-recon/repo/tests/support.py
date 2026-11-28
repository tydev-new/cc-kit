"""Helpers: an in-memory database with the real migrations applied."""
import sqlite3

from recon import db


def memdb():
    conn = sqlite3.connect(":memory:")
    conn.row_factory = sqlite3.Row
    db.migrate(conn)
    return conn


def add_ledger(conn, **kw):
    row = dict(entry_id=None, merchant_id="M001", reference="ref-1", entry_type="payment", amount_cents=1000,
               currency="USD", created_at="2026-01-05T10:00:00Z", idempotency_key=None)
    row.update(kw)
    conn.execute(
        "INSERT INTO ledger_entries(entry_id, merchant_id, reference, entry_type, amount_cents, currency, created_at, idempotency_key)"
        " VALUES (:entry_id,:merchant_id,:reference,:entry_type,:amount_cents,:currency,:created_at,:idempotency_key)", row)


def add_processor(conn, **kw):
    row = dict(txn_id="T1", merchant_id="M001", reference="ref-1", txn_type="sale", amount_cents=1000, fee_cents=59,
               currency="USD", processed_at="2026-01-05T10:00:00Z", processed_date="2026-01-05", settlement_id="STL-1")
    row.update(kw)
    conn.execute(
        "INSERT INTO processor_txns(txn_id, merchant_id, reference, txn_type, amount_cents, fee_cents, currency, processed_at, processed_date, settlement_id)"
        " VALUES (:txn_id,:merchant_id,:reference,:txn_type,:amount_cents,:fee_cents,:currency,:processed_at,:processed_date,:settlement_id)", row)
