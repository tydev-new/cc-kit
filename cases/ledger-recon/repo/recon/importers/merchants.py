"""Import merchants.json."""
from __future__ import annotations

import json
from pathlib import Path


def import_merchants(conn, path: Path) -> int:
    rows = json.loads(Path(path).read_text())
    conn.executemany(
        "INSERT INTO merchants(merchant_id, name, country, currency, status, is_test, opened_at, closed_at)"
        " VALUES (:merchant_id, :name, :country, :currency, :status, :is_test, :opened_at, :closed_at)",
        rows,
    )
    conn.commit()
    return len(rows)
