"""Import the bank statement feed (CSV)."""
from __future__ import annotations

import csv
from datetime import datetime
from pathlib import Path

from ..money import to_cents


def import_bank(conn, path: Path) -> int:
    n = 0
    with open(path, newline="", encoding="utf-8") as f:
        for row in csv.DictReader(f):
            posted = datetime.strptime(row["posted_date"], "%m/%d/%Y").strftime("%Y-%m-%d")
            conn.execute(
                "INSERT INTO bank_deposits(bank_ref, posted_date, value_date, amount_cents, description) VALUES (?,?,?,?,?)",
                (row["bank_ref"] or None, posted, row["value_date"] or None, to_cents(row["amount"]), row["description"]),
            )
            n += 1
    conn.commit()
    return n
