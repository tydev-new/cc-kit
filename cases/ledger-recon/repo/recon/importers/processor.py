"""Import the processor's transaction export (CSV)."""
from __future__ import annotations

import csv
from pathlib import Path

from ..money import to_cents
from ..timeutil import utc_date


def import_processor(conn, path: Path) -> int:
    n = 0
    with open(path, newline="", encoding="utf-8") as f:
        for row in csv.DictReader(f):
            conn.execute(
                "INSERT INTO processor_txns(txn_id, merchant_id, reference, txn_type, amount_cents, fee_cents,"
                " currency, processed_at, processed_date, settlement_id) VALUES (?,?,?,?,?,?,?,?,?,?)",
                (
                    row["txn_id"],
                    row["merchant_id"] or None,
                    row["reference"],
                    row["txn_type"],
                    to_cents(row["amount"]),
                    to_cents(row["fee"]),
                    row["currency"],
                    row["processed_at"],
                    utc_date(row["processed_at"]),
                    row["settlement_id"] or None,
                ),
            )
            n += 1
    conn.commit()
    return n
