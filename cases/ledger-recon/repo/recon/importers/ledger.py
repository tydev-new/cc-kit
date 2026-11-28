"""Copy ledger entries from the ledger export (a SQLite file, opened read only)."""
from __future__ import annotations

from pathlib import Path


def import_ledger(conn, path: Path) -> int:
    uri = "file:%s?mode=ro" % Path(path).resolve()
    conn.execute("ATTACH DATABASE ? AS src", (uri,))
    try:
        conn.execute(
            "INSERT INTO ledger_entries(entry_id, merchant_id, reference, entry_type, amount_cents, currency, created_at, idempotency_key)"
            " SELECT entry_id, merchant_id, reference, entry_type, amount_cents, currency, created_at, idempotency_key"
            " FROM src.ledger_entries"
        )
        n = conn.execute("SELECT COUNT(*) FROM ledger_entries").fetchone()[0]
        conn.commit()
    finally:
        conn.execute("DETACH DATABASE src")
    return n
